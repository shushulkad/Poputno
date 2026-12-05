import { readFile } from 'node:fs/promises';
import { pool } from './support.js';

try {
  const sql = await readFile(new URL('./data/destinations.sql', import.meta.url), 'utf8');
  const results = await pool.query(sql);
  const inserted = results.find(result => result.command === 'INSERT').rowCount;
  console.log(`Добавлено направлений: ${inserted}. Справочник GeoNames загружен.`);
} catch (error) {
  console.error('Не удалось загрузить справочник:', error.code || error.message);
  process.exitCode = 1;
} finally {
  await pool.end();
}
