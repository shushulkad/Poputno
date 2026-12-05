import { Luggage, Plus, Settings, Shield } from 'lucide-react';
import { useApp } from '../context/AppContext';

export function Sidebar() {
  const { screen, goToTripsList, openTrip, activeTripId, currentUser, canCreateTrip, setModalState, trips } = useApp();
  return <aside className="sidebar">
    <div className="brand-section">
      <button className="brand-title" onClick={goToTripsList} title="Мои поездки">Попутно</button>
      <div className="brand-subtitle">Путешествия в своей компании</div>
    </div>
    <nav className="sidebar-menu" aria-label="Навигация">
      <button className={`menu-link ${!activeTripId && screen !== '#/admin' ? 'active' : ''}`} onClick={goToTripsList}>
        <span className="menu-link-left"><Luggage size={18} />Мои поездки</span>
        <span className="badge-count">{trips.length}</span>
      </button>
      {currentUser.role === 'admin' && <a href="#/admin" className={`menu-link ${screen === '#/admin' ? 'active' : ''}`}>
        <span className="menu-link-left"><Shield size={18} />Администрирование</span>
      </a>}
      {(canCreateTrip || trips.length > 0) && <div className="side-trip-list">
        <div className="side-trip-heading">
          <span>Поездки</span>
          {canCreateTrip && <button type="button" className="app-icon-button"
            onClick={() => setModalState({ type: 'create_trip', isOpen: true })} aria-label="Создать поездку"><Plus size={16} /></button>}
        </div>
        {trips.map((trip) => <button className={`side-trip-link ${trip.id === activeTripId ? 'selected' : ''}`}
          key={trip.id} onClick={() => openTrip(trip.id)} aria-current={trip.id === activeTripId ? 'page' : undefined}
          title={trip.title}>{trip.title}</button>)}
      </div>}
    </nav>
    <button className="user-profile-widget" onClick={() => setModalState({ type: 'profile', isOpen: true })}>
      <span className="user-avatar-circle">{currentUser.initials}</span>
      <span className="user-profile-info">
        <span className="user-profile-name">{currentUser.name}</span>
        <span className="user-profile-desc">Мой профиль</span>
      </span>
      <Settings size={15} />
    </button>
  </aside>;
}
