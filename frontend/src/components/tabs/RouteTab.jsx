import { ArrowUpRight, Check, MapPin, Pencil, Plus, Trash2 } from 'lucide-react';
import { useApp } from '../../context/AppContext';
import { usePendingAction } from '../usePendingAction';

const routeDate = new Intl.DateTimeFormat('ru-RU', { day: 'numeric', month: 'long' });

function dayLabel(day, startDate) {
  if (!startDate) return 'День ' + day;
  const date = new Date(startDate + 'T12:00:00');
  date.setDate(date.getDate() + day - 1);
  return 'День ' + day + ' · ' + routeDate.format(date);
}

function RoutePlace({ item, pending, edit, remove, toggle }) {
  return (
    <article className={'trip-route-place' + (item.completed ? ' is-completed' : '')}>
      <header className="trip-route-row">
        <div>
          {item.time && <p className="trip-hint">{item.time}{item.endTime && ' — ' + item.endTime}</p>}
          <h4>{item.title}</h4>
        </div>
        <div className="trip-inline-actions">
          <button type="button" className="trip-icon-button" disabled={pending} onClick={() => toggle(item)}
            aria-label={(item.completed ? 'Отменить отметку' : 'Отметить посещение') + ': ' + item.title} aria-pressed={item.completed}>
            <Check size={17} />
          </button>
          <button type="button" className="trip-icon-button" aria-label={'Редактировать ' + item.title} onClick={() => edit(item)}>
            <Pencil size={15} />
          </button>
          <button type="button" className="trip-icon-button" aria-label={'Удалить ' + item.title} disabled={pending} onClick={() => remove(item)}>
            <Trash2 size={16} />
          </button>
        </div>
      </header>
      {item.description && <p className="trip-place-description">{item.description}</p>}
      {item.photos.length > 0 && <div className="trip-route-photo-grid">
        {item.photos.map(photo => <img className="trip-attachment-photo" key={photo.id} src={photo.url} alt="" loading="lazy" />)}
      </div>}
      {item.link && <a className="btn-link-action trip-attachment-link" href={item.link} target="_blank" rel="noreferrer">
        Видео или статья <ArrowUpRight size={15} />
      </a>}
    </article>
  );
}

function CitySchedule({ city, places, defaultDay, startDate, pending, openCity, removeCity, openPlace, removePlace, togglePlace }) {
  const days = new Map();
  for (const place of places) {
    if (!days.has(place.dayNumber)) days.set(place.dayNumber, []);
    days.get(place.dayNumber).push(place);
  }
  const day = places.at(-1)?.dayNumber ?? defaultDay ?? 1;
  return (
    <section className="trip-work-card trip-route-city">
      <header className="trip-route-row">
        <div className="trip-route-city-name">
          <MapPin size={21} aria-hidden="true" />
          <div>
            <h3>{city?.city || 'Места без города'}</h3>
            {city?.country && <p className="trip-hint">{city.country}</p>}
          </div>
        </div>
        {city && <div className="trip-inline-actions">
          <button type="button" className="trip-icon-button" aria-label={'Редактировать город ' + city.city} onClick={() => openCity(city)}>
            <Pencil size={15} />
          </button>
          <button type="button" className="trip-icon-button" aria-label={'Убрать город ' + city.city} disabled={pending} onClick={() => removeCity(city)}>
            <Trash2 size={16} />
          </button>
        </div>}
      </header>
      {[...days].map(([number, items]) => (
        <section className="trip-route-day" key={number}>
          <h4>{dayLabel(number, startDate)}</h4>
          {items.map(item => <RoutePlace key={item.id} item={item} pending={pending}
            edit={entry => openPlace(city?.id, entry.dayNumber, entry)} remove={removePlace} toggle={togglePlace} />)}
        </section>
      ))}
      {city && <button type="button" className="btn-action-light" onClick={() => openPlace(city.id, day)}>
        <Plus size={16} /> Добавить место
      </button>}
    </section>
  );
}

export function RouteTab() {
  const {
    activeTrip, isOwner, setModalState, updateActiveTrip,
    removeRouteCity, removeRouteItem, toggleRouteItemStatus,
  } = useApp();
  const action = usePendingAction();
  if (!activeTrip) return null;

  const placesByCity = new Map(activeTrip.routeCities.map(city => [city.id, []]));
  const unassigned = [];
  for (const item of activeTrip.routeItems) {
    (placesByCity.get(item.cityId) ?? unassigned).push(item);
  }
  const groups = activeTrip.routeCities.map(city => ({ city, places: placesByCity.get(city.id) }));
  if (unassigned.length) groups.push({ city: null, places: unassigned });
  const latestDay = Math.max(1, ...activeTrip.routeItems.map(item => Number(item.dayNumber) || 1));

  function openCity(city) {
    setModalState({ type: city ? 'edit_route_city' : 'add_route_city', isOpen: true, data: { city } });
  }
  function openPlace(cityId, dayNumber, item) {
    setModalState({ type: item ? 'edit_route_item' : 'add_route_item', isOpen: true, data: { cityId, dayNumber, item } });
  }
  function removeCity(city) {
    const message = 'Убрать город «' + city.city + '» из маршрута?';
    const hasPlaces = placesByCity.get(city.id).length > 0;
    if (window.confirm(hasPlaces ? message + ' Его места переместятся в раздел «Места без города».' : message)) {
      action.run(() => removeRouteCity(city.id));
    }
  }
  function removePlace(item) {
    if (window.confirm('Удалить место «' + item.title + '»?')) action.run(() => removeRouteItem(item.id));
  }
  function saveNote(event) {
    event.preventDefault();
    const note = new FormData(event.currentTarget).get('note').trim();
    action.run(() => updateActiveTrip({ note }));
  }

  return (
    <section className="trip-workspace">
      <header className="trip-section-header">
        <h2>Маршрут поездки</h2>
        <button type="button" className="btn-action-dark" onClick={() => openCity()}><Plus size={17} /> Добавить город</button>
      </header>
      <div className="trip-work-grid">
        <div className="trip-work-list">
          {groups.map(({ city, places }) => <CitySchedule key={city?.id ?? 'unassigned'} city={city} places={places} defaultDay={latestDay}
            startDate={activeTrip.startDate} pending={action.pending} openCity={openCity} removeCity={removeCity}
            openPlace={openPlace} removePlace={removePlace} togglePlace={item => action.run(() => toggleRouteItemStatus(item))} />)}
          {!groups.length && <p className="trip-hint">Добавьте город, чтобы запланировать места и занятия.</p>}
        </div>
        <aside className="postit-note trip-route-note">
          <small>ЗАМЕТКА К ПОЕЗДКЕ</small>
          {isOwner ? (
            <form onSubmit={saveNote} aria-busy={action.pending}>
              <textarea key={activeTrip.note || ''} name="note" className="postit-textarea" rows={5}
                aria-label="Общая заметка к поездке" defaultValue={activeTrip.note || ''} placeholder="Что важно запомнить?" />
              <button type="submit" className="btn-action-light" disabled={action.pending}>Сохранить заметку</button>
            </form>
          ) : <p>{activeTrip.note || 'Общей заметки пока нет.'}</p>}
        </aside>
      </div>
      {action.error && <p className="trip-form-error" role="alert">{action.error}</p>}
    </section>
  );
}
