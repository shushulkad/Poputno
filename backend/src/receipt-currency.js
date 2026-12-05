import { currencies } from './money.js';

const aliases = [
  [String.raw`бел(?:орусск\p{L}*|\.)\s*руб\p{L}*\.?`, 'BYN'],
  [String.raw`рос(?:сийск\p{L}*|\.)\s*руб\p{L}*\.?`, 'RUB'],
  [String.raw`долл(?:ар\p{L}*|\.)\s*США`, 'USD'],
  ['RUR|₽', 'RUB'], ['€|евро', 'EUR'], [String.raw`US\$`, 'USD'],
  [String.raw`CA\$|C\$`, 'CAD'], [String.raw`AU\$|A\$`, 'AUD'],
  [String.raw`NZ\$`, 'NZD'], [String.raw`HK\$`, 'HKD'], [String.raw`SG\$|S\$`, 'SGD'],
  [String.raw`MX\$`, 'MXN'], [String.raw`R\$`, 'BRL'],
  ['E£', 'EGP'], ['£', 'GBP'], [String.raw`zł|злот\p{L}*`, 'PLN'],
  [String.raw`₴|грн\.?|грив\p{L}*`, 'UAH'], ['₸|тенге', 'KZT'], ['₺', 'TRY'],
  ['CN¥|元', 'CNY'], ['JP¥|円', 'JPY'], ['₾|лари', 'GEL'], [String.raw`֏|драм\p{L}*`, 'AMD'],
  ['₹', 'INR'], ['₩', 'KRW'], ['₪', 'ILS'], ['฿', 'THB'], ['₫', 'VND'], ['₱', 'PHP'],
];
const aliasMatchers = aliases.map(([pattern, currency]) => [new RegExp('^(?:' + pattern + ')$', 'iu'), currency]);
const ambiguous = String.raw`руб(?:л(?:ей|я)?)?\.?|р\.?|Br|kr\.?|\$|¥`;
export const currencyMarker = '(?:' + [...aliases.map(([pattern]) => pattern), ...currencies, ambiguous].join('|') + ')';
const markers = new RegExp('(?<!\\p{L})' + currencyMarker + '(?!\\p{L})', 'giu');
const currencyHeading = /^(?:валюта|currency)(?=$|[\s:=])/iu;
const rubles = /^(?:руб(?:л(?:ей|я)?)?\.?|р\.?)$/iu;
const rubleFiscalHeader = /(?:^|\s)ИНН\s*[:№]?\s*\d{10}(?:\d{2})?(?!\d)/iu;
const russianRegister = /(?:^|\s)(?:РН\s*ККТ|ФД|ФПД?)\s*[:№]?\s*\d/iu;

export function receiptCurrency(rows) {
  const countryText = rows.map(row => row.line).join('\n');
  const belarus = /(?<!\p{L})(?:Беларусь|Belarus)(?!\p{L})|(?:^|\s)УНП\s*[:№]?\s*\d{9}(?!\d)/iu.test(countryText);
  const russia = /(?<!\p{L})(?:Россия|Российская Федерация|Russia)(?!\p{L})|(?:^|\s)ФН\s*[:№]?\s*\d{16}(?!\d)/iu.test(countryText) ||
    (rubleFiscalHeader.test(countryText) && russianRegister.test(countryText));
  const rubleCurrency = belarus === russia ? null : belarus ? 'BYN' : 'RUB';
  const counts = new Map();
  const addCurrency = code => counts.set(code, (counts.get(code) ?? 0) + 1);

  for (const row of rows) {
    const heading = currencyHeading.test(row.line);
    if (row.ignored && !heading) continue;
    for (const match of row.line.matchAll(markers)) {
      const marker = match[0];
      const before = row.line.slice(0, match.index);
      const after = row.line.slice(match.index + marker.length);
      const suffix = /\d\s*$/u.test(before);
      if (!heading && !suffix && (!/^\s*\d/u.test(after) || /^\s*\d{2,4}[-–]\d{2,4}/u.test(after))) continue;
      // В испорченной метке итога один символ перед суммой может быть частью слова.
      if (row.fuzzyTotal && !suffix && /^\p{Sc}$/u.test(marker)) continue;
      // В строках вида "(2 @3.50)" OCR часто читает "@" как "€".
      if (marker === '€' && /\(\s*\d+\s*$/u.test(before)) continue;
      const code = marker.toUpperCase();
      if (currencies.has(code) && (heading || marker === code)) {
        addCurrency(code);
        continue;
      }
      const alias = aliasMatchers.find(([pattern]) => pattern.test(marker))?.[1];
      if (alias) addCurrency(alias);
      else if (rubleCurrency && (rubles.test(marker) || (belarus && /^Br$/iu.test(marker)))) addCurrency(rubleCurrency);
    }
  }
  if (!counts.size) return null;
  if (counts.size === 1) return [...counts.keys()][0];
  const sorted = [...counts.entries()].sort((a, b) => b[1] - a[1]);
  return sorted[0][1] >= 2 && sorted[0][1] > sorted[1][1] * 2 ? sorted[0][0] : null;
}

export function isCurrencyHeading(line) {
  return currencyHeading.test(line);
}
