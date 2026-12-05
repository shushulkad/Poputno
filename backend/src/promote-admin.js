import { pool } from './support.js';

const email = process.argv[2]?.trim();
try {
  if (!email) throw new Error('Укажите почту зарегистрированного аккаунта: npm run admin -- email@example.com');
  const { rowCount } = await pool.query(
    "UPDATE users SET role = 'admin' WHERE lower(email) = lower($1) AND status = 'active'",
    [email],
  );
  if (!rowCount) throw new Error('Активный аккаунт с такой почтой не найден. Сначала зарегистрируйтесь в приложении.');
  console.log('Роль администратора назначена. Обновите страницу приложения.');
} catch (error) {
  console.error(error.code ? `Ошибка PostgreSQL: ${error.code}` : error.message);
  process.exitCode = 1;
} finally {
  await pool.end();
}
