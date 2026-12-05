import { useState } from 'react';

const calendarDate = new Intl.DateTimeFormat('sv-SE', { timeZone: 'Europe/Minsk', dateStyle: 'short' });

export function DateRangeFields({ startName = 'startDate', endName = 'endDate', minDate }) {
  const [start, setStart] = useState('');
  const [end, setEnd] = useState('');
  const today = calendarDate.format();
  const effectiveMin = minDate && minDate > today ? minDate : today;

  function changeStart(event) {
    const next = event.target.value;
    setStart(next);
    if (end && end < next) setEnd('');
  }

  return (
    <div className="trip-edit-two">
      <label className="trip-edit-field"><span>Начало</span>
        <input type="date" name={startName} required min={effectiveMin} value={start} onChange={changeStart} />
      </label>
      <label className="trip-edit-field"><span>Окончание</span>
        <input type="date" name={endName} required min={start || effectiveMin} disabled={!start} value={end}
          onChange={event => setEnd(event.target.value)} />
      </label>
    </div>
  );
}
