import { createHash, randomBytes } from 'node:crypto';
import { pool, sessionCookieOptions, transaction } from './support.js';

const cookiePrefix = 'poputno_saved_';
const cookieOptions = { ...sessionCookieOptions, path: '/api/auth' };
const lifetime = 30 * 24 * 60 * 60 * 1000;
const maximum = 10000;
const remembered = new Map();

function tokenHash(token) {
  return createHash('sha256').update(token).digest('hex');
}

function savedTokens(req) {
  const tokens = new Map();
  for (const [, userId, token] of (req.headers.cookie || '').matchAll(/(?:^|;\s*)poputno_saved_([1-9]\d{0,18})=([\da-f]{64})(?=;|$)/g)) {
    if (!tokens.has(userId)) tokens.set(userId, token);
  }
  return tokens;
}

function removeToken(token, userId) {
  if (!token) return;
  const key = tokenHash(token);
  if (remembered.get(key)?.userId === userId) remembered.delete(key);
}

export function revokeSavedLogins(userId) {
  for (const [key, login] of remembered) {
    if (login.userId === String(userId)) remembered.delete(key);
  }
}

export async function restoreLegacySavedLogins() {
  const logins = await transaction(async db => {
    await db.query("SELECT pg_advisory_xact_lock(hashtext('poputno:saved-logins-migration'))");
    const { rows: [schema] } = await db.query("SELECT to_regclass('public.saved_logins') AS name");
    if (!schema.name) return [];
    const { rows } = await db.query(`SELECT token_hash, user_id, encode(password_fingerprint, 'hex') AS fingerprint,
      expires_at FROM public.saved_logins WHERE expires_at > now() ORDER BY expires_at DESC LIMIT $1`, [maximum]);
    await db.query('DROP TABLE public.saved_logins');
    return rows;
  });
  for (const login of logins.reverse()) remembered.set(login.token_hash, {
    userId: login.user_id, fingerprint: login.fingerprint, expires: login.expires_at.getTime(),
  });
}

export async function rememberLogin(res, user) {
  const userId = String(user.id);
  const { rowCount } = await pool.query("SELECT 1 FROM users WHERE id = $1 AND password_hash = $2 AND status = 'active'",
    [userId, user.password_hash]);
  if (!rowCount) return;
  removeToken(savedTokens(res.req).get(userId), userId);
  const now = Date.now();
  for (const [key, login] of remembered) {
    if (login.expires <= now) remembered.delete(key);
  }
  if (remembered.size >= maximum) remembered.delete(remembered.keys().next().value);
  const token = randomBytes(32).toString('hex');
  remembered.set(tokenHash(token), { userId, fingerprint: tokenHash(user.password_hash), expires: now + lifetime });
  res.cookie(cookiePrefix + userId, token, { ...cookieOptions, maxAge: lifetime });
}

export async function savedUsers(req, userId) {
  const now = Date.now();
  const entries = new Map();
  for (const [id, token] of savedTokens(req)) {
    if (userId && id !== userId) continue;
    const key = tokenHash(token);
    const login = remembered.get(key);
    if (login?.userId === id && login.expires > now) entries.set(id, key);
  }
  if (!entries.size) return [];
  const { rows } = await pool.query("SELECT * FROM users WHERE id = ANY($1::bigint[]) AND status = 'active' ORDER BY lower(display_name), id",
    [[...entries.keys()]]);
  return rows.filter(user => remembered.get(entries.get(user.id))?.fingerprint === tokenHash(user.password_hash));
}

export function forgetLogin(res, userId) {
  removeToken(savedTokens(res.req).get(userId), userId);
  res.clearCookie(cookiePrefix + userId, cookieOptions);
}
