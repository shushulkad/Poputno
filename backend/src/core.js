import { createHash, randomBytes } from 'node:crypto';
import { Router } from 'express';
import { clearSession, hashPassword, HttpError, id, issueSession, pool, requireAdmin, requireAuth, revokeSessions, text, transaction, userDto, verifyPassword } from './support.js';
import { removeReceipts } from './receipts.js';
import { forgetLogin, rememberLogin, revokeSavedLogins, savedUsers } from './saved-logins.js';
import { publicLink, removeTripPhoto, saveTripPhoto, singleTripPhoto, tripFormBody } from './trip-photos.js';

const router = Router();

function emailAddress(value) {
  const email = text(value, 'Электронная почта', 254).toLowerCase();
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) throw new HttpError(400, 'Проверьте адрес электронной почты.');
  return email;
}

function newPassword(value) {
  if (typeof value !== 'string' || value.length < 8 || value.length > 128) {
    throw new HttpError(400, 'Пароль должен содержать от 8 до 128 символов.');
  }
  return value;
}

function imageUrl(value) {
  return publicLink(value, 'Ссылка на изображение');
}

function emailConflict(error) {
  if (error.code === '23505' && error.constraint === 'users_email_uq') {
    throw new HttpError(409, 'Аккаунт с такой почтой уже существует.');
  }
  throw error;
}

router.post('/auth/register', async (req, res) => {
  const { name, email, password } = req.body ?? {};
  const values = [emailAddress(email), text(name, 'Имя', 120), await hashPassword(newPassword(password))];
  try {
    const { rows: [user] } = await pool.query(
      'INSERT INTO users (email, display_name, password_hash) VALUES ($1, $2, $3) RETURNING *', values,
    );
    issueSession(res, user);
    res.status(201).json(userDto(user));
  } catch (error) { emailConflict(error); }
});

router.post('/auth/login', async (req, res) => {
  const { email, password, remember } = req.body ?? {};
  const { rows: [user] } = await pool.query('SELECT * FROM users WHERE lower(email) = $1', [emailAddress(email)]);
  if (!await verifyPassword(password, user?.password_hash) || user.status === 'deleted') {
    throw new HttpError(401, 'Проверьте почту и пароль.');
  }
  if (user.status === 'blocked') throw new HttpError(403, user.block_reason ? `Доступ заблокирован. Причина: ${user.block_reason}` : 'Доступ заблокирован администратором.');
  if (remember === true) await rememberLogin(res, user);
  issueSession(res, user);
  res.json(userDto(user));
});

router.get('/auth/saved-accounts', async (req, res) => {
  const users = await savedUsers(req);
  res.json(users.map(user => ({ id: String(user.id), name: user.display_name, email: user.email })));
});

router.post('/auth/quick-login', async (req, res) => {
  const userId = id(req.body?.userId);
  const [user] = await savedUsers(req, userId);
  if (!user) {
    forgetLogin(res, userId);
    throw new HttpError(401, 'Быстрый вход недоступен. Войдите с паролем и сохраните аккаунт снова.');
  }
  issueSession(res, user);
  res.json(userDto(user));
});

router.delete('/auth/saved-accounts/:userId', (req, res) => {
  forgetLogin(res, id(req.params.userId));
  res.status(204).end();
});

router.post('/auth/logout', (req, res) => { clearSession(res); res.status(204).end(); });
router.get('/auth/me', requireAuth, (req, res) => res.json(req.user));
router.use(['/profile', '/destinations', '/admin', '/trips'], requireAuth);

router.patch('/profile', async (req, res) => {
  const { name, email, password, currentPassword } = req.body ?? {};
  try {
    const updated = await transaction(async (db) => {
      const { rows: [user] } = await db.query('SELECT * FROM users WHERE id = $1 FOR UPDATE', [req.user.id]);
      if (!user || user.status !== 'active') throw new HttpError(401, 'Сессия завершена. Войдите снова.');
      let passwordHash = user.password_hash;
      if (password !== undefined && password !== '') {
        if (!await verifyPassword(currentPassword, passwordHash)) throw new HttpError(400, 'Текущий пароль неверен.');
        passwordHash = await hashPassword(newPassword(password));
      }
      const values = [req.user.id, name === undefined ? user.display_name : text(name, 'Имя', 120),
        email === undefined ? user.email : emailAddress(email), passwordHash];
      const { rows: [result] } = await db.query('UPDATE users SET display_name = $2, email = $3, password_hash = $4 WHERE id = $1 RETURNING *', values);
      return result;
    });
    if (password) {
      revokeSessions(updated.id);
      revokeSavedLogins(updated.id);
    }
    issueSession(res, updated);
    res.json(userDto(updated));
  } catch (error) { emailConflict(error); }
});

router.delete('/profile', async (req, res) => {
  const keys = await transaction(async (db) => {
    const { rows: [user] } = await db.query('SELECT * FROM users WHERE id = $1 FOR UPDATE', [req.user.id]);
    if (!user || user.status !== 'active') throw new HttpError(401, 'Сессия завершена.');
    if (!await verifyPassword(req.body?.password, user.password_hash)) throw new HttpError(400, 'Пароль неверен.');
    // Сначала блокируем собственные поездки, чтобы каскадное удаление не потеряло файлы новых расходов.
    await db.query('SELECT id FROM trips WHERE owner_id = $1 ORDER BY id FOR UPDATE', [user.id]);
    const { rows } = await db.query('SELECT e.receipt_path FROM expenses e JOIN trips t ON t.id = e.trip_id WHERE t.owner_id = $1', [user.id]);
    await db.query('DELETE FROM trips WHERE owner_id = $1', [user.id]);
    await db.query("UPDATE trip_members SET status = 'left' WHERE user_id = $1 AND status = 'active'", [user.id]);
    await db.query("UPDATE users SET email = $2, display_name = 'Удалённый пользователь', password_hash = NULL, status = 'deleted', block_reason = NULL WHERE id = $1",
      [user.id, `deleted-${user.id}-${randomBytes(8).toString('hex')}@removed.invalid`]);
    return rows.map((row) => row.receipt_path);
  });
  revokeSessions(req.user.id);
  revokeSavedLogins(req.user.id);
  clearSession(res);
  await removeReceipts(keys);
  res.status(204).end();
});

const catalogSelect = `SELECT d.id, d.title, d.region, d.description, d.image_path AS "imageUrl",
  (SELECT count(DISTINCT c.trip_id)::int FROM route_cities c JOIN trips t ON t.id = c.trip_id
    WHERE c.destination_id = d.id AND t.status <> 'completed') AS "activeTrips"
  FROM destinations d`;

router.get('/destinations', async (req, res) => {
  const { rows } = await pool.query(`${catalogSelect} ORDER BY lower(d.title), d.id`);
  res.json(rows);
});

router.use('/admin', requireAdmin);
router.get('/admin/users', async (req, res) => {
  const { rows } = await pool.query("SELECT * FROM users WHERE status <> 'deleted' ORDER BY lower(display_name), id");
  res.json(rows.map(userDto));
});

router.patch('/admin/users/:userId', async (req, res) => {
  const userId = id(req.params.userId);
  const { status, reason } = req.body ?? {};
  if (!['active', 'blocked'].includes(status)) throw new HttpError(400, 'Выберите статус учётной записи.');
  const blockReason = status === 'blocked' ? text(reason, 'Причина блокировки', 500, { optional: true }) : null;
  const { rows: [user] } = await pool.query(`UPDATE users SET status = $2, block_reason = $3
    WHERE id = $1 AND role = 'user' AND status <> 'deleted' RETURNING *`, [userId, status, blockReason]);
  if (!user) throw new HttpError(404, 'Пользователь для блокировки или разблокировки не найден.');
  if (status === 'blocked') {
    revokeSessions(userId);
    revokeSavedLogins(userId);
  }
  res.json(userDto(user));
});

function destinationValues(body, old = {}) {
  return [body.title === undefined && old.id ? old.title : text(body.title, 'Название', 160),
    body.region === undefined ? old.region ?? null : text(body.region, 'Регион', 160, { optional: true }),
    body.description === undefined ? old.description ?? null : text(body.description, 'Описание', 3000, { optional: true }),
    body.imageUrl === undefined ? old.image_path ?? null : imageUrl(body.imageUrl)];
}

router.post('/admin/destinations', async (req, res) => {
  const { rows: [row] } = await pool.query('INSERT INTO destinations (title, region, description, image_path) VALUES ($1,$2,$3,$4) RETURNING id', destinationValues(req.body ?? {}));
  const { rows: [entry] } = await pool.query(`${catalogSelect} WHERE d.id = $1`, [row.id]);
  res.status(201).json(entry);
});

router.patch('/admin/destinations/:destinationId', async (req, res) => {
  const destinationId = id(req.params.destinationId);
  const entry = await transaction(async (db) => {
    const { rows: [old] } = await db.query('SELECT * FROM destinations WHERE id = $1 FOR UPDATE', [destinationId]);
    if (!old) throw new HttpError(404, 'Направление не найдено.');
    await db.query('UPDATE destinations SET title = $2, region = $3, description = $4, image_path = $5 WHERE id = $1', [destinationId, ...destinationValues(req.body ?? {}, old)]);
    const { rows: [result] } = await db.query(`${catalogSelect} WHERE d.id = $1`, [destinationId]);
    return result;
  });
  res.json(entry);
});

router.delete('/admin/destinations/:destinationId', async (req, res) => {
  try {
    const { rowCount } = await pool.query('DELETE FROM destinations WHERE id = $1', [id(req.params.destinationId)]);
    if (!rowCount) throw new HttpError(404, 'Направление не найдено.');
    res.status(204).end();
  } catch (error) {
    if (['23001', '23503'].includes(error.code)) throw new HttpError(409, 'Это направление используется в поездках. Сначала измените направление в этих поездках.');
    throw error;
  }
});

const tripSelect = `SELECT t.id, t.title, t.note, t.status, t.owner_id AS "creatorId",
  (SELECT string_agg(coalesce(d.title, c.custom_city), ', ' ORDER BY c.id)
    FROM route_cities c LEFT JOIN destinations d ON d.id = c.destination_id WHERE c.trip_id = t.id) AS destination,
  CASE WHEN t.agreed_option_id IS NOT NULL THEN t.start_date::text END AS "startDate",
  CASE WHEN t.agreed_option_id IS NOT NULL THEN t.end_date::text END AS "endDate",
  t.agreed_option_id AS "agreedOptionId",
  coalesce('/api/trips/' || t.id || '/photos/' || t.cover_photo_id, t.cover_path) AS "coverImage",
  t.created_at AS "createdAt",
  (SELECT count(*)::int FROM route_items r WHERE r.trip_id = t.id) AS "routeCount",
  coalesce((SELECT jsonb_agg(jsonb_build_object('id', u.id::text, 'name', u.display_name,
    'role', CASE WHEN u.id = t.owner_id THEN 'Организатор' ELSE 'Участник' END,
    'status', tm.status) ORDER BY (u.id = t.owner_id) DESC, u.display_name, u.id)
    FROM trip_members tm JOIN users u ON u.id = tm.user_id
    WHERE tm.trip_id = t.id AND tm.status = 'active' AND u.status <> 'deleted'), '[]'::jsonb) AS members
  FROM trips t`;

function tripDto(trip) {
  return { ...trip, members: trip.members.map((member) => ({ ...member,
    initials: member.name.trim().split(/\s+/).slice(0, 2).map((part) => [...part][0]).join('').toUpperCase(), color: '#fff0a3',
  })) };
}

async function readTrip(db, tripId, userId) {
  const { rows: [trip] } = await db.query(`${tripSelect} WHERE t.id = $1 AND EXISTS
    (SELECT 1 FROM trip_members WHERE trip_id = t.id AND user_id = $2 AND status = 'active')`, [tripId, userId]);
  if (!trip) throw new HttpError(404, 'Поездка не найдена или недоступна.');
  return tripDto(trip);
}

async function lockTrip(db, tripId, userId, ownerOnly = true) {
  const { rows: [trip] } = await db.query(`SELECT t.*
    FROM trips t JOIN trip_members tm ON tm.trip_id = t.id AND tm.user_id = $2
    WHERE t.id = $1 AND tm.status = 'active' FOR UPDATE OF t`, [tripId, userId]);
  if (!trip) throw new HttpError(404, 'Поездка не найдена или недоступна.');
  if (ownerOnly && trip.owner_id !== userId) throw new HttpError(403, 'Действие доступно организатору поездки.');
  return trip;
}

function tripTextFields(body, previous = {}) {
  return [body.title === undefined && previous.id ? previous.title : text(body.title, 'Название поездки', 160),
    body.note === undefined ? previous.note ?? null : text(body.note, 'Заметка', 4000, { optional: true })];
}

router.get('/trips', async (req, res) => {
  const { rows } = await pool.query(`${tripSelect} WHERE EXISTS
    (SELECT 1 FROM trip_members WHERE trip_id = t.id AND user_id = $1 AND status = 'active') ORDER BY t.created_at DESC, t.id DESC`, [req.user.id]);
  res.json(rows.map(tripDto));
});

router.post('/trips', async (req, res) => {
  const trip = await transaction(async (db) => {
    const { rows: [user] } = await db.query('SELECT status, role FROM users WHERE id = $1 FOR SHARE', [req.user.id]);
    if (user?.status !== 'active') throw new HttpError(401, 'Сессия завершена.');
    if (user.role !== 'user') throw new HttpError(403, 'Администратор не может создавать поездки.');
    const values = tripTextFields(req.body ?? {});
    const { rows: [record] } = await db.query('INSERT INTO trips (owner_id, title, note) VALUES ($1,$2,$3) RETURNING id', [req.user.id, ...values]);
    await db.query('INSERT INTO trip_members (trip_id,user_id) VALUES ($1,$2)', [record.id, req.user.id]);
    return readTrip(db, record.id, req.user.id);
  });
  res.status(201).json(trip);
});

function tokenDigest(token) { return createHash('sha256').update(token).digest('hex'); }

router.post('/trips/join', async (req, res) => {
  const token = req.body?.token;
  if (typeof token !== 'string' || !/^[\w-]{43}$/.test(token)) throw new HttpError(404, 'Ссылка приглашения недействительна.');
  const trip = await transaction(async (db) => {
    const { rows: [user] } = await db.query('SELECT status FROM users WHERE id = $1 FOR SHARE', [req.user.id]);
    if (user?.status !== 'active') throw new HttpError(401, 'Сессия завершена.');
    const { rows: [record] } = await db.query('SELECT id FROM trips WHERE invite_token_hash = $1 AND invite_expires_at > now() FOR UPDATE', [tokenDigest(token)]);
    if (!record) throw new HttpError(404, 'Ссылка приглашения недействительна или истекла.');
    const { rowCount } = await db.query(`INSERT INTO trip_members (trip_id,user_id) VALUES ($1,$2)
      ON CONFLICT (trip_id,user_id) DO UPDATE SET status = 'active' WHERE trip_members.status <> 'removed'`, [record.id, req.user.id]);
    if (!rowCount) throw new HttpError(403, 'Организатор удалил вас из поездки. Попросите добавить вас снова.');
    return readTrip(db, record.id, req.user.id);
  });
  res.json(trip);
});

router.get('/trips/:tripId', async (req, res) => res.json(await readTrip(pool, id(req.params.tripId), req.user.id)));

router.patch('/trips/:tripId', async (req, res) => {
  const tripId = id(req.params.tripId);
  const body = req.body ?? {};
  const trip = await transaction(async (db) => {
    const previous = await lockTrip(db, tripId, req.user.id);
    const status = body.status ?? previous.status;
    if (!['planning', 'ready', 'completed'].includes(status)) throw new HttpError(400, 'Проверьте статус поездки.');
    await db.query('UPDATE trips SET title = $2, note = $3, status = $4 WHERE id = $1',
      [tripId, ...tripTextFields(body, previous), status]);
    if (body.coverImage !== undefined) {
      await db.query('UPDATE trips SET cover_path = $2, cover_photo_id = NULL WHERE id = $1', [tripId, imageUrl(body.coverImage)]);
      await removeTripPhoto(db, tripId, previous.cover_photo_id);
    }
    return readTrip(db, tripId, req.user.id);
  });
  res.json(trip);
});

router.patch('/trips/:tripId/cover', singleTripPhoto, async (req, res) => {
  const tripId = id(req.params.tripId);
  const body = tripFormBody(req);
  if (!req.file && body.coverImage === undefined) throw new HttpError(400, 'Выберите фотографию или укажите ссылку.');
  const trip = await transaction(async (db) => {
    const previous = await lockTrip(db, tripId, req.user.id);
    const photoId = req.file ? await saveTripPhoto(db, tripId, req.file) : null;
    const path = req.file ? null : imageUrl(body.coverImage);
    await db.query('UPDATE trips SET cover_path = $2, cover_photo_id = $3 WHERE id = $1', [tripId, path, photoId]);
    await removeTripPhoto(db, tripId, previous.cover_photo_id);
    return readTrip(db, tripId, req.user.id);
  });
  res.json(trip);
});

router.get('/trips/:tripId/photos/:photoId', async (req, res) => {
  const { rows: [photo] } = await pool.query(`SELECT p.mime_type, p.content FROM trip_photos p
    JOIN trip_members m ON m.trip_id = p.trip_id AND m.user_id = $3 AND m.status = 'active'
    WHERE p.id = $2 AND p.trip_id = $1`, [id(req.params.tripId), id(req.params.photoId), req.user.id]);
  if (!photo) throw new HttpError(404, 'Фотография не найдена.');
  res.type(photo.mime_type).send(photo.content);
});

router.delete('/trips/:tripId', async (req, res) => {
  const tripId = id(req.params.tripId);
  const keys = await transaction(async (db) => {
    await lockTrip(db, tripId, req.user.id);
    const { rows } = await db.query('SELECT receipt_path FROM expenses WHERE trip_id = $1', [tripId]);
    await db.query('DELETE FROM trips WHERE id = $1', [tripId]);
    return rows.map((row) => row.receipt_path);
  });
  await removeReceipts(keys);
  res.status(204).end();
});

router.post('/trips/:tripId/invite', async (req, res) => {
  const tripId = id(req.params.tripId);
  const token = randomBytes(32).toString('base64url');
  const expiresAt = await transaction(async (db) => {
    await lockTrip(db, tripId, req.user.id);
    const { rows: [row] } = await db.query("UPDATE trips SET invite_token_hash = $2, invite_expires_at = now() + interval '7 days' WHERE id = $1 RETURNING invite_expires_at", [tripId, tokenDigest(token)]);
    return row.invite_expires_at;
  });
  res.json({ token, expiresAt });
});

router.post('/trips/:tripId/members', async (req, res) => {
  const tripId = id(req.params.tripId);
  const email = emailAddress(req.body?.email);
  const trip = await transaction(async (db) => {
    await lockTrip(db, tripId, req.user.id);
    const { rows: [user] } = await db.query("SELECT id FROM users WHERE lower(email) = $1 AND status = 'active' FOR SHARE", [email]);
    if (!user) throw new HttpError(404, 'Аккаунт с такой почтой не найден. Создайте ссылку-приглашение и отправьте её другу для регистрации.');
    await db.query(`INSERT INTO trip_members (trip_id,user_id) VALUES ($1,$2)
      ON CONFLICT (trip_id,user_id) DO UPDATE SET status = 'active'`, [tripId, user.id]);
    return readTrip(db, tripId, req.user.id);
  });
  res.json(trip);
});

router.delete('/trips/:tripId/members/:userId', async (req, res) => {
  const tripId = id(req.params.tripId);
  const userId = id(req.params.userId);
  const leaving = req.user.id === userId;
  await transaction(async (db) => {
    const trip = await lockTrip(db, tripId, req.user.id, !leaving);
    if (trip.owner_id === userId) throw new HttpError(409, 'Организатор не может покинуть собственную поездку.');
    const { rowCount } = await db.query("UPDATE trip_members SET status = $3 WHERE trip_id = $1 AND user_id = $2 AND status = 'active'", [tripId, userId, leaving ? 'left' : 'removed']);
    if (!rowCount) throw new HttpError(404, 'Активный участник не найден.');
  });
  res.status(204).end();
});

export default router;
