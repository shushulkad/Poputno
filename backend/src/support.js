import { randomBytes, scrypt, timingSafeEqual } from 'node:crypto';
import { promisify } from 'node:util';
import { config } from 'dotenv';
import pg from 'pg';

config({ quiet: true });

export class HttpError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

export const pool = new pg.Pool({
  host: process.env.PGHOST || '127.0.0.1',
  database: process.env.PGDATABASE || 'poputno',
  user: process.env.PGUSER || 'postgres',
  password: process.env.PGPASSWORD,
  port: Number(process.env.PGPORT || 5432),
  connectionTimeoutMillis: 5000,
  statement_timeout: 15000,
});
pool.on('error', (error) => console.error('Разорвано подключение PostgreSQL:', error.code));

// Все запросы транзакции используют одно соединение из пула.
export async function transaction(work) {
  const client = await pool.connect();
  let connectionError;
  try {
    await client.query('BEGIN');
    const result = await work(client);
    await client.query('COMMIT');
    return result;
  } catch (error) {
    try { await client.query('ROLLBACK'); }
    catch (rollbackError) { connectionError = rollbackError; }
    throw error;
  } finally {
    client.release(connectionError);
  }
}

export function text(value, label, max, { optional = false } = {}) {
  if (optional && (value == null || (typeof value === 'string' && !value.trim()))) return null;
  if (typeof value !== 'string' || !value.trim() || value.trim().length > max || value.includes('\0')) {
    throw new HttpError(400, `Проверьте поле «${label}». Допустимая длина — до ${max} символов.`);
  }
  return value.trim();
}

export function id(value) {
  const identifier = typeof value === 'number' && Number.isSafeInteger(value) ? String(value) : value;
  if (typeof identifier !== 'string' || !/^[1-9]\d{0,18}$/.test(identifier) || BigInt(identifier) > 9223372036854775807n) {
    throw new HttpError(400, 'Некорректный идентификатор.');
  }
  return identifier;
}

export function date(value, label, { optional = false } = {}) {
  if (optional && (value === '' || value == null)) return null;
  if (typeof value === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(value) && !value.startsWith('0000')) {
    const parsed = new Date(`${value}T00:00:00Z`);
    if (!Number.isNaN(parsed.valueOf()) && parsed.toISOString().slice(0, 10) === value) return value;
  }
  throw new HttpError(400, `Проверьте дату в поле «${label}».`);
}

const derive = promisify(scrypt);
const scryptOptions = { N: 32768, r: 8, p: 3, maxmem: 64 * 1024 * 1024 };

export async function hashPassword(password) {
  const salt = randomBytes(16);
  const key = await derive(password, salt, 64, scryptOptions);
  return `scrypt-v1:${salt.toString('hex')}:${key.toString('hex')}`;
}

export async function verifyPassword(password, stored) {
  if (typeof password !== 'string' || password.length > 128) return false;
  const valid = typeof stored === 'string' && /^scrypt-v1:[\da-f]{32}:[\da-f]{128}$/.test(stored);
  const [, salt, key] = valid ? stored.split(':') : ['', '0'.repeat(32), '0'.repeat(128)];
  const derived = await derive(password, Buffer.from(salt, 'hex'), 64, scryptOptions);
  return timingSafeEqual(derived, Buffer.from(key, 'hex')) && valid;
}

export function userDto(row) {
  return {
    id: String(row.id),
    name: row.display_name,
    email: row.email,
    role: row.role,
    status: row.status,
    blockReason: row.block_reason,
    createdAt: row.created_at,
    initials: row.display_name.trim().split(/\s+/).slice(0, 2).map((part) => [...part][0]).join('').toUpperCase(),
    avatarColor: '#fff0a3',
  };
}

// Одна копия сервера хранит короткоживущие идентификаторы сессий в памяти.
const sessions = new Map();
const sessionLifetime = 7 * 24 * 60 * 60 * 1000;
const cookieName = 'poputno_session';
export const sessionCookieOptions = { httpOnly: true, sameSite: 'lax', secure: process.env.SECURE_COOKIE === 'true', path: '/api' };

function sessionToken(req) {
  return req.headers.cookie?.match(/(?:^|;\s*)poputno_session=([\da-f]{64})(?:;|$)/)?.[1];
}

export function issueSession(res, user) {
  sessions.delete(sessionToken(res.req));
  const now = Date.now();
  for (const [token, session] of sessions) {
    if (session.expires <= now) sessions.delete(token);
  }
  if (sessions.size >= 10000) sessions.delete(sessions.keys().next().value);
  const token = randomBytes(32).toString('hex');
  sessions.set(token, { userId: String(user.id), passwordHash: user.password_hash, expires: now + sessionLifetime });
  res.cookie(cookieName, token, { ...sessionCookieOptions, maxAge: sessionLifetime });
}

export function clearSession(res) {
  sessions.delete(sessionToken(res.req));
  res.clearCookie(cookieName, sessionCookieOptions);
}

export function revokeSessions(userId) {
  for (const [token, session] of sessions) {
    if (session.userId === String(userId)) sessions.delete(token);
  }
}

export async function requireAuth(req, res, next) {
  const token = sessionToken(req);
  const session = sessions.get(token);
  if (!session || session.expires <= Date.now()) {
    if (token) clearSession(res);
    throw new HttpError(401, 'Войдите в аккаунт.');
  }
  const { rows: [user] } = await pool.query('SELECT * FROM users WHERE id = $1', [session.userId]);
  if (!user || user.status !== 'active' || user.password_hash !== session.passwordHash) {
    clearSession(res);
    throw new HttpError(401, 'Сессия завершена. Войдите снова.');
  }
  req.user = userDto(user);
  next();
}

export function requireAdmin(req, res, next) {
  if (req.user?.role !== 'admin') throw new HttpError(403, 'Доступно только администратору.');
  next();
}
