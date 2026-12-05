import { createApp } from './app.js';
import { pool } from './support.js';
import { migrate } from './migrate.js';

const host = process.env.HOST || '127.0.0.1';
const port = Number(process.env.PORT || 3001);

try {
  await pool.query('SELECT 1 FROM public.users LIMIT 0');
  await migrate();
  const server = createApp().listen(port, host, () => console.log(`API запущен на http://${host}:${port}`));
  server.on('error', async (error) => {
    console.error('Не удалось запустить API:', error.code);
    await pool.end();
    process.exitCode = 1;
  });
  function shutdown() {
    server.close(async () => { await pool.end(); });
  }
  process.once('SIGTERM', shutdown);
  process.once('SIGINT', shutdown);
} catch (error) {
  console.error('Проверьте настройки PostgreSQL в backend/.env и выполните 001_schema.sql в выбранной базе.', error.code || error.message);
  await pool.end();
  process.exitCode = 1;
}
