export const defaultCurrency = 'BYN';
export const currencies = new Set(Intl.supportedValuesOf('currency'));
const precisions = new Map();

export function currencyDigits(currency) {
  if (!precisions.has(currency)) {
    const format = new Intl.NumberFormat('ru-BY', { style: 'currency', currency });
    precisions.set(currency, format.resolvedOptions().maximumFractionDigits);
  }
  return precisions.get(currency);
}

export function asMinorUnits(value, digits) {
  const [whole, fraction = ''] = value.split('.');
  return BigInt(whole + fraction.slice(0, digits).padEnd(digits, '0'));
}

export function decimalAmount(units, digits) {
  const scale = 10n ** BigInt(digits);
  if (digits === 0) return String(units);
  return (units / scale) + '.' + String(units % scale).padStart(digits, '0');
}

export function asMoney(units, digits) {
  return Number(units) / 10 ** digits;
}
