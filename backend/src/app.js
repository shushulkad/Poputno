import express from 'express';
import core from './core.js';
import planning from './planning.js';
import { HttpError, pool } from './support.js';

export function createApp() {
  const app = express();
  app.disable('x-powered-by');
  if (process.env.TRUST_PROXY === '1') app.set('trust proxy', 1);

  app.use('/api', (req, res, next) => {
    res.set('Cache-Control', 'no-store');
    res.set('X-Content-Type-Options', 'nosniff');
    const origin = req.get('Origin');
    if (origin && !['GET', 'HEAD', 'OPTIONS'].includes(req.method)) {
      const allowed = `${req.protocol}://${req.get('Host')}`;
      if (origin !== allowed) throw new HttpError(403, 'Недопустимый источник запроса.');
    }
    next();
  });
  app.use(express.json({ limit: '256kb' }));

  // Ограничиваем частоту дорогих операций проверки и создания пароля.
  const authAttempts = new Map();
  app.post(['/api/auth/login', '/api/auth/register'], (req, res, next) => {
    const now = Date.now();
    for (const [key, value] of authAttempts) {
      if (value.resetAt <= now) authAttempts.delete(key);
    }
    const key = `${req.ip}:${req.path}`;
    if (!authAttempts.has(key)) {
      if (authAttempts.size >= 10000) throw new HttpError(429, 'Слишком много запросов. Попробуйте позже.');
      authAttempts.set(key, { count: 0, resetAt: now + 5 * 60 * 1000 });
    }
    const attempt = authAttempts.get(key);
    if (++attempt.count > 30) throw new HttpError(429, 'Слишком много попыток. Попробуйте через несколько минут.');
    next();
  });

  app.get('/api/health', async (req, res) => {
    try {
      await pool.query('SELECT 1 FROM public.users LIMIT 0');
      res.json({ status: 'ok' });
    } catch {
      res.status(503).json({ error: 'База данных недоступна или схема не загружена.' });
    }
  });
  app.use('/api', core, planning);
  app.use((req, res) => res.status(404).json({ error: 'Адрес не найден.' }));

  app.use((error, req, res, next) => {
    if (res.headersSent) return next(error);
    if (error instanceof HttpError) return res.status(error.status).json({ error: error.message });
    if (error.type === 'entity.parse.failed') return res.status(400).json({ error: 'Некорректный JSON.' });
    if (error.type === 'entity.too.large' || error.code === 'LIMIT_FILE_SIZE') return res.status(413).json({ error: 'Размер данных превышает допустимый.' });
    if (error.name === 'MulterError') return res.status(400).json({ error: 'Проверьте поля и вложение.' });
    if (error.code === '23505') return res.status(409).json({ error: 'Такая запись уже существует.' });
    if (['23001', '23503', '23514'].includes(error.code)) return res.status(409).json({ error: 'Изменение противоречит связям или ограничениям базы.' });
    if (error.code === '40001' || error.code === '40P01') return res.status(409).json({ error: 'Данные изменились одновременно. Попробуйте ещё раз.' });
    if (error.code === 'P0001') return res.status(409).json({ error: 'Данные изменились. Обновите страницу и повторите действие.' });
    console.error('Ошибка API:', error.code || error.name);
    res.status(500).json({ error: 'Сервер не смог выполнить запрос.' });
  });
  return app;
}
