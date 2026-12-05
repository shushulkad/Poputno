import { useEffect, useRef, useState } from 'react';
import { Copy, ImagePlus, Plus, X } from 'lucide-react';
import { useApp } from '../../context/AppContext';
import { DateRangeFields } from '../DateRangeFields';
import { SearchSelect } from '../SearchSelect';
import { usePendingAction } from '../usePendingAction';
import { currencyDigits, currencyName, dateRange, defaultCurrency, displayMoney, expenseCurrencies, localDate, POLL_CATEGORIES } from '../tripPresentation';
import '../TripEditing.css';

const BUTTON = 'btn-action-dark';
const SECONDARY = 'btn-action-light';

function ErrorMessage({ error }) {
  return error ? <p className="trip-form-error" role="alert">{error}</p> : null;
}

function Form({ action, onSubmit, onClose, submitLabel, children, disabled = false }) {
  async function submit(event) {
    event.preventDefault();
    if (disabled) return;
    const values = new FormData(event.currentTarget);
    if (await action.run(() => onSubmit(values))) onClose?.();
  }

  return (
    <form className="trip-edit-form" onSubmit={submit} aria-busy={action.pending || disabled}>
      <fieldset disabled={action.pending || disabled}>{children}</fieldset>
      <ErrorMessage error={action.error} />
      <button type="submit" className={BUTTON} disabled={action.pending || disabled}>
        {action.pending ? 'Сохраняем…' : submitLabel}
      </button>
    </form>
  );
}

function Field({ label, children }) {
  return <label className="trip-edit-field"><span>{label}</span>{children}</label>;
}

function Dialog({ title, onClose, children }) {
  const dialog = useRef(null);
  useEffect(() => {
    const node = dialog.current;
    node.showModal();
    return () => node.close();
  }, []);

  return (
    <dialog
      ref={dialog}
      className="modal-card trip-edit-dialog"
      aria-labelledby="trip-edit-dialog-title"
      onCancel={event => { event.preventDefault(); onClose(); }}
    >
      <h2 id="trip-edit-dialog-title">{title}</h2>
      <button className="modal-close" type="button" onClick={onClose} aria-label="Закрыть окно"><X size={20} /></button>
      {children}
    </dialog>
  );
}

function TripForm({ trip, onSubmit, onChangeCover, onClose }) {
  const action = usePendingAction();
  function save(values) {
    const data = { title: values.get('title').trim(), note: values.get('note').trim() };
    if (trip) return onSubmit({ ...data, status: values.get('status') });
    const photo = selectedPhoto(values, 'photo');
    const coverImage = values.get('coverImage')?.trim();
    return onSubmit({ ...data, ...(photo ? { photo } : coverImage ? { coverImage } : {}) });
  }
  return (
    <Form action={action} onSubmit={save} onClose={onClose} submitLabel={trip ? 'Сохранить поездку' : 'Создать поездку'}>
      <Field label="Название"><input name="title" required maxLength={160} defaultValue={trip?.title || ''} /></Field>
      {trip && <Field label="Статус">
        <select name="status" defaultValue={trip.status}>
          <option value="planning">В планах</option>
          <option value="ready">Готова</option>
          <option value="completed">Завершена</option>
        </select>
      </Field>}
      <Field label="Общая заметка"><textarea name="note" rows={3} maxLength={4000} defaultValue={trip?.note || ''} /></Field>
      {!trip && <>
        <PhotoField />
        <Field label="Ссылка на обложку"><input type="url" name="coverImage" maxLength={2048} placeholder="https://…" /></Field>
      </>}
      {trip && onChangeCover && (
        <button type="button" className={SECONDARY} onClick={onChangeCover}>
          <ImagePlus size={16} /> {trip.coverImage ? 'Изменить обложку' : 'Добавить обложку'}
        </button>
      )}
    </Form>
  );
}

function RouteCityForm({ city, destinations, onSubmit, onClose }) {
  const action = usePendingAction();
  const [destination, setDestination] = useState(city?.destinationId ? String(city.destinationId) : '');
  const [manual, setManual] = useState(Boolean(city && !city.destinationId));
  const [country, setCountry] = useState(null);
  const selectedDestination = destinations.find(item => String(item.id) === destination);
  const selectedCountry = country ?? (destination ? selectedDestination?.region || city?.country || '__other__' : '');
  const countries = [...new Set(destinations.map(item => item.region || '__other__'))].sort((a, b) => a.localeCompare(b, 'ru'))
    .map(value => ({ value, label: value === '__other__' ? 'Без страны' : value }));
  const cities = destinations.filter(item => (item.region || '__other__') === selectedCountry)
    .map(item => ({ value: String(item.id), label: item.title }));

  function save(values) {
    if (manual) return onSubmit({ city: values.get('city').trim(), country: values.get('country').trim() });
    if (!destination) throw new Error('Выберите страну и город.');
    return onSubmit({ destinationId: destination });
  }

  return (
    <Form action={action} onSubmit={save} onClose={onClose} submitLabel={city ? 'Сохранить город' : 'Добавить город'}>
      {manual ? <div className="trip-edit-two">
        <Field label="Страна"><input name="country" required maxLength={160} defaultValue={city?.country || ''} /></Field>
        <Field label="Город"><input name="city" required maxLength={200} defaultValue={city?.city || ''} /></Field>
      </div> : <div className="trip-edit-two">
        <SearchSelect label="Страна" name="country" required value={selectedCountry} options={countries}
          placeholder="Найти страну" onChange={next => {
            setCountry(next);
            if (next !== selectedCountry) setDestination('');
          }} />
        <SearchSelect label="Город" name="destinationId" required value={destination} options={cities}
          placeholder={selectedCountry ? 'Найти город' : 'Сначала выберите страну'} disabled={!selectedCountry} onChange={setDestination} />
      </div>}
      <button type="button" className="btn-link-action" onClick={() => setManual(value => !value)}>
        {manual ? 'Выбрать из справочника' : 'Указать направление вручную'}
      </button>
    </Form>
  );
}

function checkedPhoto(photo) {
  if (!photo?.size) return null;
  if (photo.size > 5 * 1024 * 1024) throw new Error('Размер фотографии должен быть до 5 МБ.');
  return photo;
}

function selectedPhoto(values, name) {
  return checkedPhoto(values.get(name));
}

function PhotoField({ name = 'photo', multiple = false }) {
  return <Field label={multiple ? 'Фотографии' : 'Фотография'}>
    <input type="file" name={name} multiple={multiple} accept="image/jpeg,image/png,image/webp,image/gif" />
  </Field>;
}

function toMinutes(time) {
  if (!time) return null;
  const [h, m] = time.split(':').map(Number);
  return h * 60 + m;
}

function fromMinutes(total) {
  const clamped = Math.min(23 * 60 + 59, Math.max(0, total));
  return String(Math.floor(clamped / 60)).padStart(2, '0') + ':' + String(clamped % 60).padStart(2, '0');
}

function RouteItemForm({ item, cities, items, cityId, dayNumber, onSubmit, onClose }) {
  const action = usePendingAction();
  const [selectedCity, setSelectedCity] = useState(String(item?.cityId ?? cityId ?? ''));
  const [day, setDay] = useState(String(item?.dayNumber ?? dayNumber ?? 1));
  const [start, setStart] = useState(item?.time || '');
  const cityOptions = cities.map(city => ({ value: city.id, label: city.country ? city.city + ', ' + city.country : city.city }));
  const cityNames = new Map(cities.map(city => [String(city.id), city.city]));
  const needsCity = !item || Boolean(item.cityId);
  if (!needsCity) cityOptions.unshift({ value: '', label: 'Без города' });
  const dayPlaces = items.filter(place => place.dayNumber === Number(day) && place.id !== item?.id);
  const earliestMinutes = item ? null : dayPlaces.reduce((latest, place) => {
    if (!place.time) return latest;
    const endMins = place.endTime ? toMinutes(place.endTime) : toMinutes(place.time) + 30;
    const buffer = place.cityId && selectedCity && String(place.cityId) !== String(selectedCity) ? 60 : 0;
    const candidate = endMins + buffer;
    return latest === null || candidate > latest ? candidate : latest;
  }, null);
  const earliest = earliestMinutes !== null && earliestMinutes <= 23 * 60 + 59 ? fromMinutes(earliestMinutes) : '';
  const dayBlockedByTravel = earliestMinutes !== null && earliestMinutes > 23 * 60 + 59;
  const savedPhotos = item?.photos ?? [];

  function save(values) {
    const time = values.get('time') || null;
    const endTime = values.get('endTime') || null;
    if (needsCity && !selectedCity) throw new Error('Выберите город маршрута.');
    if (endTime && (!time || endTime <= time)) throw new Error('Время окончания должно быть позже начала.');
    if (time) {
      const s2 = toMinutes(time);
      const e2 = endTime ? toMinutes(endTime) : s2 + 30;
      for (const place of dayPlaces) {
        if (!place.time) continue;
        const s1 = toMinutes(place.time);
        const e1 = place.endTime ? toMinutes(place.endTime) : s1 + 30;
        const differentCity = Boolean(place.cityId && selectedCity && String(place.cityId) !== String(selectedCity));
        if (differentCity) {
          if (!(s2 >= e1 + 60 || e2 + 60 <= s1)) {
            const otherCity = cityNames.get(String(place.cityId)) || 'другом городе';
            const nextFree = e1 + 60 <= 23 * 60 + 59 ? ` (свободно с ${fromMinutes(e1 + 60)})` : '';
            throw new Error(`В день ${day} с ${place.time}${place.endTime ? ' до ' + place.endTime : ''} вы в городе ${otherCity}. Между городами нужен перерыв минимум 1 час на дорогу${nextFree} или выберите другой день.`);
          }
        } else {
          const overlaps = (s2 < e1 && e2 > s1) || s2 === s1 || (s2 > s1 && s2 < e1) || (s1 > s2 && s1 < e2);
          if (overlaps) {
            throw new Error(`В день ${day} время пересекается с «${place.title}» (${place.time}${place.endTime ? '–' + place.endTime : ''}).`);
          }
        }
      }
    }
    const photos = values.getAll('photos').map(checkedPhoto).filter(Boolean);
    const removePhotoIds = values.getAll('removePhotoIds');
    if (savedPhotos.length - removePhotoIds.length + photos.length > 8) throw new Error('Можно добавить до 8 фотографий к месту.');
    return onSubmit({
      title: values.get('title').trim(), cityId: selectedCity || null,
      dayNumber: Number(day), time, endTime,
      description: values.get('description').trim(), link: values.get('link').trim(),
      photos, removePhotoIds,
    });
  }
  return (
    <Form action={action} onClose={onClose} submitLabel={item ? 'Сохранить место' : 'Добавить место'} onSubmit={save}>
      <Field label="Место или занятие"><input name="title" required maxLength={200} defaultValue={item?.title || ''} /></Field>
      <div className="trip-edit-two">
        <SearchSelect label="Город маршрута" name="cityId" required={needsCity} value={selectedCity}
          options={cityOptions} placeholder="Найти город" onChange={setSelectedCity} />
        <Field label="День поездки"><input type="number" name="dayNumber" min={1} max={365} required value={day}
          onChange={event => setDay(event.target.value)} /></Field>
      </div>
      <div className="trip-edit-two">
        <Field label="Время начала"><input type="time" name="time" min={earliest || undefined} value={start}
          onChange={event => setStart(event.target.value)} aria-describedby={earliest ? 'route-start-limit' : undefined} /></Field>
        <Field label="Время окончания"><input type="time" name="endTime" min={start || earliest || undefined} defaultValue={item?.endTime || ''} /></Field>
      </div>
      {earliest && <p className="trip-hint" id="route-start-limit">Свободное время в день {day} — с {earliest}.</p>}
      {dayBlockedByTravel && <p className="trip-hint" id="route-start-limit">День {day} занят в другом городе до позднего вечера — выберите следующий день.</p>}
      <Field label="Описание"><textarea name="description" rows={3} maxLength={3000} defaultValue={item?.description || ''} /></Field>
      <Field label="Ссылка на видео или статью"><input type="url" name="link" maxLength={2048} defaultValue={item?.link || ''} placeholder="https://…" /></Field>
      {savedPhotos.length > 0 && <div className="trip-route-photo-grid">
        {savedPhotos.map((photo, index) => <label key={photo.id} className="trip-route-photo">
          <img className="trip-attachment-photo" src={photo.url} alt="" />
          <span className="trip-edit-inline-check"><input type="checkbox" name="removePhotoIds" value={photo.id}
            aria-label={'Удалить фотографию ' + (index + 1)} /> Удалить</span>
        </label>)}
      </div>}
      <PhotoField name="photos" multiple />
      <p className="trip-hint">До 8 фотографий на место. До 5 МБ на файл и 10 МБ за загрузку.</p>
    </Form>
  );
}

const pollQuestions = {
  direction: 'Куда едем?',
  accommodation: 'Где остановимся?',
  activity: 'Чем займёмся?',
  plan: 'Какой план поездки выберем?',
  dates: 'Когда едем?',
};

function VoteForm({ category, minDate, isOwner, onSubmit, onClose }) {
  const [selectedCategory, setCategory] = useState(POLL_CATEGORIES[category] && (isOwner || category !== 'dates') ? category : 'direction');
  const [questions, setQuestions] = useState({});
  const [optionCount, setOptionCount] = useState(2);
  const action = usePendingAction();
  const isDates = selectedCategory === 'dates';
  const minimum = isDates ? 1 : 2;

  function save(values) {
    const options = Array.from({ length: optionCount }, (_, index) => {
      if (!isDates) return {
        text: values.get('option-' + index).trim(),
        description: values.get('description-' + index).trim(),
        link: values.get('link-' + index).trim(),
        price: values.get('price-' + index).trim(),
        photo: selectedPhoto(values, 'photo-' + index),
      };
      const startDate = values.get('start-' + index);
      const endDate = values.get('end-' + index);
      if (startDate < localDate()) throw new Error('Вариант ' + (index + 1) + ': нельзя выбрать уже прошедшую дату.');
      if (minDate && startDate < minDate) throw new Error('Вариант ' + (index + 1) + ': дата не может быть раньше начала поездки (' + dateRange(minDate, minDate) + ').');
      if (endDate < startDate) throw new Error('Вариант ' + (index + 1) + ' содержит неверный интервал.');
      return { text: dateRange(startDate, endDate), startDate, endDate };
    });
    if (new Set(options.map(option => option.text.toLocaleLowerCase('ru'))).size !== options.length) {
      throw new Error('Добавьте разные варианты ответа.');
    }
    return onSubmit({ title: values.get('title').trim(), category: selectedCategory, options });
  }

  return (
    <Form action={action} onSubmit={save} onClose={onClose} submitLabel="Опубликовать голосование">
      <Field label="Тема">
        <select name="category" value={selectedCategory} onChange={event => {
          setCategory(event.target.value);
          if (event.target.value !== 'dates') setOptionCount(count => Math.max(2, count));
        }}>
          {Object.entries(POLL_CATEGORIES).filter(([key]) => isOwner || key !== 'dates').map(([key, label]) => <option key={key} value={key}>{label}</option>)}
        </select>
      </Field>
      <Field label="Вопрос"><input name="title" required maxLength={200}
        value={questions[selectedCategory] ?? pollQuestions[selectedCategory]}
        onChange={event => setQuestions(previous => ({ ...previous, [selectedCategory]: event.target.value }))} /></Field>
      {Array.from({ length: optionCount }, (_, index) => (
        isDates ? (
          <div className="trip-form-option" key={'dates-' + index}>
            <strong>Вариант {index + 1}</strong>
            <DateRangeFields startName={'start-' + index} endName={'end-' + index} minDate={minDate} />
          </div>
        ) : (
          <div className="trip-form-option" key={'text-' + index}>
            <Field label={'Вариант ' + (index + 1)}><input name={'option-' + index} required maxLength={240} /></Field>
            <Field label="Ссылка"><input type="url" name={'link-' + index} maxLength={2048} placeholder="https://…" /></Field>
            <PhotoField name={'photo-' + index} />
            <details className="trip-option-details">
              <summary>Описание и цена</summary>
              <div className="trip-edit-stack">
                <Field label="Описание"><textarea name={'description-' + index} maxLength={3000} rows={2} /></Field>
                <Field label="Стоимость"><input name={'price-' + index} maxLength={120} placeholder="Например, 25 BYN с человека" /></Field>
              </div>
            </details>
          </div>
        )
      ))}
      <div className="trip-edit-actions">
        {optionCount < 12 && <button type="button" className={SECONDARY} onClick={() => setOptionCount(optionCount + 1)}><Plus size={16} /> Добавить вариант</button>}
        {optionCount > minimum && <button type="button" className={SECONDARY} onClick={() => setOptionCount(optionCount - 1)}>Убрать последний</button>}
      </div>
    </Form>
  );
}

function ExpenseForm({ expense, minDate, members, currentUser, recognizeReceipt, onSubmit, onClose }) {
  const action = usePendingAction();
  const today = localDate();
  const defaultExpenseDate = expense?.date?.slice(0, 10) || (minDate && today < minDate ? minDate : today);
  const [amount, setAmount] = useState(String(expense?.amount ?? ''));
  const [currency, setCurrency] = useState(expense?.currency || defaultCurrency);
  const initiallyPersonal = Boolean(
    expense && expense.splitMode === 'equal'
    && expense.splitWithIds?.length === 1
    && String(expense.splitWithIds[0]) === String(expense.paidById),
  );
  const [splitChoice, setSplitChoice] = useState(initiallyPersonal ? 'personal' : (expense?.splitMode || 'equal'));
  const splitMode = splitChoice === 'items' ? 'items' : 'equal';
  const [items, setItems] = useState(() => (expense?.items || []).map(item => ({ id: item.id, key: 'saved-' + item.id, title: item.title, amount: String(item.amount) })));
  const [recognition, setRecognition] = useState({ pending: false, error: '', review: false });
  const currencyChosen = useRef(false);
  const recognitionRequest = useRef(null);
  const nextItem = useRef(0);
  useEffect(() => () => recognitionRequest.current?.abort(), []);
  const activeMembers = members.filter(member => !member.status || member.status === 'active');
  const [splitIds, setSplitIds] = useState(() => new Set((expense?.splitWithIds || activeMembers.map(member => member.id)).map(String)));
  const availableMembers = members.filter(member => member.status == null || member.status === 'active'
    || splitIds.has(String(member.id)) || String(expense?.paidById) === String(member.id));
  const [removeReceipt, setRemoveReceipt] = useState(false);
  const digits = currencyDigits(currency || defaultCurrency);
  const scale = 10 ** digits;
  const minimum = 1 / scale;
  const maximum = (10 ** 10 * scale - 1) / scale;
  const itemUnits = items.reduce((sum, item) => sum + (Math.round(Number(item.amount) * scale) || 0), 0);
  const amountUnits = Math.round(Number(amount) * scale);
  const currencyLabel = currency ? ', ' + currency : '';
  const currencyOptions = currency && !expenseCurrencies.includes(currency) ? [...expenseCurrencies, currency] : expenseCurrencies;

  function updateItem(key, field, value) {
    setItems(previous => previous.map(item => item.key === key ? { ...item, [field]: value } : item));
  }

  async function readReceipt(event) {
    const file = event.target.files[0];
    recognitionRequest.current?.abort();
    if (!file) {
      setCurrency(previous => previous || expense?.currency || defaultCurrency);
      setRecognition({ pending: false, error: '', review: false });
      return;
    }
    if (!currencyChosen.current) setCurrency('');
    const controller = new AbortController();
    recognitionRequest.current = controller;
    setRecognition({ pending: true, error: '', review: false });
    try {
      const result = await recognizeReceipt(file, controller.signal);
      if (controller.signal.aborted) return;
      if (result.amount) setAmount(result.amount);
      if (result.currency) {
        setCurrency(result.currency);
        currencyChosen.current = false;
      }
      if (result.items.length) {
        setItems(result.items.map(item => ({ ...item, key: 'new-' + nextItem.current++ })));
        setSplitChoice('items');
      }
      setRecognition({ pending: false, error: '', review: result.needsReview });
    } catch (error) {
      if (!controller.signal.aborted) setRecognition({ pending: false, error: error.message, review: false });
    }
  }

  function toggleMember(id, checked) {
    setSplitIds(previous => {
      const updated = new Set(previous);
      if (checked) updated.add(String(id));
      else updated.delete(String(id));
      return updated;
    });
  }

  function save(values) {
    const spentDate = values.get('date');
    const paidById = values.get('paidById');
    if (minDate && spentDate < minDate) throw new Error('Дата расхода не может быть раньше начала поездки (' + dateRange(minDate, minDate) + ').');
    if (splitChoice === 'equal' && splitIds.size === 0) throw new Error('Выберите, между кем разделить расход.');
    if (splitChoice === 'items' && (!items.length || itemUnits !== amountUnits)) throw new Error('Сумма позиций должна совпадать с суммой расхода. Проверьте позиции чека.');
    const file = values.get('receipt');
    return onSubmit({
      title: values.get('title').trim(),
      amount: values.get('amount'),
      currency,
      paidById,
      date: spentDate,
      splitWithIds: splitChoice === 'personal' ? [paidById] : [...splitIds],
      receipt: file?.size ? file : null,
      removeReceipt,
      splitMode,
      items: splitMode === 'items' ? items.map(({ id, title, amount }) => ({ id, title, amount })) : undefined,
    });
  }

  return (
    <Form action={action} onSubmit={save} onClose={onClose} disabled={recognition.pending} submitLabel={expense ? 'Сохранить расход' : 'Записать расход'}>
      <Field label="За что платили"><input name="title" required maxLength={200} defaultValue={expense?.title || ''} /></Field>
      <div className="trip-edit-two">
        <Field label={'Сумма' + currencyLabel}>
          <input name="amount" type="number" min={minimum} max={maximum} step={minimum} required value={amount} onChange={event => setAmount(event.target.value)} />
        </Field>
        <Field label="Валюта">
          <select name="currency" required value={currency} onChange={event => {
            currencyChosen.current = Boolean(event.target.value);
            setCurrency(event.target.value);
          }}>
            <option value="" disabled>Выберите валюту</option>
            {currencyOptions.map(code => <option key={code} value={code}>{code} · {currencyName(code)}</option>)}
          </select>
        </Field>
      </div>
      <div className="trip-edit-two">
        <Field label="Дата">
          <input name="date" type="date" required min={minDate || undefined} defaultValue={defaultExpenseDate} />
        </Field>
        <Field label="Кто оплатил">
          <select name="paidById" required defaultValue={expense?.paidById || currentUser.id}>
            {availableMembers.map(member => <option value={member.id} key={member.id}>{member.name}</option>)}
          </select>
        </Field>
      </div>
      <Field label={expense?.receiptUrl ? 'Заменить чек' : 'Прикрепить чек'}>
        <input type="file" name="receipt" accept="image/jpeg,image/png,application/pdf" disabled={removeReceipt} onChange={readReceipt} />
      </Field>
      {recognition.pending && <p role="status">Распознаём сумму, валюту и позиции чека…</p>}
      <ErrorMessage error={recognition.error} />
      {!currency && !recognition.pending && <p role="status" className="trip-hint">Выберите валюту, указанную на чеке.</p>}
      {recognition.review && <p role="status" className="trip-hint">Проверьте распознанные позиции и итоговую сумму. Недостающие позиции можно добавить вручную.</p>}
      <Field label="Как разделить расход">
        <select name="splitMode" value={splitChoice} onChange={event => setSplitChoice(event.target.value)}>
          <option value="equal">Поровну между участниками</option>
          <option value="personal">Личный расход (только на себя)</option>
          <option value="items">По выбранным позициям чека</option>
        </select>
      </Field>
      {splitChoice === 'personal' && (
        <p className="trip-hint">Личный расход — сумма полностью относится на плательщика и не создаёт долгов перед другими участниками.</p>
      )}
      {splitChoice === 'equal' && <fieldset className="trip-edit-checklist">
        <legend>Между кем разделить</legend>
        {availableMembers.map(member => (
          <label key={member.id}>
            <input type="checkbox" checked={splitIds.has(String(member.id))} onChange={event => toggleMember(member.id, event.target.checked)} />
            {member.name}
          </label>
        ))}
      </fieldset>}
      {splitChoice === 'items' && <section className="trip-edit-stack" aria-label="Позиции чека">
        <p className="trip-hint">После сохранения каждый участник отметит, что он брал. Общая позиция делится поровну между выбравшими её.</p>
        {items.map((item, index) => <div className="trip-form-option trip-edit-stack" key={item.key}>
          <Field label={'Позиция ' + (index + 1)}><input name={'item-title-' + index} value={item.title} required maxLength={240} onChange={event => updateItem(item.key, 'title', event.target.value)} /></Field>
          <div className="trip-item-editor-price">
            <Field label={'Стоимость позиции' + currencyLabel}><input name={'item-amount-' + index} type="number" min={minimum} max={maximum} step={minimum} required value={item.amount} onChange={event => updateItem(item.key, 'amount', event.target.value)} /></Field>
            <button type="button" className={SECONDARY} aria-label={'Удалить позицию ' + (index + 1)} onClick={() => setItems(previous => previous.filter(row => row.key !== item.key))}><X size={17} /></button>
          </div>
        </div>)}
        <p>Сумма позиций · {displayMoney(itemUnits / scale, currency)}</p>
        {itemUnits > 0 && itemUnits !== amountUnits && <button type="button" className={SECONDARY} onClick={() => setAmount((itemUnits / scale).toFixed(digits))}>Подставить сумму позиций</button>}
        <button type="button" className={SECONDARY} disabled={items.length >= 200} onClick={() => {
          const item = { key: 'new-' + nextItem.current++, title: '', amount: '' };
          setItems(previous => [...previous, item]);
        }}><Plus size={17} /> Добавить позицию</button>
        {expense?.items?.length > 0 && items.some(item => !item.id) && <p className="trip-hint">Новые позиции участники отметят заново. Отметки сохранённых позиций сохраняются.</p>}
      </section>}
      {expense?.receiptUrl && (
        <label className="trip-edit-inline-check">
          <input type="checkbox" checked={removeReceipt} onChange={event => setRemoveReceipt(event.target.checked)} /> Удалить прикреплённый чек
        </label>
      )}
    </Form>
  );
}

function InviteForm({ inviteMember, generateInvite, onClose, notify }) {
  const formAction = usePendingAction();
  const linkAction = usePendingAction();
  const [link, setLink] = useState('');

  async function copyLink() {
    if (!await linkAction.run(() => navigator.clipboard.writeText(link))) return;
    notify('Ссылка скопирована');
  }

  return (
    <div className="trip-edit-stack">
      <section className="trip-edit-stack" aria-label="Пригласительная ссылка">
        <p className="trip-hint">Отправьте ссылку другу. Он сможет зарегистрироваться или войти и автоматически присоединиться к поездке.</p>
        {link ? (
          <div className="trip-edit-link">
            <Field label="Ссылка-приглашение"><input readOnly value={link} onFocus={event => event.currentTarget.select()} /></Field>
            <button type="button" className={SECONDARY} disabled={linkAction.pending} onClick={copyLink} aria-label="Скопировать ссылку"><Copy size={17} /></button>
          </div>
        ) : (
          <button type="button" className={BUTTON} disabled={linkAction.pending}
            onClick={() => linkAction.run(async () => setLink(await generateInvite()))}>
            {linkAction.pending ? 'Создаём ссылку…' : 'Создать ссылку-приглашение'}
          </button>
        )}
        {link && <p className="trip-hint">Ссылка действует 7 дней.</p>}
        <ErrorMessage error={linkAction.error} />
      </section>
      <Form action={formAction} onClose={onClose} submitLabel="Добавить участника" onSubmit={values => inviteMember(values.get('email').trim())}>
        <Field label="Почта уже зарегистрированного участника"><input type="email" name="email" maxLength={254} required /></Field>
      </Form>
    </div>
  );
}

function ProfileForm({ currentUser, saveProfile, deleteProfile, logout, onClose }) {
  const action = usePendingAction();
  const accountAction = usePendingAction();
  const [confirmDelete, setConfirmDelete] = useState(false);
  return (
    <div className="trip-edit-stack">
      <Form action={action} onClose={onClose} submitLabel="Сохранить профиль" onSubmit={values => saveProfile({
        name: values.get('name').trim(),
        email: values.get('email').trim(),
        password: values.get('password') || undefined,
        currentPassword: values.get('currentPassword') || undefined,
      })}>
        <Field label="Имя"><input name="name" autoComplete="name" maxLength={120} required defaultValue={currentUser.name} /></Field>
        <Field label="Почта"><input type="email" name="email" autoComplete="email" maxLength={254} required defaultValue={currentUser.email} /></Field>
        <details className="trip-profile-password">
          <summary>Изменить пароль</summary>
          <Field label="Текущий пароль"><input type="password" name="currentPassword" autoComplete="current-password" /></Field>
          <Field label="Новый пароль"><input type="password" name="password" autoComplete="new-password" minLength={8} /></Field>
        </details>
      </Form>
      <div className="trip-edit-actions">
        <button type="button" className={SECONDARY} disabled={accountAction.pending}
          onClick={async () => { if (await accountAction.run(logout)) onClose(); }}>Выйти</button>
        <button type="button" className="trip-danger-action" disabled={accountAction.pending}
          onClick={() => setConfirmDelete(!confirmDelete)} aria-expanded={confirmDelete}>
          {confirmDelete ? 'Отменить удаление' : 'Удалить профиль'}
        </button>
      </div>
      {confirmDelete ? (
        <Form action={accountAction} onClose={onClose} submitLabel="Подтвердить удаление" onSubmit={values => deleteProfile(values.get('password'))}>
          <p className="trip-hint">Поездки, которые вы создали, тоже будут удалены.</p>
          <Field label="Текущий пароль"><input type="password" name="password" autoComplete="current-password" required /></Field>
        </Form>
      ) : <ErrorMessage error={accountAction.error} />}
    </div>
  );
}

function CoverForm({ trip, onSubmit, onClose }) {
  const action = usePendingAction();
  const existingLink = /^https?:\/\//.test(trip.coverImage || '') ? trip.coverImage : '';
  function save(values) {
    const photo = selectedPhoto(values, 'photo');
    if (photo) return onSubmit({ photo });
    if (values.has('removeCover')) return onSubmit({ coverImage: null });
    const link = values.get('coverImage').trim();
    if (link !== existingLink) return onSubmit({ coverImage: link || null });
  }
  return (
    <Form action={action} onClose={onClose} submitLabel="Сохранить обложку" onSubmit={save}>
      {trip.coverImage && <img className="trip-edit-photo-preview" src={trip.coverImage} alt="" />}
      <PhotoField />
      <Field label="Ссылка на изображение">
        <input type="url" name="coverImage" maxLength={2048} defaultValue={existingLink} placeholder="https://…" />
      </Field>
      {trip.coverImage && <label className="trip-edit-inline-check"><input type="checkbox" name="removeCover" /> Удалить обложку</label>}
    </Form>
  );
}

function ReceiptViewer({ expense }) {
  const [imageFailed, setImageFailed] = useState(false);
  return (
    <div className="trip-edit-stack">
      <p>{expense.title} · {displayMoney(expense.amount, expense.currency)}</p>
      {!imageFailed && <img className="trip-receipt-preview" src={expense.receiptUrl} alt="Прикреплённый чек" onError={() => setImageFailed(true)} />}
      <a href={expense.receiptUrl} target="_blank" rel="noopener noreferrer" className={SECONDARY}>Открыть файл чека</a>
    </div>
  );
}

export function Modals() {
  const app = useApp();
  const { modalState, setModalState, activeTrip, currentUser, destinations, isOwner, canCreateTrip } = app;
  if (!modalState.isOpen) return null;

  const close = () => setModalState({ isOpen: false, type: null, data: null });
  const { type, data } = modalState;
  let title;
  let content;

  switch (type) {
    case 'create_trip':
      if (!canCreateTrip) return null;
      title = 'Новая поездка';
      content = <TripForm onClose={close} onSubmit={app.createTrip} />;
      break;
    case 'edit_trip':
      if (!activeTrip || !isOwner) return null;
      title = 'Редактировать поездку';
      content = <TripForm trip={activeTrip} onClose={close}
        onChangeCover={() => setModalState({ type: 'change_cover', isOpen: true })}
        onSubmit={app.updateActiveTrip} />;
      break;
    case 'add_route_city':
    case 'edit_route_city':
      if (!activeTrip) return null;
      title = data?.city ? 'Редактировать город' : 'Добавить город';
      content = <RouteCityForm city={data?.city} destinations={destinations} onClose={close}
        onSubmit={values => data?.city ? app.editRouteCity(data.city.id, values) : app.addRouteCity(values)} />;
      break;
    case 'add_route_item':
    case 'edit_route_item':
      if (!activeTrip) return null;
      title = data?.item ? 'Редактировать место' : 'Добавить место';
      content = <RouteItemForm item={data?.item} cities={activeTrip.routeCities} items={activeTrip.routeItems} cityId={data?.cityId} dayNumber={data?.dayNumber}
        onClose={close} onSubmit={values => data?.item ? app.editRouteItem(data.item.id, values) : app.addRouteItem(values)} />;
      break;
    case 'create_vote':
      if (!activeTrip) return null;
      title = 'Новое голосование';
      content = <VoteForm category={data?.category} minDate={activeTrip.startDate?.slice(0, 10)} isOwner={app.isOwner} onClose={close} onSubmit={app.createVote} />;
      break;
    case 'add_expense':
    case 'edit_expense':
      if (!activeTrip) return null;
      title = type === 'add_expense' ? 'Записать расход' : 'Редактировать расход';
      content = <ExpenseForm expense={data?.expense} minDate={activeTrip.startDate?.slice(0, 10)} members={activeTrip.members || []} currentUser={currentUser} recognizeReceipt={app.recognizeReceipt} onClose={close}
        onSubmit={values => type === 'add_expense' ? app.addExpense(values) : app.updateExpense(data.expense.id, values)} />;
      break;
    case 'invite':
      if (!activeTrip || !isOwner) return null;
      title = 'Пригласить в поездку';
      content = <InviteForm inviteMember={app.inviteMember} generateInvite={app.generateInvite} onClose={close} notify={app.notify} />;
      break;
    case 'view_receipt':
      if (!data?.receiptUrl) return null;
      title = 'Чек';
      content = <ReceiptViewer expense={data} />;
      break;
    case 'change_cover':
      if (!activeTrip || !isOwner) return null;
      title = 'Обложка поездки';
      content = <CoverForm trip={activeTrip} onSubmit={app.updateCover} onClose={close} />;
      break;
    case 'profile':
      if (!currentUser) return null;
      title = 'Мой профиль';
      content = <ProfileForm currentUser={currentUser} saveProfile={app.saveProfile}
        deleteProfile={app.deleteProfile} logout={app.logout} onClose={close} />;
      break;
    default:
      return null;
  }

  return <Dialog title={title} onClose={close} key={type}>{content}</Dialog>;
}
