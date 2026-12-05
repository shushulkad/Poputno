import { useEffect, useRef, useState } from 'react';
import { Compass, MapPin, Pencil, Plus, Shield, Trash2, Users, X } from 'lucide-react';
import { useApp } from '../../context/AppContext';

function BlockUserDialog({ user, pending, onConfirm, onClose }) {
  const dialog = useRef(null);
  useEffect(() => {
    const node = dialog.current;
    node.showModal();
    return () => node.close();
  }, []);

  return (
    <dialog
      ref={dialog}
      className="modal-card trip-edit-dialog"
      aria-labelledby="block-user-dialog-title"
      onCancel={event => { event.preventDefault(); onClose(); }}
    >
      <h2 id="block-user-dialog-title">Заблокировать {user.name}</h2>
      <button className="modal-close" type="button" onClick={onClose} aria-label="Закрыть окно"><X size={20} /></button>
      <form className="trip-edit-form" onSubmit={(event) => {
        event.preventDefault();
        onConfirm(new FormData(event.currentTarget).get('reason'));
      }}>
        <label className="trip-edit-field">Причина блокировки
          <textarea className="form-control" name="reason" rows={3} maxLength={500} placeholder="Укажите причину блокировки (необязательно)" />
        </label>
        <div className="app-actions">
          <button type="submit" className="btn-action-dark app-danger" disabled={pending}>
            {pending ? 'Блокируем…' : 'Заблокировать'}
          </button>
          <button type="button" className="btn-action-light" disabled={pending} onClick={onClose}>Отмена</button>
        </div>
      </form>
    </dialog>
  );
}

function DestinationForm({ destination, countries, onSave, onCancel }) {
  const [pending, setPending] = useState(false);
  async function submit(event) {
    event.preventDefault();
    const data = Object.fromEntries(new FormData(event.currentTarget));
    setPending(true);
    try { await onSave(data); }
    catch { /* Ошибка показана общим уведомлением. */ }
    finally { setPending(false); }
  }

  return <form className="card app-form" onSubmit={submit}>
    <h2>{destination.id ? 'Редактировать направление' : 'Новое направление'}</h2>
    <label>Город или направление<input className="form-control" name="title" defaultValue={destination.title} required maxLength={160} /></label>
    <label>Страна или регион<input className="form-control" name="region" list="destination-countries" defaultValue={destination.region || ''} maxLength={160} /></label>
    <datalist id="destination-countries">{countries.map(country => <option value={country} key={country} />)}</datalist>
    <label>Описание<textarea className="form-control" name="description" defaultValue={destination.description || ''} rows={3} maxLength={3000} /></label>
    <label>Ссылка на изображение<input className="form-control" name="imageUrl" type="url" defaultValue={destination.imageUrl || ''} maxLength={2048} /></label>
    <div className="app-actions">
      <button type="submit" className="btn-action-dark" disabled={pending}>{pending ? 'Сохраняем…' : 'Сохранить'}</button>
      <button type="button" className="btn-action-light" disabled={pending} onClick={onCancel}>Отмена</button>
    </div>
  </form>;
}

export function AdminTab() {
  const { destinations, getAdminUsers, setUserStatus, addDestination, editDestination, deleteDestination, overview, refreshOverview } = useApp();
  const [section, setSection] = useState('users');
  const [query, setQuery] = useState('');
  const [users, setUsers] = useState(null);
  const [error, setError] = useState('');
  const [retry, setRetry] = useState(0);
  const [blockTarget, setBlockTarget] = useState(null);
  const [destination, setDestination] = useState(null);
  const [pending, setPending] = useState(false);
  const [destinationQuery, setDestinationQuery] = useState('');
  const [destinationLimit, setDestinationLimit] = useState(24);

  useEffect(() => {
    let active = true;
    getAdminUsers().then((data) => { if (active) { setUsers(data); setError(''); } })
      .catch((failure) => { if (active) setError(failure.message); });
    return () => { active = false; };
  }, [getAdminUsers, retry]);

  const search = query.trim().toLocaleLowerCase('ru');
  const filteredUsers = users?.filter((user) => `${user.name} ${user.email}`.toLocaleLowerCase('ru').includes(search)) || [];
  const destinationSearch = destinationQuery.trim().toLocaleLowerCase('ru');
  const filteredDestinations = destinations.filter(entry => `${entry.title} ${entry.region || ''}`.toLocaleLowerCase('ru').includes(destinationSearch));
  const countries = [...new Set(destinations.map(entry => entry.region).filter(Boolean))].sort((a, b) => a.localeCompare(b, 'ru'));

  async function changeStatus(user, status, reason) {
    setPending(true);
    try {
      const changed = await setUserStatus(user.id, status, reason);
      setUsers((list) => list.map((entry) => entry.id === user.id ? { ...entry, ...changed } : entry));
      setBlockTarget(null);
    } catch { /* Ошибка показана общим уведомлением. */ }
    finally { setPending(false); }
  }

  async function saveDestination(data) {
    if (destination.id) await editDestination(destination.id, data);
    else await addDestination(data);
    setDestination(null);
  }

  async function removeDestination(entry) {
    if (!window.confirm(`Удалить из справочника «${entry.title}»?`)) return;
    setPending(true);
    try { await deleteDestination(entry.id); }
    catch { /* Ошибка показана общим уведомлением. */ }
    finally { setPending(false); }
  }

  return <div className="app-admin">
    <header className="app-section-heading">
      <h1 className="trips-page-title">Администрирование</h1>
      {section === 'destinations' && <button className="btn-action-dark" onClick={() => setDestination({})}><Plus size={17} /> Добавить направление</button>}
    </header>
    <nav className="tabs-bar" aria-label="Разделы администрирования">
      <button className={`tab-link ${section === 'users' ? 'active' : ''}`} aria-pressed={section === 'users'} onClick={() => setSection('users')}><Users size={16} /> Пользователи</button>
      <button className={`tab-link ${section === 'destinations' ? 'active' : ''}`} aria-pressed={section === 'destinations'} onClick={() => setSection('destinations')}><Compass size={16} /> Направления</button>
    </nav>
    {section === 'users' ? <section>
      <label className="app-search">Поиск по имени или почте<input className="form-control" type="search" value={query} onChange={(event) => setQuery(event.target.value)} /></label>
      {error ? <div className="app-status-panel" role="alert"><p>{error}</p><button className="btn-action-light" onClick={() => setRetry((count) => count + 1)}>Повторить</button></div>
        : !users ? <p role="status">Загружаем пользователей…</p> : !filteredUsers.length && <p>Пользователи не найдены.</p>}
      <ul className="app-rows">
        {filteredUsers.map((user) => <li key={user.id} className="app-row">
          <span className="face-circle" style={{ background: user.avatarColor }}>{user.initials}</span>
          <div className="app-row-copy"><strong>{user.name}</strong><p>{user.email}</p>
            <p>{user.role === 'admin' && <><Shield size={14} /> Администратор · </>}{user.status === 'blocked' ? 'Заблокирован' : user.status === 'deleted' ? 'Удалён' : 'Активен'}</p>
            {user.blockReason && <p>{user.blockReason}</p>}</div>
          {user.role !== 'admin' && user.status !== 'deleted' && (user.status === 'blocked'
            ? <button className="btn-action-light" disabled={pending} onClick={() => changeStatus(user, 'active')}>Разблокировать</button>
            : <button className="btn-action-light app-danger" disabled={pending} onClick={() => setBlockTarget(user)}>Заблокировать</button>)}
        </li>)}
      </ul>
      {blockTarget && <BlockUserDialog key={blockTarget.id} user={blockTarget} pending={pending}
        onConfirm={(reason) => changeStatus(blockTarget, 'blocked', reason)}
        onClose={() => setBlockTarget(null)} />}
    </section> : <section>
      {destination && <DestinationForm key={destination.id || 'new'} destination={destination} countries={countries} onSave={saveDestination} onCancel={() => setDestination(null)} />}
      <label className="app-search">Поиск по городу или стране<input className="form-control" type="search" value={destinationQuery} onChange={event => {
        setDestinationQuery(event.target.value);
        setDestinationLimit(24);
      }} /></label>
      {overview.error ? <div className="app-status-panel" role="alert"><p>{overview.error}</p><button className="btn-action-light" onClick={refreshOverview}>Повторить</button></div>
        : overview.loading ? <p role="status">Загружаем направления…</p> : !destinations.length && <p>Справочник пока пуст.</p>}
      {!overview.loading && !overview.error && <p role="status">Найдено направлений · {filteredDestinations.length}</p>}
      <div className="admin-destinations">
        {filteredDestinations.slice(0, destinationLimit).map((entry) => <article className="card admin-destination" key={entry.id}>
          {entry.imageUrl ? <img src={entry.imageUrl} alt="" loading="lazy" /> : <div className="admin-destination-placeholder"><MapPin size={30} /></div>}
          <div className="admin-destination-body"><h2>{entry.title}</h2>{entry.region && <p>{entry.region}</p>}{entry.description && <p>{entry.description}</p>}
            <p>Активных поездок · {entry.activeTrips}</p>
            <div className="app-actions"><button className="btn-action-light" onClick={() => setDestination(entry)}><Pencil size={15} /> Изменить</button>
              <button className="btn-action-light app-danger" disabled={pending} onClick={() => removeDestination(entry)}><Trash2 size={15} /> Удалить</button></div>
          </div>
        </article>)}
      </div>
      {filteredDestinations.length > destinationLimit && <button className="btn-action-light" onClick={() => setDestinationLimit(limit => limit + 24)}>Показать ещё</button>}
    </section>}
  </div>;
}
