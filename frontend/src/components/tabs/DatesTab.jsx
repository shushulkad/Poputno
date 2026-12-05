import { useState } from 'react';
import { Plus, RefreshCw } from 'lucide-react';
import { useApp } from '../../context/AppContext';
import { DateRangeFields } from '../DateRangeFields';
import { dateRange, localDate } from '../tripPresentation';
import { usePendingAction } from '../usePendingAction';

export function DatesTab() {
  const {
    activeTrip, currentUser, isOwner, setModalState,
    addDateOption, setVoteOptions, confirmTripDates, closeVote, refreshTrip,
  } = useApp();
  const action = usePendingAction();
  const [proposalForm, setProposalForm] = useState(0);
  if (!activeTrip) return null;

  const polls = (activeTrip.votes || []).filter(poll => poll.category === 'dates');
  const openPoll = polls.find(poll => poll.status !== 'closed');
  const poll = openPoll || polls[0];
  const selected = new Set((poll?.myOptionIds || []).map(String));
  const memberCount = poll?.eligibleCount ?? activeTrip.members.length;
  const currentStart = activeTrip.startDate?.slice(0, 10);
  const currentEnd = activeTrip.endDate?.slice(0, 10);
  const today = localDate();
  const canClose = Boolean(openPoll && (isOwner || String(openPoll.authorId) === String(currentUser.id)));

  function startPoll() {
    setModalState({ type: 'create_vote', isOpen: true, data: { category: 'dates' } });
  }

  function toggleOption(id) {
    const next = new Set(selected);
    if (next.has(String(id))) next.delete(String(id));
    else next.add(String(id));
    action.run(() => setVoteOptions(openPoll.id, [...next]));
  }

  async function addOption(event) {
    event.preventDefault();
    const form = event.currentTarget;
    const values = new FormData(form);
    const startDate = values.get('startDate');
    const endDate = values.get('endDate');
    const text = values.get('text').trim() || dateRange(startDate, endDate);

    if (await action.run(() => {
      if (startDate < today) throw new Error('Нельзя предложить уже прошедшую дату.');
      if (currentStart && startDate < currentStart) throw new Error('Дата начала не может быть раньше начала поездки.');
      if (endDate < startDate) throw new Error('Дата окончания должна быть позже даты начала или совпадать с ней.');
      return addDateOption(openPoll.id, { text, startDate, endDate });
    })) {
      form.reset();
      setProposalForm(version => version + 1);
    }
  }

  function finish() {
    if (window.confirm('Закрыть голосование по датам?')) {
      action.run(() => closeVote(openPoll.id));
    }
  }

  return (
    <section className="trip-workspace">
      <header className="trip-section-header">
        <div>
          <h2>Согласование дат</h2>
          {currentStart && currentEnd && <p className="trip-hint">Даты поездки — {dateRange(currentStart, currentEnd)}</p>}
        </div>
        <div className="trip-inline-actions">
          {poll && <button type="button" className="btn-action-light" disabled={action.pending} onClick={() => action.run(() => refreshTrip(activeTrip.id))}>
            <RefreshCw size={15} /> Обновить
          </button>}
          {!openPoll && isOwner && <button type="button" className="btn-action-dark" onClick={startPoll}><Plus size={17} /> Начать согласование</button>}
          {canClose && <button type="button" className="btn-action-light" onClick={finish} disabled={action.pending}>Закрыть опрос</button>}
        </div>
      </header>
      {!poll && <p className="trip-hint">{isOwner ? 'Добавьте варианты дат. Участники смогут отметить все подходящие периоды.' : 'Организатор ещё не запустил согласование дат.'}</p>}

      {poll && (
        <div className={openPoll ? 'trip-work-grid' : 'trip-work-list'}>
          <div className="trip-work-list">
            {currentStart && currentEnd && (
              <div className="trip-dates-result-banner">
                <strong>Итог: мы едем {dateRange(currentStart, currentEnd)}</strong>
              </div>
            )}
            {!openPoll && !(currentStart && currentEnd) && (
              <div className="trip-dates-result-banner is-tie">
                <strong>Голосование завершено · Единый победитель не определён</strong>
                <span>{isOwner ? 'Ничья или нет голосов — организатор может утвердить подходящий период ниже.' : 'Ожидаем, пока организатор утвердит итоговые даты.'}</span>
              </div>
            )}
            <p className="trip-hint">{poll.title} · {openPoll ? 'Можно выбрать несколько периодов' : 'Голосование завершено'}</p>
            {openPoll && <p className="trip-hint">При закрытии опроса автоматически победит вариант с наибольшим числом голосов, либо вы можете утвердить даты сразу.</p>}
            {openPoll && poll.waitingFor?.length > 0 && <p className="trip-hint">Ждём ответа · {poll.waitingFor.join(', ')}</p>}
            {(poll.options || []).map(option => {
              const id = String(option.id);
              const startDate = option.startDate?.slice(0, 10);
              const endDate = option.endDate?.slice(0, 10);
              const approved = String(activeTrip.agreedOptionId) === id;
              const isSelected = selected.has(id);
              const count = option.eligibleVotes ?? 0;
              const matchesEveryone = option.matchesEveryone;
              const isPast = Boolean(startDate && startDate < today);
              const period = dateRange(startDate, endDate);
              return (
                <article key={id} className={'trip-work-card trip-date-entry' + (approved ? ' trip-date-highlight' : '')}>
                  <div>
                    <div className="trip-inline-actions">
                      <h3>{period}</h3>
                      {approved && <span className="trip-poll-winner-badge">Мы едем в эти даты</span>}
                    </div>
                    {option.text && option.text !== period && <p>{option.text}</p>}
                    <p className="trip-hint">{count} из {memberCount} могут поехать{matchesEveryone ? ' · Подходит всем' : ''}{approved ? ' · Утверждено' : isPast ? ' · Дата уже прошла' : ''}</p>
                    {option.voters?.length > 0 && <p className="trip-voter-names">Отметили · {option.voters.join(', ')}</p>}
                  </div>
                  <div className="trip-inline-actions">
                    {openPoll && !isPast && (
                      <button type="button" className={isSelected ? 'btn-action-dark' : 'btn-action-light'} aria-pressed={isSelected}
                        disabled={action.pending} onClick={() => toggleOption(id)}>
                        {isSelected ? '✓ Я могу' : 'Могу поехать'}
                      </button>
                    )}
                    {isOwner && !approved && !isPast && (matchesEveryone || !openPoll || count > 0) && (
                      <button type="button" className="btn-action-light" disabled={action.pending}
                        onClick={() => action.run(() => confirmTripDates(poll.id, option.id))}>
                        Утвердить даты
                      </button>
                    )}
                  </div>
                </article>
              );
            })}
          </div>

          {openPoll && (
            <div className="trip-work-card">
              <h3>Предложить даты</h3>
              <form className="trip-edit-form" onSubmit={addOption} aria-busy={action.pending}>
                <fieldset disabled={action.pending}>
                  <DateRangeFields key={proposalForm} minDate={currentStart} />
                  <label className="trip-edit-field">Примечание<input name="text" maxLength={240} placeholder="Например, длинные выходные" /></label>
                </fieldset>
                <button type="submit" className="btn-action-dark" disabled={action.pending}><Plus size={17} /> Добавить период</button>
              </form>
            </div>
          )}
        </div>
      )}
      {action.error && <p className="trip-form-error" role="alert">{action.error}</p>}
    </section>
  );
}
