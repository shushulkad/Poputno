import multer from 'multer';
import { HttpError, text } from './support.js';

const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 5 * 1024 * 1024, files: 12, fields: 1, fieldSize: 256000 },
});

export const singleTripPhoto = upload.single('photo');
export const pollPhotos = upload.array('photos', 12);
export const maxRoutePhotos = 8;
export const routePhotoUpload = upload.fields([{ name: 'photos', maxCount: maxRoutePhotos }, { name: 'photo', maxCount: 1 }]);

export function tripFormBody(req) {
  if (!req.is('multipart/form-data')) return req.body ?? {};
  let data;
  try { data = JSON.parse(req.body?.payload); } catch { throw new HttpError(400, 'Проверьте поля формы.'); }
  if (!data || typeof data !== 'object' || Array.isArray(data)) throw new HttpError(400, 'Проверьте поля формы.');
  return data;
}

export function publicLink(value, label = 'Ссылка') {
  const input = text(value, label, 2048, { optional: true });
  if (!input) return null;
  let url;
  try { url = new URL(input); } catch { throw new HttpError(400, 'Укажите полную ссылку.'); }
  if (!['http:', 'https:'].includes(url.protocol) || url.username || url.password || url.href.length > 2048) {
    throw new HttpError(400, 'Укажите ссылку с http или https.');
  }
  return url.href;
}

function photoType(bytes) {
  if (bytes.subarray(0, 8).toString('hex') === '89504e470d0a1a0a') return 'image/png';
  if (bytes.subarray(0, 3).toString('hex') === 'ffd8ff') return 'image/jpeg';
  if (bytes.subarray(0, 4).toString('ascii') === 'RIFF' && bytes.subarray(8, 12).toString('ascii') === 'WEBP') return 'image/webp';
  if (['GIF87a', 'GIF89a'].includes(bytes.subarray(0, 6).toString('ascii'))) return 'image/gif';
  throw new HttpError(400, 'Выберите фотографию JPEG, PNG, WebP или GIF.');
}

export async function saveTripPhoto(db, tripId, file) {
  const { rows: [photo] } = await db.query(
    'INSERT INTO trip_photos (trip_id, mime_type, content) VALUES ($1,$2,$3) RETURNING id',
    [tripId, photoType(file.buffer), file.buffer],
  );
  return photo.id;
}

export async function removeTripPhoto(db, tripId, photoId) {
  if (photoId) await removeTripPhotos(db, tripId, [photoId]);
}

export async function removeTripPhotos(db, tripId, photoIds) {
  if (photoIds.length) await db.query('DELETE FROM trip_photos WHERE trip_id = $1 AND id = ANY($2::bigint[])', [tripId, photoIds]);
}

export function tripPhotoUrl(tripId, photoId) {
  return photoId ? `/api/trips/${tripId}/photos/${photoId}` : null;
}
