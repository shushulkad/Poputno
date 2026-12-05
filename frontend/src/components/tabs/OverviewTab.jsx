import { ArrowRight } from 'lucide-react';
import { useApp } from '../../context/AppContext';
import { displayMoney, tripCurrencyBudgets } from '../tripPresentation';

export function OverviewTab() {
  const { activeTrip, setActiveTab, setModalState, calculateBalances } = useApp();
  const currencyBudgets = tripCurrencyBudgets(calculateBalances());
  const openPoll = activeTrip.votes.find((poll) => poll.status === 'active');
  const stopCount = activeTrip.routeItems.length;
  const cityCount = activeTrip.routeCities.length;

  return <div className="flow-sections-container">
    {activeTrip.note && <section className="plain-section">
      <h2 className="plain-title">О поездке</h2>
      <p className="app-trip-note">{activeTrip.note}</p>
    </section>}
    <section className="plain-section">
      <h2 className="plain-title">План поездки</h2>
      <ul className="app-rows">
        <li className="app-row"><div className="app-row-copy"><strong>Даты</strong><p>{activeTrip.dates || 'Окончательные даты ещё не выбраны'}</p></div>
          <button className="btn-action-light overview-nav-btn" onClick={() => setActiveTab('dates')}>Доступность <ArrowRight size={16} /></button></li>
        <li className="app-row"><div className="app-row-copy"><strong>Маршрут</strong><p>{cityCount || stopCount ? `Городов · ${cityCount}, мест · ${stopCount}` : 'Места ещё не добавлены'}</p></div>
          <button className="btn-action-light overview-nav-btn" onClick={() => setActiveTab('route')}>Маршрут <ArrowRight size={16} /></button></li>
        <li className="app-row"><div className="app-row-copy"><strong>Голосования</strong><p>{openPoll?.title || 'Открытых голосований пока нет'}</p></div>
          <button className="btn-action-light overview-nav-btn" onClick={() => setActiveTab(openPoll?.category === 'dates' ? 'dates' : 'votes')}>Голосования <ArrowRight size={16} /></button></li>
      </ul>
    </section>
    <section className="plain-section">
      <div className="app-section-heading"><div>
        <h2 className="plain-title">Бюджет поездки</h2>
        {currencyBudgets.map(({ currency, totalSpent }) => <p className="app-budget-value" key={currency}>{displayMoney(totalSpent, currency)}</p>)}
      </div><button className="btn-action-dark" onClick={() => setModalState({ type: 'add_expense', isOpen: true })}>Добавить расход</button></div>
      <button className="btn-link-action" onClick={() => setActiveTab('expenses')}>Расходы и взаиморасчёты <ArrowRight size={16} /></button>
    </section>
  </div>;
}
