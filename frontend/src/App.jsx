import { useEffect, useState } from 'react';
import { AuthPage } from './components/AuthPage';
import { AppProvider, useApp } from './context/AppContext';
import { Sidebar } from './components/Sidebar';
import { Header } from './components/Header';
import { TripsPage } from './components/TripsPage';
import { OverviewTab } from './components/tabs/OverviewTab';
import { RouteTab } from './components/tabs/RouteTab';
import { VotesTab } from './components/tabs/VotesTab';
import { ExpensesTab } from './components/tabs/ExpensesTab';
import { MembersTab } from './components/tabs/MembersTab';
import { DatesTab } from './components/tabs/DatesTab';
import { AdminTab } from './components/tabs/AdminTab';
import { Modals } from './components/modals/Modals';
import './Application.css';

const sections = [
  ['overview', 'Обзор', OverviewTab],
  ['route', 'Маршрут', RouteTab],
  ['dates', 'Даты', DatesTab],
  ['votes', 'Голосования', VotesTab],
  ['expenses', 'Расходы', ExpensesTab],
  ['members', 'Участники', MembersTab],
];

function JoinScreen() {
  const { currentUser, inviteToken, joinTrip } = useApp();
  const [pending, setPending] = useState(false);
  const [error, setError] = useState('');

  function rememberInvite() {
    sessionStorage.setItem('poputno_pending_invite', window.location.hash);
  }

  async function join() {
    setPending(true);
    setError('');
    try { await joinTrip(inviteToken); }
    catch (failure) { setError(failure.message); }
    finally { setPending(false); }
  }

  return <div className="app-centered">
    <section className="card app-message">
      <h1>Приглашение в поездку</h1>
      {currentUser ? <>
        <p>Вы присоединитесь как {currentUser.name}.</p>
        <div className="app-actions">
          <button className="btn-action-dark" onClick={join} disabled={pending}>{pending ? 'Подождите…' : 'Присоединиться'}</button>
          <a className="btn-action-light" href="#/trips" onClick={() => sessionStorage.removeItem('poputno_pending_invite')}>К моим поездкам</a>
        </div>
      </> : <>
        <p>Создайте аккаунт или войдите. После этого вы автоматически присоединитесь к поездке.</p>
        <div className="app-actions">
          <a className="btn-action-dark" href="#/register" onClick={rememberInvite}>Зарегистрироваться и присоединиться</a>
          <a className="btn-action-light" href="#/login" onClick={rememberInvite}>Войти и присоединиться</a>
        </div>
      </>}
      {error && <p className="app-error" role="alert">{error}</p>}
    </section>
  </div>;
}

function TripScreen() {
  const { activeTrip, activeTripId, activeTab, setActiveTab, currentDetail, refreshTrip, goToTripsList } = useApp();
  const Tab = sections.find(([key]) => activeTab === key)?.[2] ?? OverviewTab;
  const error = currentDetail?.error;
  return <>
    {error && <div className="app-status-panel" role="alert">
      <p>{error}</p>
      <button className="btn-action-light" onClick={() => refreshTrip(activeTripId)}>Повторить</button>
      <button className="btn-action-light" onClick={goToTripsList}>К списку поездок</button>
    </div>}
    {activeTrip ? <>
      <Header />
      <nav className="tabs-bar" aria-label="Разделы поездки">
        {sections.map(([key, label]) => <button key={key} type="button"
          className={`tab-link ${activeTab === key ? 'active' : ''}`}
          aria-current={activeTab === key ? 'page' : undefined} onClick={() => setActiveTab(key)}>{label}</button>)}
      </nav>
      <Tab key={activeTripId} />
    </> : !error && <p className="app-status-panel" role="status">Загружаем поездку…</p>}
  </>;
}

function Workspace() {
  const { screen, currentUser, activeTripId, goToTripsList } = useApp();
  return <div className="layout">
    <Sidebar />
    <main className="main-content">
      {screen === '#/admin' ? currentUser.role === 'admin' ? <AdminTab /> :
        <div className="app-status-panel" role="alert"><p>Этот раздел доступен администратору.</p>
          <button className="btn-action-light" onClick={goToTripsList}>К моим поездкам</button></div>
        : activeTripId ? <TripScreen /> : <TripsPage />}
    </main>
    <Modals />
  </div>;
}

function Screens() {
  const { screen, currentUser, session, inviteToken, authenticate, checkSession, toastMessage } = useApp();
  const isRegister = screen === '#/register';
  useEffect(() => {
    document.title = `${inviteToken ? 'Приглашение' : currentUser ? screen === '#/admin' ? 'Администрирование' : 'Мои поездки' : isRegister ? 'Регистрация' : 'Вход'} — Попутно`;
  }, [screen, currentUser, inviteToken, isRegister]);

  return <>
    {session.loading ? <div className="app-centered" role="status">Открываем «Попутно»…</div> :
      inviteToken ? <JoinScreen key={inviteToken} /> :
        currentUser ? <Workspace /> :
          <AuthPage key={screen} isRegister={isRegister} authenticate={authenticate} connectionError={session.error} retry={checkSession} />}
    {toastMessage && <div className={`human-toast ${toastMessage.type === 'error' ? 'human-toast-error' : ''}`}
      role={toastMessage.type === 'error' ? 'alert' : 'status'}>{toastMessage.text}</div>}
  </>;
}

export default function App() {
  return <AppProvider><Screens /></AppProvider>;
}
