export const POLL_CATEGORIES = {
  direction: 'Направление',
  accommodation: 'Проживание',
  activity: 'Активности',
  plan: 'План поездки',
  dates: 'Даты поездки',
};

const dateFormat = new Intl.DateTimeFormat('ru-RU', { day: 'numeric', month: 'long', year: 'numeric' });
const moneyFormats = new Map();
const amountFormat = new Intl.NumberFormat('ru-BY', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
const currencyNames = new Intl.DisplayNames('ru', { type: 'currency' });
export const defaultCurrency = 'BYN';
export const expenseCurrencies = [...new Set([defaultCurrency, 'RUB', 'EUR', 'USD', 'PLN', 'UAH',
  ...(Intl.supportedValuesOf?.('currency') ?? ['GBP', 'CNY', 'TRY', 'KZT', 'GEL', 'JPY'])])];

function moneyFormat(currency) {
  if (!moneyFormats.has(currency)) {
    moneyFormats.set(currency, new Intl.NumberFormat('ru-BY', { style: 'currency', currency, currencyDisplay: 'code' }));
  }
  return moneyFormats.get(currency);
}

export function currencyName(currency) {
  return currencyNames.of(currency);
}

export function currencyDigits(currency) {
  return moneyFormat(currency).resolvedOptions().maximumFractionDigits;
}

export function tripCurrencyBudgets(budget) {
  return budget.byCurrency?.length ? budget.byCurrency : [{ ...budget, currency: defaultCurrency }];
}

export function displayDate(value) {
  if (!value) return '';
  return dateFormat.format(new Date(value.slice(0, 10) + 'T12:00:00'));
}

export function dateRange(start, end) {
  return start === end ? displayDate(start) : [displayDate(start), displayDate(end)].join(' – ');
}

export function localDate() {
  const today = new Date();
  return [today.getFullYear(), today.getMonth() + 1, today.getDate()]
    .map(value => String(value).padStart(2, '0')).join('-');
}

export function displayMoney(value, currency = defaultCurrency) {
  return currency ? moneyFormat(currency).format(value) : amountFormat.format(value);
}
