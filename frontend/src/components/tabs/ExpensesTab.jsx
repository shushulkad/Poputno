import { Pencil, Plus, ReceiptText, RefreshCw, Trash2 } from 'lucide-react';
import { useApp } from '../../context/AppContext';
import { displayDate, displayMoney, tripCurrencyBudgets } from '../tripPresentation';
import { usePendingAction } from '../usePendingAction';

function isPersonalExpense(expense) {
  return (
    expense.splitMode !== 'items'
    && expense.splitWithIds?.length === 1
    && String(expense.splitWithIds[0]) === String(expense.paidById)
  );
}

function personalTotalsByUser(expenses, currency) {
  const totals = new Map();
  for (const expense of expenses) {
    if (expense.currency !== currency || !isPersonalExpense(expense)) continue;
    const key = String(expense.paidById);
    totals.set(key, (totals.get(key) || 0) + (Number(expense.amount) || 0));
  }
  return totals;
}

function ReceiptItems({ expense, currentUser, selectItems }) {
  const action = usePendingAction();
  const { currency } = expense;
  const selected = expense.items.filter(item => item.claimants.some(person => person.id === currentUser.id)).map(item => item.id);
  const myShare = expense.shares.find(share => share.id === currentUser.id)?.amount || 0;

  function toggle(itemId, checked) {
    const itemIds = checked ? [...selected, itemId] : selected.filter(id => id !== itemId);
    action.run(() => selectItems(expense.id, itemIds));
  }

  return <div className="trip-expense-items">
    <fieldset className="trip-receipt-choices" disabled={action.pending} aria-busy={action.pending}>
      <legend>Отметьте, что вы брали</legend>
      {expense.items.map(item => <label className="trip-receipt-choice" key={item.id}>
        <input type="checkbox" checked={selected.includes(item.id)} onChange={event => toggle(item.id, event.target.checked)} />
        <span><strong>{item.title}</strong><small>{item.claimants.length ? 'Выбрали: ' + item.claimants.map(person => person.name).join(', ') : 'Пока никто не выбрал'}</small></span>
        <span>{displayMoney(item.amount, currency)}</span>
      </label>)}
    </fieldset>
    <div className="trip-receipt-summary">
      <p className="trip-receipt-my-share">Ваша сумма по чеку · <strong>{displayMoney(myShare, currency)}</strong>{action.pending && <span role="status"> · Сохраняем…</span>}</p>
      {expense.shares.some(share => share.amount > 0) && (
        <ul className="trip-receipt-shares-pills">
          {expense.shares.filter(share => share.amount > 0).map(share => (
            <li key={share.id}>{share.name}: <strong>{displayMoney(share.amount, currency)}</strong></li>
          ))}
        </ul>
      )}
    </div>
    {expense.unallocatedAmount > 0 && <p className="trip-hint">Ещё не выбраны позиции на {displayMoney(expense.unallocatedAmount, currency)}. Расчёт уточнится после выбора участников.</p>}
    {action.error && <p className="trip-form-error" role="alert">{action.error}</p>}
  </div>;
}

function CurrencyBudget({ budget, expenses, showCurrency }) {
  const { currency, balances, settlements, totalSpent, unallocatedTotal } = budget;
  const headingCurrency = showCurrency ? ' · ' + currency : '';
  const personalMap = personalTotalsByUser(expenses, currency);

  return <div className="trip-budget-section">
    <div className="trip-budget-metrics">
      <div className="trip-metric-card is-accent">
        <span className="trip-metric-label">Всего потратили{headingCurrency}</span>
        <strong className="trip-metric-value">{displayMoney(totalSpent, currency)}</strong>
      </div>
      {unallocatedTotal > 0 && (
        <div className="trip-metric-card is-warning">
          <span className="trip-metric-label">Не разобрано по чекам</span>
          <strong className="trip-metric-value">{displayMoney(unallocatedTotal, currency)}</strong>
        </div>
      )}
    </div>

    <div className="trip-budget-grid">
      <div className="trip-work-card">
        <h3>Кто кому переводит{headingCurrency}</h3>
        {settlements.length === 0 ? (
          <p className="trip-hint">Все участники в расчёте — переводы не требуются.</p>
        ) : (
          <ul className="trip-transfer-list">
            {settlements.map(transfer => (
              <li key={transfer.fromId + '-' + transfer.toId} className="trip-transfer-row">
                <span className="trip-transfer-names">
                  <strong>{transfer.from}</strong>
                  <span className="trip-transfer-arrow" aria-hidden="true">→</span>
                  <strong>{transfer.to}</strong>
                </span>
                <strong className="trip-transfer-amount">{displayMoney(transfer.amount, currency)}</strong>
              </li>
            ))}
          </ul>
        )}
      </div>

      {balances.length > 0 && (
        <div className="trip-work-card">
          <h3>Баланс и личные траты{headingCurrency}</h3>
          <ul className="trip-balance-list">
            {balances.map(person => {
              const personal = personalMap.get(String(person.id)) || 0;
              const statusClass = person.amount > 0 ? 'is-positive' : person.amount < 0 ? 'is-negative' : 'is-settled';
              const statusText = person.amount === 0
                ? 'В расчёте'
                : (person.amount > 0 ? '+' : '−') + displayMoney(Math.abs(person.amount), currency) + (person.amount > 0 ? ' · должны ему' : ' · должен он');
              return (
                <li key={person.id} className="trip-balance-row">
                  <div>
                    <strong>{person.name}</strong>
                    {personal > 0 && <small className="trip-balance-personal">Личные траты: {displayMoney(personal, currency)}</small>}
                  </div>
                  <span className={'trip-balance-pill ' + statusClass}>{statusText}</span>
                </li>
              );
            })}
          </ul>
        </div>
      )}
    </div>
  </div>;
}

export function ExpensesTab() {
  const { activeTrip, currentUser, isOwner, deleteExpense, setModalState, calculateBalances, selectExpenseItems, refreshTrip } = useApp();
  const action = usePendingAction();

  if (!activeTrip) return null;
  const currencyBudgets = tripCurrencyBudgets(calculateBalances());
  const expenses = activeTrip.expenses || [];

  function removeExpense(expense) {
    if (window.confirm('Удалить расход «' + expense.title + '»?')) {
      action.run(() => deleteExpense(expense.id));
    }
  }

  return (
    <section className="trip-workspace">
      <header className="trip-section-header">
        <h2>Общие расходы</h2>
        <div className="trip-inline-actions">
          <button type="button" className="btn-action-light" disabled={action.pending} onClick={() => action.run(() => refreshTrip(activeTrip.id))}><RefreshCw size={16} /> Обновить</button>
          <button type="button" className="btn-action-dark" onClick={() => setModalState({ type: 'add_expense', isOpen: true })}>
            <Plus size={17} /> Записать расход
          </button>
        </div>
      </header>

      <div className="trip-work-list">
        {currencyBudgets.map(budget => <CurrencyBudget key={budget.currency} budget={budget} expenses={expenses} showCurrency={currencyBudgets.length > 1} />)}

        <div className="trip-expenses-heading">
          <h3>Список расходов</h3>
          <span className="trip-hint">Всего записей: {expenses.length}</span>
        </div>

        {expenses.length === 0 && (
          <div className="trip-work-card">
            <p className="trip-hint">Расходов пока нет. Нажмите «Записать расход», чтобы добавить общую или личную трату.</p>
          </div>
        )}

        {expenses.map(expense => {
          const canEdit = isOwner || String(expense.createdById) === String(currentUser.id);
          const participants = (expense.splitWith || []).map(person => typeof person === 'string' ? person : person.name).filter(Boolean);
          const personal = isPersonalExpense(expense);
          const modeLabel = personal ? 'Личный расход' : expense.splitMode === 'items' ? 'По чеку' : 'Общий';

          return (
            <article className={'trip-work-card trip-expense-card' + (personal ? ' is-personal' : '')} key={expense.id}>
              <div className="trip-expense-header">
                <div className="trip-expense-info">
                  <div className="trip-expense-title-line">
                    <h4>{expense.title}</h4>
                    <span className={'trip-expense-badge' + (personal ? ' is-personal' : expense.splitMode === 'items' ? ' is-items' : '')}>
                      {modeLabel}
                    </span>
                  </div>
                  <p className="trip-hint">Оплатил(а): <strong>{expense.paidBy}</strong> · {displayDate(expense.date)}</p>
                  {!personal && expense.splitMode !== 'items' && participants.length > 0 && (
                    <p className="trip-hint">Делится на: {participants.join(', ')}</p>
                  )}
                </div>

                <div className="trip-expense-right">
                  <strong className="trip-expense-amount">{displayMoney(expense.amount, expense.currency)}</strong>
                  <div className="trip-inline-actions">
                    {expense.receiptUrl && (
                      <button type="button" className="trip-icon-button" title="Посмотреть чек" aria-label={'Посмотреть чек: ' + expense.title}
                        onClick={() => setModalState({ type: 'view_receipt', isOpen: true, data: expense })}>
                        <ReceiptText size={17} />
                      </button>
                    )}
                    {canEdit && (
                      <>
                        <button type="button" className="trip-icon-button" title="Редактировать расход" aria-label={'Редактировать расход: ' + expense.title}
                          onClick={() => setModalState({ type: 'edit_expense', isOpen: true, data: { expense } })}>
                          <Pencil size={16} />
                        </button>
                        <button type="button" className="trip-icon-button" title="Удалить расход" aria-label={'Удалить расход: ' + expense.title}
                          onClick={() => removeExpense(expense)} disabled={action.pending}>
                          <Trash2 size={16} />
                        </button>
                      </>
                    )}
                  </div>
                </div>
              </div>
              {expense.splitMode === 'items' && <ReceiptItems expense={expense} currentUser={currentUser} selectItems={selectExpenseItems} />}
            </article>
          );
        })}
        {action.error && <p className="trip-form-error" role="alert">{action.error}</p>}
      </div>
    </section>
  );
}
