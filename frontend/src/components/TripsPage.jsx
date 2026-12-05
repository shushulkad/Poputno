import { useState } from 'react';
import { useApp } from '../context/AppContext';
import { MapPin, Calendar, ArrowUpRight, Plus, Search, ArrowRight } from 'lucide-react';

const memberLabel = count => `${count} ${count % 10 === 1 && count % 100 !== 11 ? 'участник' : [2, 3, 4].includes(count % 10) && ![12, 13, 14].includes(count % 100) ? 'участника' : 'участников'}`;

export const TripsPage = () => {
  const { trips, openTrip, setModalState, overview, refreshOverview, canCreateTrip } = useApp();
  const [filter, setFilter] = useState('all');
  const [query, setQuery] = useState('');
  const search = query.trim().toLocaleLowerCase('ru');
  const activeCount = trips.filter(trip => trip.status !== 'completed').length;
  const completedCount = trips.length - activeCount;
  const filteredTrips = trips.filter(trip => {
    const matchesStatus = filter === 'all' || (filter === 'completed' ? trip.status === 'completed' : trip.status !== 'completed');
    return matchesStatus && `${trip.title} ${trip.destination || ''}`.toLocaleLowerCase('ru').includes(search);
  });
  const createTrip = () => setModalState({ type: 'create_trip', isOpen: true });

  return (
    <div className="trips-page-container">
      <header className="trips-page-header">
        <div>
          <h1 className="trips-page-title">Мои поездки<span className="title-period">.</span></h1>
        </div>
        {canCreateTrip && <button className="btn-action-dark" onClick={createTrip}><Plus size={17} />Новая поездка</button>}
      </header>

      <div className="trips-tools">
        <div className="trips-filter-bar" aria-label="Фильтр поездок">
          {[['all', 'Все поездки', trips.length], ['active', 'В планах', activeCount], ['completed', 'Архив', completedCount]].map(([key, label, count]) => (
            <button key={key} className={`filter-tab-pill ${filter === key ? 'active' : ''}`} aria-pressed={filter === key} onClick={() => setFilter(key)}>{label}<span>{count}</span></button>
          ))}
        </div>
        <label className="trip-search"><Search size={16} /><input type="search" placeholder="Найти поездку" aria-label="Поиск по названию или направлению" value={query} onChange={event => setQuery(event.target.value)} /></label>
      </div>

      {overview.loading ? <p className="app-status-panel" role="status">Загружаем поездки…</p> : overview.error ? (
        <div className="app-status-panel" role="alert"><p>{overview.error}</p><button className="btn-action-light" onClick={refreshOverview}>Повторить</button></div>
      ) : filteredTrips.length === 0 ? (
        <div className="trips-empty-state">
          <MapPin size={28} />
          {search ? <>
            <h2>Ничего не нашлось</h2>
            <p>Попробуйте другое название или направление.</p>
            <button className="btn-action-light" onClick={() => setQuery('')}>Сбросить поиск<ArrowRight size={16} /></button>
          </> : canCreateTrip ? <>
            <h2>Здесь начинается поездка</h2>
            <p>Создайте поездку и пригласите свою компанию.</p>
            <button className="btn-action-light" onClick={createTrip}>Создать поездку<ArrowRight size={16} /></button>
          </> : <h2>Нет поездок</h2>}
        </div>
      ) : (
        <div className="trips-cards-grid">
          {filteredTrips.map((trip, index) => {
            const isCompleted = trip.status === 'completed';
            const members = trip.members || [];
            const stops = trip.routeCount || 0;
            return (
              <button type="button" key={trip.id} className={`trip-card-item ${isCompleted ? 'is-completed' : ''}`} onClick={() => openTrip(trip.id)} aria-label={`Открыть поездку «${trip.title}»`}>
                <div className={`trip-card-cover ${!trip.coverImage ? 'without-photo' : ''}`}>
                  {trip.coverImage ? <img src={trip.coverImage} alt="" loading={index === 0 ? 'eager' : 'lazy'} onError={event => { event.currentTarget.style.display = 'none'; }} /> : <MapPin size={40} strokeWidth={1} />}
                </div>
                <div className="trip-card-content">
                  <div className="trip-card-kicker"><span className={isCompleted ? 'badge-completed' : 'badge-in-progress'}><span className="trip-status-dot" />{isCompleted ? 'Завершена' : trip.statusLabel || 'В подготовке'}</span><ArrowUpRight size={21} strokeWidth={1.5} /></div>
                  <h2 className="trip-card-title">{trip.title}</h2>
                  <div className="trip-card-destination"><MapPin size={14} /><span>{trip.destination || 'Направление пока не выбрано'}</span></div>
                  <div className="trip-card-meta-row"><Calendar size={14} /><span>{trip.dates || 'Даты пока не выбраны'}</span></div>
                  {trip.note && <p className="trip-card-note">{trip.note}</p>}
                  <div className="trip-card-footer"><div className="trip-company"><div className="faces-group">{members.slice(0, 3).map((member, i) => <span key={member.id || i} className="face-circle" style={{ background: member.color || '#E3E7DB' }} title={member.name}>{member.initials}</span>)}</div><span>{memberLabel(members.length)}</span></div><span className="trip-open-link">{stops > 0 ? `${stops} мест в маршруте` : 'Собрать маршрут'}<ArrowRight size={15} /></span></div>
                </div>
              </button>
            );
          })}
        </div>
      )}
    </div>
  );
};
