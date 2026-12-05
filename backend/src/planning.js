import { randomUUID } from 'node:crypto';
import { mkdir, writeFile } from 'node:fs/promises';
import { basename, dirname, extname } from 'node:path';
import { Router } from 'express';
import multer from 'multer';
import { date, HttpError, id, pool, text, transaction } from './support.js';
import { receiptFile, removeReceipts } from './receipts.js';
import { recognizeReceipt } from './receipt-ocr.js';
import { asMinorUnits, asMoney, currencies, currencyDigits, decimalAmount, defaultCurrency } from './money.js';
import { maxRoutePhotos, pollPhotos, publicLink, removeTripPhotos, routePhotoUpload, saveTripPhoto, tripFormBody, tripPhotoUrl } from './trip-photos.js';

const router = Router();
const tripPrefix = '/trips/:tripId';

async function accessTrip(db, req, write = false) {
  const tripId = id(req.params.tripId);
  // Записи одной поездки синхронизированы с изменением её состава и удалением.
  const lock = write ? 'FOR UPDATE OF t' : 'FOR SHARE OF t';
  const { rows: [trip] } = await db.query(`SELECT t.id, t.owner_id, t.agreed_option_id, t.start_date::text AS "startDate", t.end_date::text AS "endDate" FROM trips t WHERE t.id = $1 ${lock}`, [tripId]);
  const membership = trip && await db.query("SELECT 1 FROM trip_members WHERE trip_id = $1 AND user_id = $2 AND status = 'active' FOR SHARE", [tripId, req.user.id]);
  if (!membership?.rowCount) throw new HttpError(404, 'Поездка не найдена или недоступна.');
  return trip;
}

function dayNumber(value) {
  if (!['number', 'string'].includes(typeof value) || !/^\d{1,3}$/.test(String(value)) || Number(value) < 1 || Number(value) > 365) {
    throw new HttpError(400, 'Укажите номер дня от 1 до 365.');
  }
  return Number(value);
}

function routeTime(value) {
  if (value == null || value === '') return null;
  if (typeof value !== 'string' || !/^([01]\d|2[0-3]):[0-5]\d$/.test(value)) throw new HttpError(400, 'Укажите время в формате ЧЧ:ММ.');
  return value;
}

const citySelect = `SELECT c.id, c.destination_id AS "destinationId", coalesce(d.title, c.custom_city) AS city,
  coalesce(d.region, c.custom_country) AS country
  FROM route_cities c LEFT JOIN destinations d ON d.id = c.destination_id`;

function cityValues(body) {
  if (body.destinationId) return [id(body.destinationId), null, null];
  return [null, text(body.city, 'Город', 200), text(body.country, 'Страна', 160)];
}

router.get(`${tripPrefix}/route/cities`, async (req, res) => {
  const cities = await transaction(async (db) => {
    const trip = await accessTrip(db, req);
    const { rows } = await db.query(`${citySelect} WHERE c.trip_id = $1 ORDER BY c.id`, [trip.id]);
    return rows;
  });
  res.json(cities);
});

router.post(`${tripPrefix}/route/cities`, async (req, res) => {
  const values = cityValues(req.body ?? {});
  const city = await transaction(async (db) => {
    const trip = await accessTrip(db, req, true);
    const { rows: [created] } = await db.query(`INSERT INTO route_cities (trip_id, destination_id, custom_city, custom_country)
      VALUES ($1,$2,$3,$4) RETURNING id`, [trip.id, ...values]);
    const { rows: [result] } = await db.query(`${citySelect} WHERE c.id = $1`, [created.id]);
    return result;
  });
  res.status(201).json(city);
});

router.patch(`${tripPrefix}/route/cities/:cityId`, async (req, res) => {
  const cityId = id(req.params.cityId);
  const values = cityValues(req.body ?? {});
  const city = await transaction(async (db) => {
    const trip = await accessTrip(db, req, true);
    const result = await db.query(`UPDATE route_cities SET destination_id = $3, custom_city = $4, custom_country = $5
      WHERE id = $1 AND trip_id = $2`, [cityId, trip.id, ...values]);
    if (!result.rowCount) throw new HttpError(404, 'Город не найден.');
    const { rows: [updated] } = await db.query(`${citySelect} WHERE c.id = $1`, [cityId]);
    return updated;
  });
  res.json(city);
});

router.delete(`${tripPrefix}/route/cities/:cityId`, async (req, res) => {
  const cityId = id(req.params.cityId);
  await transaction(async (db) => {
    const trip = await accessTrip(db, req, true);
    const { rowCount } = await db.query('DELETE FROM route_cities WHERE id = $1 AND trip_id = $2', [cityId, trip.id]);
    if (!rowCount) throw new HttpError(404, 'Город не найден.');
  });
  res.status(204).end();
});

async function routeCityId(db, tripId, value) {
  if (value == null || value === '') return null;
  const cityId = id(value);
  const { rowCount } = await db.query('SELECT 1 FROM route_cities WHERE id = $1 AND trip_id = $2', [cityId, tripId]);
  if (!rowCount) throw new HttpError(400, 'Выберите город этой поездки.');
  return cityId;
}

const routeColumns = `id, city_id AS "cityId", day_number AS "dayNumber", left(start_time::text, 5) AS time,
  left(end_time::text, 5) AS "endTime", title, description, link_url AS link, completed`;
const routeSelect = `SELECT ${routeColumns}, ARRAY(SELECT photo_id FROM route_item_photos
  WHERE route_item_id = route_items.id ORDER BY photo_id) AS "photoIds" FROM route_items`;

function routeDto(tripId, { photoIds = [], ...item }) {
  const photos = photoIds.map(id => ({ id, url: tripPhotoUrl(tripId, id) }));
  return { ...item, photos, photoUrl: photos[0]?.url ?? null };
}

function routeFields(body, item = {}) {
  const time = body.time === undefined ? item.time ?? null : routeTime(body.time);
  const end = body.endTime === undefined ? item.endTime ?? null : routeTime(body.endTime);
  if (end && (!time || end <= time)) throw new HttpError(400, 'Время окончания должно быть позже начала.');
  return [
    body.dayNumber === undefined && item.id ? item.dayNumber : dayNumber(body.dayNumber),
    time, end,
    body.title === undefined && item.id ? item.title : text(body.title, 'Место', 200),
    body.description === undefined ? item.description ?? null : text(body.description, 'Описание', 3000, { optional: true }),
    body.link === undefined ? item.link ?? null : publicLink(body.link),
  ];
}

function toMinutes(time) {
  if (!time) return null;
  const [h, m] = time.split(':').map(Number);
  return h * 60 + m;
}

function fromMinutes(total) {
  const clamped = Math.min(23 * 60 + 59, Math.max(0, total));
  return `${String(Math.floor(clamped / 60)).padStart(2, '0')}:${String(clamped % 60).padStart(2, '0')}`;
}

async function checkRouteSchedule(db, tripId, cityId, [day, start, end], item) {
  if (!start || (item && item.dayNumber === day && item.time === start && item.endTime === end && String(item.cityId || '') === String(cityId || ''))) return;
  const { rows: existing } = await db.query(`SELECT id, city_id AS "cityId", title, left(start_time::text, 5) AS time,
    left(end_time::text, 5) AS "endTime" FROM route_items WHERE trip_id = $1 AND day_number = $2`, [tripId, day]);
  const s2 = toMinutes(start);
  const e2 = end ? toMinutes(end) : s2 + 30;
  for (const place of existing) {
    if (item && String(place.id) === String(item.id)) continue;
    if (!place.time) continue;
    const s1 = toMinutes(place.time);
    const e1 = place.endTime ? toMinutes(place.endTime) : s1 + 30;
    const differentCity = Boolean(place.cityId && cityId && String(place.cityId) !== String(cityId));
    if (differentCity) {
      if (!(s2 >= e1 + 60 || e2 + 60 <= s1)) {
        const nextFree = e1 + 60 <= 23 * 60 + 59 ? ` (свободно с ${fromMinutes(e1 + 60)})` : '';
        throw new HttpError(409, `В день ${day} с ${place.time}${place.endTime ? ' до ' + place.endTime : ''} запланирован другой город. Для переезда нужен перерыв минимум 1 час${nextFree}.`);
      }
    } else {
      const overlaps = (s2 < e1 && e2 > s1) || s2 === s1 || (s2 > s1 && s2 < e1) || (s1 > s2 && s1 < e2);
      if (overlaps) {
        throw new HttpError(409, `В день ${day} время пересекается с «${place.title}» (${place.time}${place.endTime ? '–' + place.endTime : ''}).`);
      }
    }
  }
}

function uploadedRoutePhotos(req) {
  const files = [...(req.files?.photo ?? []), ...(req.files?.photos ?? [])];
  if (files.reduce((bytes, file) => bytes + file.size, 0) > 10 * 1024 * 1024) {
    throw new HttpError(413, 'Общий размер новых фотографий должен быть до 10 МБ.');
  }
  return files;
}

async function updateRoutePhotos(db, tripId, item, files, removeIds = []) {
  const options = item.photoIds ?? [];
  const idsToRemove = new Set(removeIds);
  const retained = options.filter(photoId => !idsToRemove.has(photoId));
  if (retained.length + files.length > maxRoutePhotos) throw new HttpError(400, 'Можно добавить до 8 фотографий к месту.');
  await removeTripPhotos(db, tripId, options.filter(photoId => idsToRemove.has(photoId)));
  for (const file of files) {
    const photoId = await saveTripPhoto(db, tripId, file);
    await db.query('INSERT INTO route_item_photos (route_item_id, photo_id) VALUES ($1, $2)', [item.id, photoId]);
    retained.push(photoId);
  }
  return retained;
}

router.get(`${tripPrefix}/route`, async (req, res) => {
  const result = await transaction(async (db) => {
    const trip = await accessTrip(db, req);
    const { rows } = await db.query(`${routeSelect} WHERE trip_id = $1 ORDER BY day_number, start_time, sort_order, id`, [trip.id]);
    return rows.map(item => routeDto(trip.id, item));
  });
  res.json(result);
});

router.post(`${tripPrefix}/route`, routePhotoUpload, async (req, res) => {
  const body = tripFormBody(req);
  const values = routeFields(body);
  const files = uploadedRoutePhotos(req);
  const result = await transaction(async (db) => {
    const trip = await accessTrip(db, req, true);
    const cityId = await routeCityId(db, trip.id, body.cityId);
    await checkRouteSchedule(db, trip.id, cityId, values);
    const { rows: [item] } = await db.query(`INSERT INTO route_items
      (trip_id, city_id, day_number, start_time, end_time, title, description, link_url)
      VALUES ($1,$2,$3,$4,$5,$6,$7,$8) RETURNING ${routeColumns}`, [trip.id, cityId, ...values]);
    const photoIds = await updateRoutePhotos(db, trip.id, item, files);
    return routeDto(trip.id, { ...item, photoIds });
  });
  res.status(201).json(result);
});

router.patch(`${tripPrefix}/route/:itemId`, routePhotoUpload, async (req, res) => {
  const itemId = id(req.params.itemId);
  const body = tripFormBody(req);
  const files = uploadedRoutePhotos(req);
  const requestedRemovals = body.removePhotoIds ?? [];
  if (!Array.isArray(requestedRemovals) || requestedRemovals.length > maxRoutePhotos) throw new HttpError(400, 'Проверьте выбор фотографий.');
  const removeIds = requestedRemovals.map(id);
  const result = await transaction(async (db) => {
    const trip = await accessTrip(db, req, true);
    const { rows: [item] } = await db.query(`${routeSelect} WHERE id = $1 AND trip_id = $2`, [itemId, trip.id]);
    if (!item) throw new HttpError(404, 'Место не найдено.');
    if (body.completed !== undefined && typeof body.completed !== 'boolean') throw new HttpError(400, 'Некорректная отметка посещения.');
    const values = routeFields(body, item);
    const cityId = body.cityId === undefined ? item.cityId : await routeCityId(db, trip.id, body.cityId);
    await checkRouteSchedule(db, trip.id, cityId, values, item);
    const photoIds = await updateRoutePhotos(db, trip.id, item, files, body.removePhoto === true ? item.photoIds : removeIds);
    const { rows: [updated] } = await db.query(`UPDATE route_items SET city_id = $2, day_number = $3,
      start_time = $4, end_time = $5, title = $6, description = $7, link_url = $8, completed = $9
      WHERE id = $1 RETURNING ${routeColumns}`, [itemId, cityId, ...values, body.completed ?? item.completed]);
    return routeDto(trip.id, { ...updated, photoIds });
  });
  res.json(result);
});

router.delete(`${tripPrefix}/route/:itemId`, async (req, res) => {
  const itemId = id(req.params.itemId);
  await transaction(async (db) => {
    const trip = await accessTrip(db, req, true);
    const { rows: [item] } = await db.query(`${routeSelect} WHERE id = $1 AND trip_id = $2`, [itemId, trip.id]);
    if (!item) throw new HttpError(404, 'Место не найдено.');
    await removeTripPhotos(db, trip.id, item.photoIds);
    await db.query('DELETE FROM route_items WHERE id = $1 AND trip_id = $2', [itemId, trip.id]);
  });
  res.status(204).end();
});

const categories = new Set(['direction', 'accommodation', 'activity', 'plan', 'dates']);
const calendarDate = new Intl.DateTimeFormat('sv-SE', { timeZone: 'Europe/Minsk', dateStyle: 'short' });

function pollOption(value, category, tripStartDate) {
  if (category !== 'dates') return [text(value?.text, 'Вариант ответа', 240), null, null];
  const start = date(value?.startDate, 'Начало периода');
  const end = date(value?.endDate, 'Окончание периода');
  if (start < calendarDate.format()) throw new HttpError(400, 'Нельзя выбрать уже прошедшую дату.');
  if (tripStartDate && start < tripStartDate) throw new HttpError(400, 'Дата начала не может быть раньше начала поездки.');
  if (start > end) throw new HttpError(400, 'Дата окончания должна быть не раньше даты начала.');
  return [text(value?.text, 'Вариант ответа', 240, { optional: true }) || `${start} — ${end}`, start, end];
}

async function activeVoters(db, tripId) {
  const { rows } = await db.query(`SELECT u.id, u.display_name AS name FROM users u JOIN trip_members m ON m.user_id = u.id
    WHERE m.trip_id = $1 AND m.status = 'active' AND u.status = 'active' ORDER BY lower(u.display_name), u.id`, [tripId]);
  return rows;
}

async function readPolls(db, tripId, userId) {
  const eligible = await activeVoters(db, tripId);
  const eligibleIds = new Set(eligible.map(voter => voter.id));
  const { rows } = await db.query(`SELECT p.id, p.title, p.category, p.status, p.author_id AS "authorId",
    p.created_at AS "createdAt", a.display_name AS author, coalesce((
      SELECT jsonb_agg(jsonb_build_object('id', o.id::text, 'text', o.label, 'startDate', o.start_date,
        'endDate', o.end_date, 'description', o.description, 'price', o.price_note, 'link', o.link_url,
        'photoId', o.photo_id::text, 'voters', coalesce((SELECT jsonb_agg(jsonb_build_object('id', u.id::text, 'name', u.display_name)
          ORDER BY u.display_name, u.id) FROM votes v JOIN users u ON u.id = v.user_id WHERE v.option_id = o.id), '[]'::jsonb)) ORDER BY o.id)
      FROM poll_options o WHERE o.poll_id = p.id), '[]'::jsonb) AS options
    FROM polls p JOIN users a ON a.id = p.author_id WHERE p.trip_id = $1 ORDER BY p.created_at DESC, p.id DESC`, [tripId]);
  return rows.map((poll) => {
    const voted = new Set(poll.options.flatMap((option) => option.voters.map((voter) => voter.id)));
    const waitingFor = eligible.filter(voter => !voted.has(voter.id)).map(voter => voter.name);
    const totalVoters = voted.size;
    const mostVotes = Math.max(0, ...poll.options.map((option) => option.voters.length));
    const leaders = poll.options.filter((option) => option.voters.length === mostVotes);
    const winnerId = poll.status === 'closed' && mostVotes && leaders.length === 1 ? leaders[0].id : null;
    const myOptionIds = poll.options.filter((option) => option.voters.some((voter) => voter.id === userId)).map((option) => option.id);
    const options = poll.options.map(({ photoId, ...option }) => {
      const eligibleVotes = option.voters.filter(voter => eligibleIds.has(voter.id)).length;
      return { ...option, votes: option.voters.length, eligibleVotes, photoUrl: tripPhotoUrl(tripId, photoId),
        voters: option.voters.map(voter => voter.name), percent: totalVoters ? Math.round(option.voters.length * 100 / totalVoters) : 0,
        matchesEveryone: eligible.length > 0 && eligibleVotes === eligible.length, isWinner: option.id === winnerId };
    });
    return { ...poll, status: poll.status === 'open' ? 'active' : 'closed', totalVoters, eligibleCount: eligible.length,
      waitingFor, myOptionIds, myVote: myOptionIds[0] ?? null, options };
  });
}

async function findPoll(db, tripId, value) {
  const { rows: [poll] } = await db.query('SELECT * FROM polls WHERE id = $1 AND trip_id = $2 FOR UPDATE', [id(value), tripId]);
  if (!poll) throw new HttpError(404, 'Голосование не найдено.');
  return poll;
}

function assertOpen(poll) {
  if (poll.status !== 'open') throw new HttpError(409, 'Голосование уже завершено.');
}

router.get(`${tripPrefix}/polls`, async (req, res) => {
  const polls = await transaction(async (db) => {
    const trip = await accessTrip(db, req);
    return readPolls(db, trip.id, req.user.id);
  });
  res.json(polls);
});

router.post(`${tripPrefix}/polls`, pollPhotos, async (req, res) => {
  const { title, category, options } = tripFormBody(req);
  if (!categories.has(category)) throw new HttpError(400, 'Выберите тему голосования.');
  const minimum = category === 'dates' ? 1 : 2;
  if (!Array.isArray(options) || options.length < minimum || options.length > 30) {
    throw new HttpError(400, `Добавьте от ${minimum} до 30 вариантов.`);
  }
  const values = options.map((option) => pollOption(option, category));
  const keys = values.map(([label, start, end]) => category === 'dates' ? `${start}/${end}` : label.toLowerCase());
  if (new Set(keys).size !== values.length) throw new HttpError(400, 'Варианты должны отличаться.');
  const question = text(title, 'Вопрос', 200);
  const files = req.files ?? [];
  const photoIndexes = options.map(option => option?.photoIndex).filter(index => index != null);
  if (photoIndexes.length !== files.length || new Set(photoIndexes).size !== files.length
      || photoIndexes.some(index => !Number.isInteger(index) || index < 0 || index >= files.length)) {
    throw new HttpError(400, 'Проверьте фотографии вариантов.');
  }
  const details = options.map(option => [
    text(option?.description, 'Описание', 3000, { optional: true }), publicLink(option?.link),
    text(option?.price, 'Стоимость', 120, { optional: true }),
  ]);
  const result = await transaction(async (db) => {
    const trip = await accessTrip(db, req, true);
    if (category === 'dates' && String(trip.owner_id) !== String(req.user.id)) {
      throw new HttpError(403, 'Согласование дат запускает организатор поездки.');
    }
    if (category === 'dates' && trip.startDate) {
      options.forEach((option) => pollOption(option, category, trip.startDate));
    }
    if (category === 'dates') {
      const existing = await db.query("SELECT 1 FROM polls WHERE trip_id = $1 AND category = 'dates' AND status = 'open'", [trip.id]);
      if (existing.rowCount) throw new HttpError(409, 'В поездке уже открыт опрос по датам.');
    }
    const { rows: [poll] } = await db.query('INSERT INTO polls (trip_id, author_id, title, category) VALUES ($1,$2,$3,$4) RETURNING id', [trip.id, req.user.id, question, category]);
    for (const [index, option] of values.entries()) {
      const photoIndex = options[index]?.photoIndex;
      const photoId = photoIndex == null ? null : await saveTripPhoto(db, trip.id, files[photoIndex]);
      await db.query(`INSERT INTO poll_options (poll_id, label, start_date, end_date, description, link_url, price_note, photo_id)
        VALUES ($1,$2,$3,$4,$5,$6,$7,$8)`, [poll.id, ...option, ...details[index], photoId]);
    }
    return (await readPolls(db, trip.id, req.user.id)).find((entry) => entry.id === poll.id);
  });
  res.status(201).json(result);
});

router.post(`${tripPrefix}/polls/:pollId/options`, async (req, res) => {
  const result = await transaction(async (db) => {
    const trip = await accessTrip(db, req, true);
    const option = pollOption(req.body, 'dates', trip.startDate);
    const poll = await findPoll(db, trip.id, req.params.pollId);
    assertOpen(poll);
    if (poll.category !== 'dates') throw new HttpError(400, 'Интервал можно предложить в опросе по датам.');
    const { rows: [limits] } = await db.query('SELECT count(*)::int AS count, bool_or(start_date = $2 AND end_date = $3) AS duplicate FROM poll_options WHERE poll_id = $1', [poll.id, option[1], option[2]]);
    if (limits.duplicate) throw new HttpError(409, 'Такой интервал уже предложен.');
    if (limits.count >= 60) throw new HttpError(409, 'Достигнут лимит вариантов в опросе.');
    const { rows: [created] } = await db.query(`INSERT INTO poll_options (poll_id, label, start_date, end_date) VALUES ($1,$2,$3,$4)
      RETURNING id, label AS text, start_date::text AS "startDate", end_date::text AS "endDate"`, [poll.id, ...option]);
    return created;
  });
  res.status(201).json(result);
});

router.put(`${tripPrefix}/polls/:pollId/vote`, async (req, res) => {
  const requested = req.body?.optionIds;
  if (!Array.isArray(requested) || requested.length > 60) throw new HttpError(400, 'Передайте список выбранных вариантов.');
  const optionIds = [...new Set(requested.map(id))];
  await transaction(async (db) => {
    const trip = await accessTrip(db, req, true);
    const poll = await findPoll(db, trip.id, req.params.pollId);
    assertOpen(poll);
    if (poll.category !== 'dates' && optionIds.length > 1) throw new HttpError(400, 'Выберите один вариант.');
    const valid = await db.query('SELECT id FROM poll_options WHERE poll_id = $1 AND id = ANY($2::bigint[])', [poll.id, optionIds]);
    if (valid.rowCount !== optionIds.length) throw new HttpError(400, 'Выбран неизвестный вариант.');
    await db.query(`DELETE FROM votes v USING poll_options o WHERE v.option_id = o.id AND o.poll_id = $1
      AND v.user_id = $2 AND NOT (v.option_id = ANY($3::bigint[]))`, [poll.id, req.user.id, optionIds]);
    await db.query(`INSERT INTO votes (option_id,user_id) SELECT option_id,$2 FROM unnest($1::bigint[]) AS choice(option_id)
      WHERE NOT EXISTS (SELECT 1 FROM votes v WHERE v.option_id = choice.option_id AND v.user_id = $2)`, [optionIds, req.user.id]);
  });
  res.status(204).end();
});

router.patch(`${tripPrefix}/polls/:pollId/close`, async (req, res) => {
  await transaction(async (db) => {
    const trip = await accessTrip(db, req, true);
    const poll = await findPoll(db, trip.id, req.params.pollId);
    if (![trip.owner_id, poll.author_id].includes(req.user.id)) throw new HttpError(403, 'Завершить голосование может его автор или организатор.');
    if (poll.status === 'open') {
      await db.query("UPDATE polls SET status = 'closed', closed_at = now() WHERE id = $1", [poll.id]);
      if (poll.category === 'dates') {
        const { rows: options } = await db.query(`SELECT o.id, o.start_date::text, o.end_date::text, count(v.user_id)::int AS votes
          FROM poll_options o LEFT JOIN votes v ON v.option_id = o.id
          WHERE o.poll_id = $1 GROUP BY o.id ORDER BY votes DESC, o.id`, [poll.id]);
        const maxVotes = options[0]?.votes || 0;
        const leaders = maxVotes > 0 ? options.filter(o => o.votes === maxVotes) : [];
        if (leaders.length === 1) {
          await db.query('UPDATE trips SET start_date = $2, end_date = $3, agreed_option_id = $4 WHERE id = $1',
            [trip.id, leaders[0].start_date, leaders[0].end_date, leaders[0].id]);
        }
      }
    }
  });
  res.status(204).end();
});

router.patch(`${tripPrefix}/polls/:pollId/confirm-date`, async (req, res) => {
  const optionId = id(req.body?.optionId);
  await transaction(async (db) => {
    const trip = await accessTrip(db, req, true);
    if (trip.owner_id !== req.user.id) throw new HttpError(403, 'Даты утверждает организатор поездки.');
    const poll = await findPoll(db, trip.id, req.params.pollId);
    if (poll.category !== 'dates') throw new HttpError(400, 'Выберите вариант согласования дат.');
    const { rows: [option] } = await db.query('SELECT start_date::text, end_date::text FROM poll_options WHERE id = $1 AND poll_id = $2', [optionId, poll.id]);
    if (!option) throw new HttpError(400, 'Период не найден.');
    await db.query('UPDATE trips SET start_date = $2, end_date = $3, agreed_option_id = $4 WHERE id = $1',
      [trip.id, option.start_date, option.end_date, optionId]);
    if (poll.status === 'open') {
      await db.query("UPDATE polls SET status = 'closed', closed_at = now() WHERE id = $1", [poll.id]);
    }
  });
  res.status(204).end();
});

function moneyUnits(value, digits) {
  const input = String(value ?? '').trim().replace(',', '.');
  const match = input.match(/^\d{1,10}(?:\.(\d{1,4}))?$/);
  if (!match || (match[1] || '').replace(/0+$/, '').length > digits) {
    throw new HttpError(400, 'Проверьте сумму и количество знаков после запятой для выбранной валюты.');
  }
  const units = asMinorUnits(input, digits);
  if (!units) throw new HttpError(400, 'Сумма должна быть больше нуля.');
  return units;
}

function readShares(value) {
  let list = value;
  if (typeof value === 'string') {
    try { list = JSON.parse(value); } catch { throw new HttpError(400, 'Проверьте список участников расхода.'); }
  }
  if (!Array.isArray(list) || list.length < 1 || list.length > 200) throw new HttpError(400, 'Выберите участников расхода.');
  return [...new Set(list.map(id))].sort((a, b) => a.length - b.length || a.localeCompare(b));
}

const upload = multer({ storage: multer.memoryStorage(), limits: { fileSize: 10 * 1024 * 1024, files: 1, fields: 10, parts: 12, fieldSize: 256000 } }).single('receipt');

function receiptExtension(file) {
  if (!file) return null;
  const bytes = file.buffer;
  if (file.mimetype === 'application/pdf' && bytes.subarray(0, 5).toString('ascii') === '%PDF-') return 'pdf';
  if (file.mimetype === 'image/png' && bytes.subarray(0, 8).equals(Buffer.from('89504e470d0a1a0a', 'hex'))) return 'png';
  if (file.mimetype === 'image/jpeg' && bytes.subarray(0, 3).equals(Buffer.from('ffd8ff', 'hex'))) return 'jpg';
  throw new HttpError(400, 'Чек должен быть файлом PDF, PNG или JPEG.');
}

async function checkUploadAccess(req, res, next) {
  const result = await pool.query("SELECT 1 FROM trip_members WHERE trip_id = $1 AND user_id = $2 AND status = 'active'", [id(req.params.tripId), req.user.id]);
  if (!result.rowCount) throw new HttpError(404, 'Поездка не найдена или недоступна.');
  next();
}

async function readExpenses(db, tripId) {
  const { rows } = await db.query(`SELECT e.id, e.title, e.amount::text, e.currency, e.split_mode AS "splitMode", e.paid_by AS "paidById", u.display_name AS "paidBy",
    e.created_by AS "createdById", e.spent_on::text AS date, e.receipt_path,
    coalesce((SELECT jsonb_agg(jsonb_build_object('id', s.user_id::text, 'name', m.display_name, 'amount', s.amount::text) ORDER BY s.user_id)
      FROM expense_shares s JOIN users m ON m.id = s.user_id WHERE s.expense_id = e.id), '[]'::jsonb) AS shares
    FROM expenses e JOIN users u ON u.id = e.paid_by WHERE e.trip_id = $1 ORDER BY e.spent_on DESC, e.id DESC`, [tripId]);
  const { rows: items } = await db.query(`SELECT i.id, i.expense_id AS "expenseId", i.title, i.amount::text,
    coalesce((SELECT jsonb_agg(jsonb_build_object('id', u.id::text, 'name', u.display_name) ORDER BY u.id)
      FROM expense_item_claims c JOIN users u ON u.id = c.user_id WHERE c.item_id = i.id), '[]'::jsonb) AS claimants
    FROM expense_items i JOIN expenses e ON e.id = i.expense_id WHERE e.trip_id = $1 ORDER BY i.sort_order, i.id`, [tripId]);
  const byExpense = new Map();
  for (const item of items) {
    if (!byExpense.has(item.expenseId)) byExpense.set(item.expenseId, []);
    byExpense.get(item.expenseId).push(item);
  }
  for (const expense of rows) expense.items = byExpense.get(expense.id) || [];
  return rows;
}

function unallocatedUnits(expense, digits) {
  return expense.items.filter(item => !item.claimants.length).reduce((sum, item) => sum + asMinorUnits(item.amount, digits), 0n);
}

function budgetOf(expenses, activeMembers, currency) {
  const digits = currencyDigits(currency);
  const balances = new Map(activeMembers.map((member) => [member.id, { ...member, units: 0n }]));
  function add(id, name, units) {
    if (!balances.has(id)) balances.set(id, { id, name, units: 0n });
    balances.get(id).units += units;
  }
  let total = 0n;
  for (const expense of expenses) {
    const amount = asMinorUnits(expense.amount, digits);
    total += amount;
    add(expense.paidById, expense.paidBy, amount);
    for (const share of expense.shares) add(share.id, share.name, -asMinorUnits(share.amount, digits));
  }

  const parties = [...balances.values()];
  const debtors = parties.filter((party) => party.units < 0n).map((party) => ({ ...party, remaining: -party.units }));
  const creditors = parties.filter((party) => party.units > 0n).map((party) => ({ ...party, remaining: party.units }));
  const settlements = [];
  let debtorIndex = 0;
  let creditorIndex = 0;
  while (debtorIndex < debtors.length && creditorIndex < creditors.length) {
    const from = debtors[debtorIndex];
    const to = creditors[creditorIndex];
    const units = from.remaining < to.remaining ? from.remaining : to.remaining;
    settlements.push({ from: from.name, fromId: from.id, to: to.name, toId: to.id, amount: asMoney(units, digits) });
    from.remaining -= units;
    to.remaining -= units;
    if (!from.remaining) debtorIndex++;
    if (!to.remaining) creditorIndex++;
  }
  const totalSpent = asMoney(total, digits);
  return { currency, balances: parties.map(({ id, name, units }) => ({ id, name, amount: asMoney(units, digits) })), settlements,
    totalSpent, perPerson: activeMembers.length ? totalSpent / activeMembers.length : 0,
    unallocatedTotal: asMoney(expenses.reduce((sum, expense) => sum + unallocatedUnits(expense, digits), 0n), digits) };
}

function budgetByCurrency(expenses, members) {
  const grouped = new Map();
  for (const expense of expenses) {
    if (!grouped.has(expense.currency)) grouped.set(expense.currency, []);
    grouped.get(expense.currency).push(expense);
  }
  const byCurrency = [...grouped.keys()].sort().map(currency => budgetOf(grouped.get(currency), members, currency));
  // Прежние поля содержат бюджет в BYN для старых клиентов.
  const base = byCurrency.find(entry => entry.currency === defaultCurrency) ?? budgetOf([], members, defaultCurrency);
  return { ...base, byCurrency };
}

router.get(`${tripPrefix}/expenses`, async (req, res) => {
  const data = await transaction(async (db) => {
    const trip = await accessTrip(db, req);
    const expenses = await readExpenses(db, trip.id);
    const { rows: members } = await db.query(`SELECT u.id, u.display_name AS name FROM trip_members tm JOIN users u ON u.id = tm.user_id
      WHERE tm.trip_id = $1 AND tm.status = 'active' ORDER BY u.id`, [trip.id]);
    const budget = budgetByCurrency(expenses, members);
    return { budget, expenses: expenses.map(({ receipt_path, shares, amount, ...expense }) => {
      const digits = currencyDigits(expense.currency);
      const unallocated = unallocatedUnits(expense, digits);
      const hasReceipt = Boolean(receiptFile(receipt_path));
      return { ...expense,
        amount: Number(amount), splitWith: shares.map(share => share.name), splitWithIds: shares.map(share => share.id),
        unallocatedAmount: asMoney(unallocated, digits),
        shares: shares.map(share => ({ ...share,
          amount: asMoney(asMinorUnits(share.amount, digits) - (share.id === expense.paidById ? unallocated : 0n), digits),
        })),
        items: expense.items.map(item => ({ ...item, amount: Number(item.amount) })),
        receiptUrl: hasReceipt ? `/api/trips/${trip.id}/expenses/${expense.id}/receipt` : null,
        receiptName: hasReceipt ? `Чек${extname(receipt_path)}` : null,
      };
    }) };
  });
  res.json(data);
});

function mayEditExpense(expense, trip, userId) {
  if (![expense.created_by, trip.owner_id].includes(userId)) throw new HttpError(403, 'Изменить расход может его автор или организатор.');
}

async function writeShares(db, expenseId, shares, units, digits) {
  const count = BigInt(shares.length);
  const base = units / count;
  const remainder = units % count;
  const values = shares.map((_, index) => decimalAmount(base + (BigInt(index) < remainder ? 1n : 0n), digits));
  await db.query(`INSERT INTO expense_shares (expense_id,user_id,amount)
    SELECT $1, share.user_id, share.amount FROM unnest($2::bigint[],$3::numeric[]) AS share(user_id,amount)`, [expenseId, shares, values]);
}

function readItems(value, digits) {
  let items = value;
  if (typeof value === 'string') {
    try { items = JSON.parse(value); } catch { throw new HttpError(400, 'Проверьте позиции чека.'); }
  }
  if (!Array.isArray(items) || !items.length || items.length > 200) throw new HttpError(400, 'Добавьте от 1 до 200 позиций чека.');
  const result = items.map(item => ({ id: item?.id ? id(item.id) : null,
    title: text(item?.title, 'Позиция чека', 240), units: moneyUnits(item?.amount, digits) }));
  const ids = result.map(item => item.id).filter(Boolean);
  if (new Set(ids).size !== ids.length) throw new HttpError(400, 'Позиции чека не должны повторяться по идентификатору.');
  return result;
}

async function saveItems(db, expenseId, items, digits) {
  const { rows: previous } = await db.query('SELECT id FROM expense_items WHERE expense_id = $1', [expenseId]);
  const existing = new Set(previous.map(item => item.id));
  const retained = items.map(item => item.id).filter(Boolean);
  if (retained.some(itemId => !existing.has(itemId))) throw new HttpError(409, 'Позиции чека изменились. Обновите страницу.');
  await db.query('DELETE FROM expense_items WHERE expense_id = $1 AND NOT (id = ANY($2::bigint[]))', [expenseId, retained]);
  for (const [index, item] of items.entries()) {
    if (item.id) {
      await db.query('UPDATE expense_items SET title=$2, amount=$3, sort_order=$4 WHERE id=$1', [item.id, item.title, decimalAmount(item.units, digits), index]);
    } else {
      await db.query('INSERT INTO expense_items (expense_id,title,amount,sort_order) VALUES ($1,$2,$3,$4)', [expenseId, item.title, decimalAmount(item.units, digits), index]);
    }
  }
}

async function recalculateItemShares(db, expenseId, payer, digits) {
  const { rows: items } = await db.query(`SELECT i.amount::text,
    ARRAY(SELECT user_id::text FROM expense_item_claims WHERE item_id=i.id ORDER BY user_id) AS users
    FROM expense_items i WHERE i.expense_id=$1 ORDER BY i.sort_order,i.id`, [expenseId]);
  const amounts = new Map();
  for (const item of items) {
    // Невыбранная позиция временно остаётся у плательщика, сохраняя баланс долей.
    const users = item.users.length ? item.users : [payer];
    const units = asMinorUnits(item.amount, digits);
    const count = BigInt(users.length);
    for (const [index, userId] of users.entries()) {
      const share = units / count + (BigInt(index) < units % count ? 1n : 0n);
      amounts.set(userId, (amounts.get(userId) || 0n) + share);
    }
  }
  await db.query('DELETE FROM expense_shares WHERE expense_id=$1', [expenseId]);
  await db.query(`INSERT INTO expense_shares (expense_id,user_id,amount)
    SELECT $1, s.user_id, s.amount FROM unnest($2::bigint[],$3::numeric[]) AS s(user_id,amount)`,
  [expenseId, [...amounts.keys()], [...amounts.values()].map(units => decimalAmount(units, digits))]);
}

async function saveExpense(req, res, editing) {
  const body = req.body ?? {};
  const expenseId = editing ? id(req.params.expenseId) : null;
  const extension = receiptExtension(req.file);
  const newKey = extension ? `${randomUUID()}.${extension}` : null;
  let savedNewFile = false;
  let oldKey;
  let resultId;
  try {
    resultId = await transaction(async (db) => {
      const trip = await accessTrip(db, req, true);
      let old;
      let oldShares = [];
      if (editing) {
        const previous = await db.query('SELECT *, spent_on::text AS spent_iso FROM expenses WHERE id = $1 AND trip_id = $2 FOR UPDATE', [expenseId, trip.id]);
        old = previous.rows[0];
        if (!old) throw new HttpError(404, 'Расход не найден.');
        mayEditExpense(old, trip, req.user.id);
        oldShares = (await db.query('SELECT user_id FROM expense_shares WHERE expense_id = $1 ORDER BY user_id', [old.id])).rows.map((share) => share.user_id);
      }
      const title = body.title === undefined && old ? old.title : text(body.title, 'Расход', 200);
      const currency = body.currency === undefined ? old?.currency ?? defaultCurrency : body.currency;
      if (!currencies.has(currency)) throw new HttpError(400, 'Выберите валюту расхода.');
      const digits = currencyDigits(currency);
      const units = moneyUnits(body.amount ?? old?.amount, digits);
      const amount = decimalAmount(units, digits);
      const payer = id(body.paidById ?? old?.paid_by ?? req.user.id);
      const spent = date(body.date ?? old?.spent_iso, 'Дата расхода');
      if (trip.startDate && spent < trip.startDate) throw new HttpError(400, 'Дата расхода не может быть раньше начала поездки.');
      const splitMode = body.splitMode ?? old?.split_mode ?? 'equal';
      if (!['equal', 'items'].includes(splitMode)) throw new HttpError(400, 'Проверьте способ разделения расхода.');
      let items;
      if (splitMode === 'items') {
        const previousItems = old && body.items === undefined ? (await db.query('SELECT id,title,amount::text FROM expense_items WHERE expense_id=$1 ORDER BY sort_order,id', [old.id])).rows : undefined;
        items = readItems(body.items ?? previousItems, digits);
        if (items.reduce((sum, item) => sum + item.units, 0n) !== units) throw new HttpError(400, 'Сумма позиций должна совпадать с суммой расхода. Проверьте распознанный чек.');
      }
      const shares = splitMode === 'items' ? [] : body.splitWithIds === undefined && old ? oldShares : readShares(body.splitWithIds);
      const { rows: members } = await db.query('SELECT user_id, status FROM trip_members WHERE trip_id = $1 AND user_id = ANY($2::bigint[])', [trip.id, [...new Set([...shares, payer])]]);
      const byId = new Map(members.map((member) => [member.user_id, member.status]));
      if (!byId.has(payer) || (byId.get(payer) !== 'active' && payer !== old?.paid_by) ||
          shares.some((share) => !byId.has(share) || (byId.get(share) !== 'active' && !oldShares.includes(share)))) {
        throw new HttpError(400, 'Плательщик и получатели долей должны быть участниками поездки.');
      }
      oldKey = old?.receipt_path;
      const remove = body.removeReceipt === true || body.removeReceipt === 'true';
      const key = newKey ?? (remove ? null : oldKey ?? null);
      if (newKey) {
        const path = receiptFile(newKey);
        await mkdir(dirname(path), { recursive: true });
        try {
          await writeFile(path, req.file.buffer, { flag: 'wx' });
          savedNewFile = true;
        } catch (error) {
          if (error.code !== 'EEXIST') await removeReceipts([newKey]);
          throw error;
        }
      }
      let updatedId = expenseId;
      if (editing) {
        await db.query('UPDATE expenses SET title=$2, amount=$3, paid_by=$4, spent_on=$5, receipt_path=$6, split_mode=$7, currency=$8 WHERE id=$1', [expenseId, title, amount, payer, spent, key, splitMode, currency]);
      } else {
        const { rows: [row] } = await db.query(`INSERT INTO expenses (trip_id,created_by,title,amount,paid_by,spent_on,receipt_path,split_mode,currency)
          VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) RETURNING id`, [trip.id, req.user.id, title, amount, payer, spent, key, splitMode, currency]);
        updatedId = row.id;
      }
      const preserveShares = old && old.split_mode === 'equal' && old.currency === currency &&
        asMinorUnits(old.amount, digits) === units && shares.length === oldShares.length && shares.every(share => oldShares.includes(share));
      if (splitMode === 'items') {
        await saveItems(db, updatedId, items, digits);
        await recalculateItemShares(db, updatedId, payer, digits);
      } else if (!preserveShares) {
        await db.query('DELETE FROM expense_items WHERE expense_id=$1', [updatedId]);
        if (editing) await db.query('DELETE FROM expense_shares WHERE expense_id = $1', [updatedId]);
        await writeShares(db, updatedId, shares, units, digits);
      }
      return updatedId;
    });
  } catch (error) {
    if (savedNewFile) await removeReceipts([newKey]);
    throw error;
  }
  if (oldKey && (newKey || body.removeReceipt === true || body.removeReceipt === 'true')) await removeReceipts([oldKey]);
  res.status(editing ? 200 : 201).json({ id: resultId });
}

router.post(`${tripPrefix}/expenses`, checkUploadAccess, upload, (req, res) => saveExpense(req, res, false));
router.patch(`${tripPrefix}/expenses/:expenseId`, checkUploadAccess, upload, (req, res) => saveExpense(req, res, true));

router.post(`${tripPrefix}/expenses/recognize`, checkUploadAccess, upload, async (req, res) => {
  if (!req.file) throw new HttpError(400, 'Прикрепите чек.');
  res.json(await recognizeReceipt(req.file, receiptExtension(req.file)));
});

router.put(`${tripPrefix}/expenses/:expenseId/items/selection`, async (req, res) => {
  const itemIds = req.body?.itemIds;
  if (!Array.isArray(itemIds) || itemIds.length > 200) throw new HttpError(400, 'Проверьте выбранные позиции.');
  const selected = [...new Set(itemIds.map(id))];
  await transaction(async db => {
    const trip = await accessTrip(db, req, true);
    const { rows: [expense] } = await db.query('SELECT * FROM expenses WHERE id=$1 AND trip_id=$2 FOR UPDATE', [id(req.params.expenseId), trip.id]);
    if (!expense) throw new HttpError(404, 'Расход не найден.');
    if (expense.split_mode !== 'items') throw new HttpError(409, 'В этом расходе используется равное разделение.');
    const { rows } = await db.query('SELECT id FROM expense_items WHERE expense_id=$1 AND id=ANY($2::bigint[])', [expense.id, selected]);
    if (rows.length !== selected.length) throw new HttpError(409, 'Позиции чека изменились. Обновите страницу.');
    await db.query(`DELETE FROM expense_item_claims c USING expense_items i
      WHERE c.item_id=i.id AND i.expense_id=$1 AND c.user_id=$2`, [expense.id, req.user.id]);
    await db.query('INSERT INTO expense_item_claims (item_id,user_id) SELECT unnest($1::bigint[]),$2', [selected, req.user.id]);
    await recalculateItemShares(db, expense.id, expense.paid_by, currencyDigits(expense.currency));
  });
  res.status(204).end();
});

router.delete(`${tripPrefix}/expenses/:expenseId`, async (req, res) => {
  const expenseId = id(req.params.expenseId);
  const key = await transaction(async (db) => {
    const trip = await accessTrip(db, req, true);
    const { rows: [expense] } = await db.query('SELECT * FROM expenses WHERE id = $1 AND trip_id = $2 FOR UPDATE', [expenseId, trip.id]);
    if (!expense) throw new HttpError(404, 'Расход не найден.');
    mayEditExpense(expense, trip, req.user.id);
    await db.query('DELETE FROM expenses WHERE id = $1', [expenseId]);
    return expense.receipt_path;
  });
  await removeReceipts([key]);
  res.status(204).end();
});

router.get(`${tripPrefix}/expenses/:expenseId/receipt`, async (req, res, next) => {
  const { rows: [expense] } = await pool.query(`SELECT e.receipt_path FROM expenses e
    JOIN trip_members tm ON tm.trip_id = e.trip_id AND tm.user_id = $3 AND tm.status = 'active'
    WHERE e.id = $1 AND e.trip_id = $2`, [id(req.params.expenseId), id(req.params.tripId), req.user.id]);
  const path = receiptFile(expense?.receipt_path);
  if (!path) throw new HttpError(404, 'Чек не найден.');
  res.set('Content-Security-Policy', 'sandbox');
  res.sendFile(basename(path), { root: dirname(path), cacheControl: false }, (error) => {
    if (error) next(error.status === 404 ? new HttpError(404, 'Файл чека не найден.') : error);
  });
});

export default router;
