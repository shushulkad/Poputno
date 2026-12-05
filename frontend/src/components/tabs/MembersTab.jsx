import { useState } from 'react';
import { LogOut, Trash2, UserPlus } from 'lucide-react';
import { useApp } from '../../context/AppContext';

export function MembersTab() {
  const { activeTrip, currentUser, isOwner, removeMember, setModalState } = useApp();
  const [pending, setPending] = useState(false);

  async function remove(member) {
    const leaving = member.id === currentUser.id;
    if (!window.confirm(leaving ? 'Выйти из этой поездки?' : `Удалить участника «${member.name}» из поездки?`)) return;
    setPending(true);
    try { await removeMember(member.id); }
    catch { /* Ошибка показана общим уведомлением. */ }
    finally { setPending(false); }
  }

  return <section className="plain-section">
    <div className="app-section-heading">
      <h2 className="plain-title">Участники</h2>
      {isOwner && <button className="btn-action-dark" onClick={() => setModalState({ type: 'invite', isOpen: true })}>
        <UserPlus size={17} /> Пригласить или добавить
      </button>}
    </div>
    <ul className="app-rows">
      {activeTrip.members.map((member) => <li key={member.id} className="app-row">
        <span className="face-circle" style={{ background: member.color }}>{member.initials}</span>
        <div className="app-row-copy"><strong>{member.name}</strong><p>{member.role}{member.id === currentUser.id ? ' · Вы' : ''}</p></div>
        {member.role !== 'Организатор' && (isOwner || member.id === currentUser.id) && <button
          className="btn-action-light app-danger" disabled={pending} onClick={() => remove(member)}>
          {member.id === currentUser.id ? <><LogOut size={16} /> Выйти</> : <><Trash2 size={16} /> Удалить</>}
        </button>}
      </li>)}
    </ul>
  </section>;
}
