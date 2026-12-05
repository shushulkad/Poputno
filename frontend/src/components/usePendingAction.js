import { useRef, useState } from 'react';

export function usePendingAction() {
  const running = useRef(false);
  const [pending, setPending] = useState(false);
  const [error, setError] = useState('');

  async function run(action) {
    if (running.current) return false;
    running.current = true;
    setPending(true);
    setError('');
    try {
      await action();
      return true;
    } catch (error) {
      setError(error instanceof Error ? error.message : 'Не удалось выполнить действие. Попробуйте ещё раз.');
      return false;
    } finally {
      running.current = false;
      setPending(false);
    }
  }

  return { pending, error, run };
}
