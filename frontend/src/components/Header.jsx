import { useState } from 'react';
import { Calendar, MapPin, Pencil, Plus, Trash2, Users } from 'lucide-react';
import { useApp } from '../context/AppContext';

export function Header() {
  const { activeTrip, isOwner, setModalState, goToTripsList, deleteTrip } = useApp();
  const [deleting, setDeleting] = useState(false);
  const hasCover = Boolean(activeTrip.coverImage);

  async function remove() {
    if (!window.confirm(`Удалить поездку «${activeTrip.title}» вместе с маршрутом, голосованиями и расходами?`)) return;
    setDeleting(true);
    try { await deleteTrip(activeTrip.id); }
    catch { /* Ошибка показана общим уведомлением. */ }
    finally { setDeleting(false); }
  }

  return <header className={'trip-hero-section' + (hasCover ? ' has-cover' : '')}>
    {hasCover && (
      <div className="trip-hero-cover" aria-hidden="true">
        <img src={activeTrip.coverImage} alt="" />
        <div className="trip-hero-cover-fade" />
      </div>
    )}
    <div className="trip-hero-foreground">
      <div className="header-top">
        <div className="breadcrumbs">
          <button className="btn-link-action" onClick={goToTripsList}>Мои поездки</button>
          <span aria-hidden="true">/</span> <strong>{activeTrip.title}</strong>
        </div>
      </div>
      <div className="hero-title-row">
        <h1 className="hero-main-title">{activeTrip.title}</h1>
        {isOwner && <div className="trip-hero-actions">
          <button className="cover-btn-box" onClick={() => setModalState({ type: 'edit_trip', isOpen: true })}>
            <Pencil size={17} /> Редактировать поездку
          </button>
          <button className="cover-btn-box app-danger" onClick={remove} disabled={deleting}>
            <Trash2 size={16} /> Удалить поездку
          </button>
        </div>}
      </div>
      <div className="trip-meta-bar">
        <span className="status-pill"><span className="status-pill-dot" />{activeTrip.statusLabel}</span>
        <span className="meta-item"><MapPin size={16} />{activeTrip.destination || 'Направление не выбрано'}</span>
        <span className="meta-item"><Calendar size={16} />{activeTrip.dates || 'Даты не утверждены'}</span>
        <span className="meta-item"><Users size={16} />Участники · {activeTrip.members.length}</span>
        {isOwner && <button className="btn-invite-pill" onClick={() => setModalState({ type: 'invite', isOpen: true })}>
          <Plus size={15} /> Пригласить
        </button>}
      </div>
    </div>
  </header>;
}
