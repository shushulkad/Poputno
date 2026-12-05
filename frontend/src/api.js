export class ApiError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

export async function api(path, { method = 'GET', body, signal } = {}) {
  const multipart = body instanceof FormData;
  let response;
  try {
    response = await fetch(`/api${path}`, {
      method,
      signal,
      credentials: 'same-origin',
      headers: body !== undefined && !multipart ? { 'Content-Type': 'application/json' } : undefined,
      body: body === undefined || multipart ? body : JSON.stringify(body),
    });
  } catch (error) {
    if (error.name === 'AbortError') throw error;
    throw new ApiError(0, 'Сервер недоступен. Проверьте подключение и попробуйте ещё раз.');
  }
  if (response.status === 204) return null;
  const json = response.headers.get('content-type')?.includes('application/json');
  const data = json ? await response.json() : null;
  if (!response.ok || !json) {
    const fallback = response.status === 413 ? 'Файл слишком большой.' : 'Сервер недоступен или вернул ошибку.';
    throw new ApiError(response.status, data?.error || fallback);
  }
  return data;
}
