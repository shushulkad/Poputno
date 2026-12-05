import { useState } from 'react';
import { ArrowUpRight, Plus, RefreshCw } from 'lucide-react';
import { useApp } from '../../context/AppContext';
import { dateRange, POLL_CATEGORIES } from '../tripPresentation';
import { usePendingAction } from '../usePendingAction';

function PollOption({ option, selected, readOnly, pending, agreed, onSelect }) {
  const percent = Math.min(100, Math.max(0, Number(option.percent) || 0));
  const text = option.startDate ? dateRange(option.startDate, option.endDate) : option.text;
  const isWinner = Boolean(agreed || (readOnly && option.isWinner));
  const content = <>
    <span>
      <strong>{text}</strong>
      <span>
        {isWinner && <span className="trip-poll-winner-badge">{agreed ? 'Утверждено' : 'Победитель'}</span>}
        {option.votes ?? 0} ({percent}%)
      </span>
    </span>
    <span className="trip-poll-meter" aria-hidden="true"><i style={{ width: percent + '%' }} /></span>
  </>;

  return (
    <div className={'trip-poll-choice' + (isWinner ? ' is-winner' : '') + (selected ? ' is-selected' : '')}>
      {readOnly ? <div className="trip-poll-answer">{content}</div> :
        <button type="button" className="trip-poll-answer" aria-pressed={selected} disabled={pending} onClick={onSelect}>{content}</button>}
      {option.description && <p className="trip-place-description">{option.description}</p>}
      {option.price && <p className="trip-option-price">{option.price}</p>}
      {option.photoUrl && <img className="trip-attachment-photo" src={option.photoUrl} alt="" loading="lazy" />}
      {option.link && <a className="btn-link-action trip-attachment-link" href={option.link} target="_blank" rel="noreferrer">
        Открыть ссылку <ArrowUpRight size={15} />
      </a>}
      {option.voters?.length > 0 && <p className="trip-voter-names">{option.startDate ? 'Отметили' : 'Проголосовали'} · {option.voters.join(', ')}</p>}
    </div>
  );
}

function PollCard({ poll, agreedOptionId, canClose, castVote, closeVote, openDates }) {
  const action = usePendingAction();
  const isClosed = poll.status === 'closed';
  const isDates = poll.category === 'dates';
  const responses = isClosed ? poll.totalVoters : (poll.eligibleCount - poll.waitingFor.length) + ' из ' + poll.eligibleCount;
  const winner = isClosed ? (poll.options || []).find(option => option.isWinner || String(option.id) === String(agreedOptionId)) : null;
  const maxVotes = Math.max(0, ...(poll.options || []).map(option => option.votes ?? 0));
  const resultText = isClosed
    ? winner
      ? 'Итог: ' + (winner.startDate ? dateRange(winner.startDate, winner.endDate) : winner.text)
      : maxVotes > 0 ? 'Итог: ничья между лидерами' : 'Итог: голосов не было'
    : '';

  function close() {
    if (window.confirm('Завершить голосование «' + poll.title + '»?')) {
      action.run(() => closeVote(poll.id));
    }
  }

  return (
    <article className="trip-work-card">
      <header className="trip-poll-top">
        <span className="trip-hint">{POLL_CATEGORIES[poll.category]}</span>
        <span className="trip-hint">{isClosed ? 'Завершено' : 'Открыто'}</span>
      </header>
      <h3>{poll.title}</h3>
      {isClosed && <p className="trip-poll-result-banner">{resultText}</p>}
      <div className="trip-poll-options" aria-busy={action.pending}>
        {(poll.options || []).map(option => (
          <PollOption key={option.id} option={option}
            selected={String(poll.myVote) === String(option.id)} agreed={String(agreedOptionId) === String(option.id)}
            readOnly={isClosed || isDates} pending={action.pending}
            onSelect={() => action.run(() => castVote(poll.id, option.id))} />
        ))}
      </div>
      <p className="trip-hint trip-poll-footer">Ответили {responses}{poll.author ? ' · ' + poll.author : ''}</p>
      <div className="trip-inline-actions">
        {isDates && !isClosed && <button type="button" className="btn-action-light" onClick={openDates}>Отметить доступность</button>}
        {canClose && !isClosed && <button type="button" className="btn-action-light" disabled={action.pending} onClick={close}>Завершить голосование</button>}
      </div>
      {action.error && <p className="trip-form-error" role="alert">{action.error}</p>}
    </article>
  );
}

export function VotesTab() {
  const { activeTrip, currentUser, isOwner, castVote, closeVote, refreshTrip, setModalState, setActiveTab } = useApp();
  const [filter, setFilter] = useState('all');
  const action = usePendingAction();
  if (!activeTrip) return null;

  const polls = activeTrip.votes || [];
  const filtered = filter === 'all' ? polls : polls.filter(poll => poll.category === filter);

  return (
    <section className="trip-workspace">
      <header className="trip-section-header">
        <h2>Голосования</h2>
        <div className="trip-inline-actions">
          {polls.length > 0 && <button type="button" className="btn-action-light" disabled={action.pending}
            onClick={() => action.run(() => refreshTrip(activeTrip.id))}><RefreshCw size={15} /> Обновить</button>}
          <select aria-label="Тема голосования" className="trip-filter-select" value={filter} onChange={event => setFilter(event.target.value)}>
            <option value="all">Все темы</option>
            {Object.entries(POLL_CATEGORIES).map(([key, label]) => <option key={key} value={key}>{label}</option>)}
          </select>
          <button type="button" className="btn-action-dark"
            onClick={() => setModalState({ type: 'create_vote', isOpen: true, data: { category: filter } })}>
            <Plus size={17} /> Создать голосование
          </button>
        </div>
      </header>
      {filtered.length ? (
        <div className="trip-polls">
          {filtered.map(poll => (
            <PollCard key={poll.id} poll={poll} agreedOptionId={activeTrip.agreedOptionId}
              canClose={isOwner || String(poll.authorId) === String(currentUser.id)}
              castVote={castVote} closeVote={closeVote} openDates={() => setActiveTab('dates')} />
          ))}
        </div>
      ) : <p className="trip-hint">{filter === 'all' ? 'Голосований пока нет.' : 'По этой теме голосований пока нет.'}</p>}
      {action.error && <p className="trip-form-error" role="alert">{action.error}</p>}
    </section>
  );
}
