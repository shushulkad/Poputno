import { createContext, useCallback, useContext, useEffect, useRef, useState } from 'react';
import { api } from '../api';

const AppContext = createContext(null);
const closedModal = { isOpen: false, type: null, data: null };
const emptyBudget = { balances: [], settlements: [], totalSpent: 0, perPerson: 0 };
const dateFormatter = new Intl.DateTimeFormat('ru-RU', { day: 'numeric', month: 'long', year: 'numeric' });

function formatDate(value) {
  return value ? dateFormatter.format(new Date(`${value}T12:00:00`)) : '';
}

function displayTrip(trip) {
  return {
    ...trip,
    statusLabel: { planning: 'В подготовке', ready: 'Готова к поездке', completed: 'Завершена' }[trip.status],
    dates: trip.startDate && trip.endDate ? `${formatDate(trip.startDate)} — ${formatDate(trip.endDate)}` : '',
  };
}

function planningBody(payload, field, files) {
  if (!files.length) return payload;
  if (files.reduce((bytes, file) => bytes + file.size, 0) > 10 * 1024 * 1024) {
    throw new Error('Общий размер новых фотографий должен быть до 10 МБ.');
  }
  const body = new FormData();
  body.set('payload', JSON.stringify(payload));
  for (const file of files) body.append(field, file);
  return body;
}

function photoBody({ photo, ...payload }) {
  return planningBody(payload, 'photo', photo ? [photo] : []);
}

function routeBody({ photos = [], ...payload }) {
  return planningBody(payload, 'photos', photos);
}

function pollBody({ options, ...poll }) {
  const photos = [];
  const values = options.map(({ photo, ...option }) => {
    if (!photo) return option;
    const photoIndex = photos.length;
    photos.push(photo);
    return { ...option, photoIndex };
  });
  return planningBody({ ...poll, options: values }, 'photos', photos);
}

function expenseBody(data) {
  const body = new FormData();
  for (const field of ['title', 'amount', 'paidById', 'date']) body.set(field, data[field]);
  if (data.currency !== undefined) body.set('currency', data.currency);
  body.set('splitWithIds', JSON.stringify(data.splitWithIds));
  if (data.splitMode) body.set('splitMode', data.splitMode);
  if (data.items) body.set('items', JSON.stringify(data.items));
  if (data.receipt) body.set('receipt', data.receipt);
  if (data.removeReceipt) body.set('removeReceipt', 'true');
  return body;
}

export function AppProvider({ children }) {
  const [screen, setScreen] = useState(() => window.location.hash || '#/login');
  const [session, setSession] = useState({ loading: true, user: null, error: '' });
  const [trips, setTrips] = useState([]);
  const [destinations, setDestinations] = useState([]);
  const [overview, setOverview] = useState({ loading: true, error: '' });
  const [detail, setDetail] = useState(null);
  const [activeTab, setActiveTab] = useState('overview');
  const [toastMessage, setToastMessage] = useState(null);
  const [modalState, setModalState] = useState(closedModal);
  const toastTimer = useRef(null);
  const sessionRequest = useRef(0);
  const overviewRequest = useRef(0);
  const detailRequest = useRef(0);
  const activeTripId = screen.match(/^#\/trips\/([1-9]\d*)$/)?.[1] ?? null;
  const inviteToken = screen.match(/^#\/join\/([\w-]{24,128})$/)?.[1] ?? null;
  const currentUser = session.user;
  const userId = currentUser?.id;
  const canCreateTrip = currentUser?.role === 'user';

  useEffect(() => {
    const onHash = () => {
      setScreen(window.location.hash || '#/login');
      setActiveTab('overview');
      setModalState(closedModal);
      window.scrollTo(0, 0);
    };
    window.addEventListener('hashchange', onHash);
    return () => window.removeEventListener('hashchange', onHash);
  }, []);

  const notify = useCallback((message, type = 'info') => {
    clearTimeout(toastTimer.current);
    setToastMessage({ text: message, type });
    toastTimer.current = setTimeout(() => setToastMessage(null), 4200);
  }, []);
  useEffect(() => () => clearTimeout(toastTimer.current), []);

  const endSession = useCallback(() => {
    sessionRequest.current++;
    overviewRequest.current++;
    detailRequest.current++;
    setSession({ loading: false, user: null, error: '' });
    setOverview({ loading: true, error: '' });
    setTrips([]);
    setDestinations([]);
    setDetail(null);
    setModalState(closedModal);
    const hash = window.location.hash;
    if (!hash.startsWith('#/join/') && hash !== '#/register') window.location.hash = '#/login';
  }, []);

  const request = useCallback(async (path, options) => {
    const sessionAtRequest = sessionRequest.current;
    try { return await api(path, options); }
    catch (error) {
      if (error.status === 401 && sessionAtRequest === sessionRequest.current) endSession();
      throw error;
    }
  }, [endSession]);
  const getAdminUsers = useCallback(() => request('/admin/users'), [request]);

  const checkSession = useCallback(async () => {
    const sequence = ++sessionRequest.current;
    setSession({ loading: true, user: null, error: '' });
    try {
      const user = await api('/auth/me');
      if (sessionRequest.current === sequence) setSession({ loading: false, user, error: '' });
    } catch (error) {
      if (sessionRequest.current === sequence) {
        setSession({ loading: false, user: null, error: error.status === 401 ? '' : error.message });
      }
    }
  }, []);
  useEffect(() => { checkSession(); }, [checkSession]);

  const refreshOverview = useCallback(async () => {
    const sequence = ++overviewRequest.current;
    try {
      const [nextTrips, nextDestinations] = await Promise.all([request('/trips'), request('/destinations')]);
      if (sequence !== overviewRequest.current) return;
      setTrips(nextTrips.map(displayTrip));
      setDestinations(nextDestinations);
      setOverview({ loading: false, error: '' });
    } catch (error) {
      if (sequence === overviewRequest.current) setOverview({ loading: false, error: error.message });
    }
  }, [request]);

  const refreshTrip = useCallback(async (tripId) => {
    const sequence = ++detailRequest.current;
    const path = `/trips/${tripId}`;
    try {
      const [trip, routeItems, routeCities, votes, finances] = await Promise.all([
        request(path), request(`${path}/route`), request(`${path}/route/cities`), request(`${path}/polls`), request(`${path}/expenses`),
      ]);
      if (sequence === detailRequest.current) {
        setDetail({ id: tripId, trip: { ...displayTrip(trip), routeItems, routeCities, votes, expenses: finances.expenses }, budget: finances.budget });
      }
    } catch (error) {
      if (sequence === detailRequest.current) {
        setDetail((previous) => error.status !== 403 && error.status !== 404 && previous?.id === tripId
          ? { ...previous, error: error.message }
          : { id: tripId, error: error.message });
      }
    }
  }, [request]);

  useEffect(() => {
    if (userId) refreshOverview();
  }, [userId, refreshOverview]);
  useEffect(() => {
    if (userId && activeTripId) refreshTrip(activeTripId);
  }, [userId, activeTripId, refreshTrip]);

  const currentDetail = detail?.id === activeTripId ? detail : null;
  const activeTrip = currentDetail?.trip ?? null;
  const isOwner = Boolean(activeTrip && activeTrip.creatorId === userId);
  const tripPath = `/trips/${activeTripId}`;

  function openTrip(tripId) {
    setActiveTab('overview');
    window.location.hash = `#/trips/${tripId}`;
  }

  function goToTripsList() {
    setActiveTab('overview');
    window.location.hash = '#/trips';
  }

  async function authenticate(mode, values) {
    const user = await api(`/auth/${mode}`, { method: 'POST', body: values });
    sessionRequest.current++;
    const pendingInvite = sessionStorage.getItem('poputno_pending_invite');
    const token = pendingInvite?.match(/^#\/join\/([\w-]{43})$/)?.[1];
    let nextScreen = '#/trips';
    if (token) {
      try {
        const trip = await api('/trips/join', { method: 'POST', body: { token } });
        nextScreen = `#/trips/${trip.id}`;
        sessionStorage.removeItem('poputno_pending_invite');
        notify('Вы присоединились к поездке.');
      } catch (error) {
        nextScreen = pendingInvite;
        notify(error.message, 'error');
      }
    } else {
      sessionStorage.removeItem('poputno_pending_invite');
    }
    window.location.hash = nextScreen;
    setSession({ loading: false, user, error: '' });
  }

  // После записи перечитываем данные сервера, включая агрегаты и права участника.
  async function mutate(path, method, body, { message, overview: reloadOverview = false, trip: reloadTrip = false } = {}) {
    let result;
    try { result = await request(path, { method, body }); }
    catch (error) { notify(error.message, 'error'); throw error; }
    const stillOnTrip = window.location.hash === `#/trips/${activeTripId}`;
    await Promise.all([
      reloadOverview && refreshOverview(),
      reloadTrip && stillOnTrip && refreshTrip(activeTripId),
    ]);
    if (message) notify(message);
    return result;
  }

  const tripChange = (path, method, body, message, reloadOverview = false) => (
    mutate(`${tripPath}${path}`, method, body, { message, trip: true, overview: reloadOverview })
  );

  const createTrip = async ({ photo, coverImage, ...data }) => {
    const hasCover = Boolean(photo || coverImage);
    const trip = await mutate('/trips', 'POST', data, { overview: !hasCover, message: hasCover ? undefined : 'Поездка создана.' });
    if (hasCover) {
      try {
        await request(`/trips/${trip.id}/cover`, { method: 'PATCH', body: photo ? photoBody({ photo }) : { coverImage } });
        notify('Поездка создана.');
      } catch (error) {
        notify(`Поездка создана, но обложка не сохранилась: ${error.message}`, 'error');
      }
      await refreshOverview();
    }
    openTrip(trip.id);
    return trip;
  };
  const deleteTrip = async (id) => {
    await mutate(`/trips/${id}`, 'DELETE', undefined, { overview: true, message: 'Поездка удалена.' });
    goToTripsList();
  };
  const joinTrip = async (token) => {
    const trip = await mutate('/trips/join', 'POST', { token }, { overview: true, message: 'Вы присоединились к поездке.' });
    sessionStorage.removeItem('poputno_pending_invite');
    openTrip(trip.id);
  };
  const generateInvite = async () => {
    const { token } = await mutate(`${tripPath}/invite`, 'POST');
    return `${window.location.origin}${window.location.pathname}#/join/${token}`;
  };
  const saveProfile = async (data) => {
    const user = await mutate('/profile', 'PATCH', data, { message: 'Профиль сохранён.', overview: true, trip: Boolean(activeTripId) });
    setSession({ loading: false, user, error: '' });
  };
  const deleteProfile = async (password) => {
    await mutate('/profile', 'DELETE', { password });
    endSession();
  };
  const logout = async () => {
    await mutate('/auth/logout', 'POST');
    endSession();
  };

  return <AppContext.Provider value={{
    screen, currentUser, session, checkSession, authenticate, logout, saveProfile, deleteProfile,
    activeTripId, activeTrip, isOwner, canCreateTrip, inviteToken, joinTrip, openTrip, goToTripsList,
    viewMode: activeTripId ? 'trip_detail' : 'trips_list', activeTab, setActiveTab,
    overview, refreshOverview, currentDetail, refreshTrip, trips, destinations, toastMessage, notify, modalState, setModalState,
    createTrip, deleteTrip, generateInvite,
    updateActiveTrip: (data) => tripChange('', 'PATCH', data, 'Поездка обновлена.', true),
    updateCover: (data) => tripChange('/cover', 'PATCH', photoBody(data), 'Обложка обновлена.', true),
    inviteMember: (email) => tripChange('/members', 'POST', { email }, 'Участник добавлен.', true),
    removeMember: async (id) => {
      if (id === userId) {
        await mutate(`${tripPath}/members/${id}`, 'DELETE', undefined, { overview: true, message: 'Вы вышли из поездки.' });
        goToTripsList();
      } else await tripChange(`/members/${id}`, 'DELETE', undefined, 'Участник удалён.', true);
    },
    addRouteCity: (data) => tripChange('/route/cities', 'POST', data, 'Город добавлен в маршрут.', true),
    editRouteCity: (id, data) => tripChange(`/route/cities/${id}`, 'PATCH', data, 'Город обновлён.', true),
    removeRouteCity: (id) => tripChange(`/route/cities/${id}`, 'DELETE', undefined, 'Город удалён из маршрута.', true),
    addRouteItem: (data) => tripChange('/route', 'POST', routeBody(data), 'Место добавлено в маршрут.', true),
    editRouteItem: (id, data) => tripChange(`/route/${id}`, 'PATCH', routeBody(data), 'Маршрут обновлён.'),
    removeRouteItem: (id) => tripChange(`/route/${id}`, 'DELETE', undefined, 'Место удалено из маршрута.', true),
    toggleRouteItemStatus: (item) => tripChange(`/route/${item.id}`, 'PATCH', { completed: !item.completed }),
    createVote: (data) => tripChange('/polls', 'POST', pollBody(data), 'Голосование создано.'),
    castVote: (pollId, optionId) => tripChange(`/polls/${pollId}/vote`, 'PUT', { optionIds: [optionId] }, 'Голос сохранён.'),
    closeVote: (pollId) => tripChange(`/polls/${pollId}/close`, 'PATCH', undefined, 'Голосование завершено.'),
    addDateOption: (pollId, data) => tripChange(`/polls/${pollId}/options`, 'POST', data, 'Период добавлен.'),
    setVoteOptions: (pollId, optionIds) => tripChange(`/polls/${pollId}/vote`, 'PUT', { optionIds }, 'Доступность сохранена.'),
    confirmTripDates: (pollId, optionId) => tripChange(`/polls/${pollId}/confirm-date`, 'PATCH', { optionId }, 'Даты поездки утверждены.', true),
    addExpense: (data) => tripChange('/expenses', 'POST', expenseBody(data), 'Расход добавлен.'),
    recognizeReceipt: (file, signal) => {
      const body = new FormData();
      body.set('receipt', file);
      return request(`${tripPath}/expenses/recognize`, { method: 'POST', body, signal });
    },
    selectExpenseItems: (expenseId, itemIds) => tripChange(`/expenses/${expenseId}/items/selection`, 'PUT', { itemIds }),
    updateExpense: (id, data) => tripChange(`/expenses/${id}`, 'PATCH', expenseBody(data), 'Расход изменён.'),
    deleteExpense: (id) => tripChange(`/expenses/${id}`, 'DELETE', undefined, 'Расход удалён.'),
    calculateBalances: () => currentDetail?.budget || emptyBudget,
    getAdminUsers,
    setUserStatus: (id, status, reason) => mutate(`/admin/users/${id}`, 'PATCH', { status, reason }, { message: 'Статус изменён.' }),
    addDestination: (data) => mutate('/admin/destinations', 'POST', data, { message: 'Направление добавлено.', overview: true }),
    editDestination: (id, data) => mutate(`/admin/destinations/${id}`, 'PATCH', data, { message: 'Направление изменено.', overview: true }),
    deleteDestination: (id) => mutate(`/admin/destinations/${id}`, 'DELETE', undefined, { message: 'Направление удалено.', overview: true }),
  }}>
    {children}
  </AppContext.Provider>;
}

// eslint-disable-next-line react-refresh/only-export-components
export const useApp = () => useContext(AppContext);
