import { unlink } from 'node:fs/promises';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

export function receiptFile(key) {
  if (typeof key !== 'string' || !/^[\da-f-]{36}\.(pdf|jpg|png)$/.test(key)) return null;
  return resolve(process.env.UPLOAD_DIR || fileURLToPath(new URL('../var/receipts/', import.meta.url)), key);
}

export async function removeReceipts(keys) {
  for (const key of keys) {
    const path = receiptFile(key);
    if (!path) continue;
    try { await unlink(path); }
    catch (error) { if (error.code !== 'ENOENT') console.error('Не удалось удалить чек:', error.code); }
  }
}
