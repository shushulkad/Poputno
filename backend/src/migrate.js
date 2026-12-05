import { readFile } from 'node:fs/promises';
import { pool } from './support.js';
import { restoreLegacySavedLogins } from './saved-logins.js';

export async function migrate() {
  for (const name of ['003_receipt_items.sql', '004_expense_currencies.sql', '006_trip_planning.sql', '007_route_photos.sql']) {
    await pool.query(await readFile(new URL('./data/' + name, import.meta.url), 'utf8'));
  }
  await restoreLegacySavedLogins();
}
