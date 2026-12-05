import { execFile } from 'node:child_process';
import { mkdtemp, readdir, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { promisify } from 'node:util';
import { HttpError } from './support.js';
import { currencyDigits, decimalAmount, defaultCurrency } from './money.js';
import { currencyMarker, isCurrencyHeading, receiptCurrency } from './receipt-currency.js';

const run = promisify(execFile);
const commandOptions = { timeout: 45000, maxBuffer: 2 * 1024 * 1024, windowsHide: true };
let running = 0;
const similarLetters = { a: 'а', b: 'в', c: 'с', e: 'е', h: 'н', i: 'и', k: 'к', m: 'м', n: 'и', o: 'о', p: 'р', r: 'г', t: 'т', u: 'и', x: 'х', y: 'у', 0: 'о' };

const integerPattern = String.raw`(?:\d{1,3}(?:[ \u00a0\u202f]\d{3}){1,3}|\d{1,10})`;
const commaGrouped = String.raw`\d{1,3}(?:,\d{3}){1,3}`;
const dotGrouped = String.raw`\d{1,3}(?:\.\d{3}){1,3}`;
const quantityPattern = String.raw`\d{1,6}(?:[.,]\d{1,3})?`;
const unitPattern = String.raw`(?:шт(?:ук[аи]?)?\.?|кг|г|л|kg|pc(?:s)?\.?)`;
const priceSuffix = new RegExp('^\\s*(?:' + currencyMarker + '\\s*)?(?:[АБВГДA-E]\\s*)?[.,;|*]*$', 'iu');
const trailingCurrency = new RegExp('(?<!\\p{L})' + currencyMarker + '\\s*$', 'iu');
const numberStart = String.raw`(?<![\p{L}\d.,−-])`;
const multiply = String.raw`\s*[×xх*¥]\s*`;
const serviceLine = /^(?:(?:кассовый|товарный)\s+чек|чек\s*№|подытог|сумма\s+(?:скидки|налога|ндс|оплаты)|итого\s+(?:ндс|скидка|налог)|наличн\p{L}*|безнал\p{L}*|банковск\p{L}*|карт[аеуы]|сдача|оплат[аы]|ндс|налог\p{L}*|скидк\p{L}*|кассир|фискальн\p{L}*|терминал|инн|унп|телефон|адрес|дата|время|receipt|sub-?total|cash|card|change|tax|discount|payment|balance(?!\s+due)|gratuity|\d+%\s*grat\p{L}*|total\s+(?:tax|discount))(?=$|[^\p{L}])/iu;

function receiptAmounts(digits) {
  const fraction = '\\d{' + digits + '}';
  const amount = digits === 0
    ? '(?:' + commaGrouped + '|' + dotGrouped + '|' + integerPattern + '(?:[.,]0{1,4})?)'
    : '(?:' + commaGrouped + '\\.' + fraction + '|' + dotGrouped + ',' + fraction + '|' + integerPattern + '[.,]' + fraction + ')';
  return {
    digits,
    limit: 10n ** BigInt(10 + digits),
    tokens: new RegExp('(?<!\\d)[-−]?' + amount + '(?!\\d|[.,]\\d)', 'gu'),
    quantityFirst: new RegExp(numberStart + '(' + quantityPattern + ')\\s*(?:' + unitPattern + ')?' + multiply + '(' + amount + ')(?!\\d|[.,]\\d)', 'iu'),
    priceFirst: new RegExp(numberStart + '(' + amount + ')\\s*(?:' + currencyMarker + ')?' + multiply + '(' + quantityPattern + ')\\s*(?:' + unitPattern + ')?(?![\\p{L}\\d]|[.,]\\d)', 'iu'),
  };
}

function priceInUnits(value, { digits, limit }) {
  const parts = value.replace(/\s/gu, '').replace('−', '-').split(/[.,]/u);
  if (digits === 0 && parts.length === 2 && !(parts[0].replace('-', '').length <= 3 && parts[1].length === 3)) parts.pop();
  const units = BigInt(parts.join(''));
  return units > 0n && units < limit ? units : null;
}

function readCalculation(line, amounts) {
  const forward = line.match(amounts.quantityFirst);
  const reverse = line.match(amounts.priceFirst);
  const quantityIsFirst = forward && (!reverse || forward.index < reverse.index);
  const formula = quantityIsFirst ? forward : reverse;
  if (!formula) return null;
  const [, first, second] = formula;
  const price = priceInUnits(quantityIsFirst ? second : first, amounts);
  const [whole, fraction = ''] = (quantityIsFirst ? first : second).split(/[.,]/u);
  const thousandths = BigInt(whole + fraction.padEnd(3, '0'));
  const units = ((price ?? 0n) * thousandths + 500n) / 1000n;
  return { start: formula.index, end: formula.index + formula[0].length, units: units > 0n && units < amounts.limit ? units : null };
}

function hasValidPriceSuffix(after, tokenText, beforeToken) {
  if (priceSuffix.test(after)) return true;
  const hasDecimalOrCurrency = /[.,]\d{2}$/u.test(tokenText) || /\p{Sc}\s*$/u.test(beforeToken);
  if (!hasDecimalOrCurrency || !/^\s/u.test(after)) return false;
  const trimmed = after.trim();
  return trimmed.length <= 12 && !/\p{L}{4}/u.test(trimmed) && !/\d[.,/:−-]\d/u.test(trimmed);
}

function readReceiptLine(line, amounts) {
  const tokens = [...line.matchAll(amounts.tokens)];
  const first = tokens[0];
  const last = tokens.at(-1);
  const calculation = readCalculation(line, amounts);
  const printed = last && (!calculation || last.index >= calculation.end) &&
    hasValidPriceSuffix(line.slice(last.index + last[0].length), last[0], line.slice(0, last.index))
    ? priceInUnits(last[0], amounts) : null;
  const computed = calculation && priceSuffix.test(line.slice(calculation.end)) ? calculation.units : null;
  const prefix = first && line.slice(0, first.index).replace(trailingCurrency, '');
  const afterFirst = first && line.slice(first.index + first[0].length);
  // Точки перед ценой OCR иногда склеивает с ней в короткое «слово».
  const priceDetail = first && (/^[\d\s.·…|,:=]*$/u.test(prefix) ||
    (tokens.length > 1 && /^\p{L}{1,3}$/u.test(prefix) && /^\s*[×xх*¥%]/iu.test(afterFirst)));
  const titleEnd = priceDetail ? 0 : calculation?.start ?? (printed ? last.index : line.length);
  let label = line.slice(0, titleEnd);
  if (titleEnd < line.length) label = label.replace(trailingCurrency, '');
  label = label.trim().replace(/(?:\.{2,}|[·…=|:*]+)$/u, '').trim().replace(/\s+/gu, ' ');
  const title = /\p{L}{2}/u.test(label) ? label : '';
  const units = printed ?? computed;
  const rank = printed ? (title || tokens.length > 1 || calculation ? 3 : 2) : 1;
  return { title, units, rank, hasPrice: Boolean(last || calculation) };
}

function totalLabelRank(label) {
  if (/^(?:к оплате|сумма к оплате|amount due|balance due)(?=$|[\s.,:=…\p{Sc}])/iu.test(label)) return 3;
  if (/^(?:итого?|grand total|total)(?=$|[\s.,:=…\p{Sc}])/iu.test(label)) return 2;
  return /^(?:всего|общая сумма|сумма)(?=$|[\s.,:=…\p{Sc}])/iu.test(label) ? 1 : 0;
}

function receiptRows(source) {
  return source.split(/\r?\n|\f/u).slice(0, 3000).map(original => {
    const line = original.trim().replace(/^[ .·…|,:=]+/u, '').replace(/^\d+[.)]\s+(?=\p{L})/u, '').replace(/\t/gu, '  ');
    const label = line.replace(/\s+/gu, ' ');
    // OCR смешивает алфавиты и может прочитать «ИТОГО» как «HTor £».
    const normalized = label.replace(/[abcehikmnoprtuxy0]/giu, letter => similarLetters[letter.toLowerCase()])
      .replace(/^нтог/iu, 'итог');
    const rank = totalLabelRank(label);
    const totalRank = Math.max(rank, totalLabelRank(normalized));
    return { line, totalRank, fuzzyTotal: !rank && Boolean(totalRank),
      ignored: serviceLine.test(label) || serviceLine.test(normalized) || isCurrencyHeading(label) };
  }).filter(row => row.line);
}

export function parseReceiptText(source) {
  const rows = receiptRows(source);
  const currency = receiptCurrency(rows);
  const amounts = receiptAmounts(currencyDigits(currency ?? defaultCurrency));
  const items = [];
  let current = null;
  let total = null;
  let totalRank = 0;
  let pendingTotalRank = 0;
  let needsReview = false;

  function finishItem() {
    if (current?.units) items.push({ title: current.title.slice(0, 240), units: current.units });
    else if (current?.hasPrice) needsReview = true;
    current = null;
  }

  function recordTotal(units, rank) {
    if (rank < totalRank) return;
    total = units;
    totalRank = rank;
  }

  for (const { line, ignored, totalRank: rank } of rows) {
    if (ignored) {
      finishItem();
      pendingTotalRank = 0;
      continue;
    }

    const parsed = readReceiptLine(line, amounts);
    if (rank) {
      finishItem();
      const printedTotal = parsed.rank > 1 ? parsed.units : null;
      if (printedTotal) recordTotal(printedTotal, rank);
      pendingTotalRank = printedTotal ? 0 : rank;
      continue;
    }
    if (pendingTotalRank && !parsed.title && parsed.units && parsed.rank > 1) {
      recordTotal(parsed.units, pendingTotalRank);
      pendingTotalRank = 0;
      continue;
    }
    pendingTotalRank = 0;

    if (parsed.title) {
      finishItem();
      current = parsed;
    } else if (parsed.hasPrice && !current) {
      needsReview = true;
    } else if (parsed.hasPrice) {
      current.hasPrice = true;
      if (parsed.units && (!current.units || parsed.rank > current.rank)) {
        current.units = parsed.units;
        current.rank = parsed.rank;
      } else if (parsed.units && parsed.rank === current.rank && parsed.units !== current.units) {
        needsReview = true;
      }
    }
  }
  finishItem();
  const itemsTotal = items.reduce((sum, item) => sum + item.units, 0n);
  const amount = total ?? (!needsReview && itemsTotal > 0n && itemsTotal < amounts.limit ? itemsTotal : null);
  return {
    currency,
    amount: amount === null ? null : decimalAmount(amount, amounts.digits),
    items: items.slice(0, 200).map(({ title, units }) => ({ title, amount: decimalAmount(units, amounts.digits) })),
    needsReview: needsReview || total === null || !items.length || items.length > 200 || amount !== itemsTotal,
  };
}

async function imageText(path) {
  const { stdout } = await run('tesseract', [path, 'stdout', '-l', 'rus+eng', '--psm', '6', '-c', 'preserve_interword_spaces=1'], commandOptions);
  return stdout;
}

function receiptScore(result) {
  return (result.needsReview ? 0 : 1000) +
    (result.amount === null ? 0 : 500) +
    (result.currency === null ? 0 : 50) +
    Math.min(result.items.length, 50) * 10;
}

async function enhanceReceiptImage(inputPath, outputPath) {
  try {
    await run('magick', [
      inputPath, '-auto-orient', '-colorspace', 'Gray', '-resize', '1600x<',
      '-blur', '0x0.6', '-negate', '-lat', '40x40+5%', '-negate', outputPath,
    ], commandOptions);
    return true;
  } catch {
    return false;
  }
}

export async function recognizeReceipt(file, extension) {
  if (running >= 2) throw new HttpError(429, 'Распознавание занято. Повторите через несколько секунд.');
  running++;
  let directory;
  try {
    directory = await mkdtemp(join(tmpdir(), 'poputno-receipt-'));
    const path = join(directory, 'receipt.' + extension);
    await writeFile(path, file.buffer);
    let result;
    if (extension === 'pdf') {
      const info = await run('pdfinfo', [path], commandOptions);
      const pages = Number(info.stdout.match(/^Pages:\s+(\d+)/m)?.[1]);
      if (!pages || pages > 10) throw new HttpError(422, 'Для распознавания загрузите чек PDF до 10 страниц.');
      const extracted = await run('pdftotext', ['-layout', path, '-'], commandOptions);
      let source = extracted.stdout;
      if (!parseReceiptText(source).items.length) {
        await run('pdftoppm', ['-scale-to', '2200', '-png', path, join(directory, 'page')], commandOptions);
        source = '';
        const pages = (await readdir(directory)).filter(name => /^page-\d+\.png$/.test(name)).sort((a, b) => a.localeCompare(b, 'en', { numeric: true }));
        for (const page of pages) source += '\n' + await imageText(join(directory, page));
      }
      result = parseReceiptText(source);
    } else {
      result = parseReceiptText(await imageText(path));
      if (result.items.length < 2 || result.amount === null || result.needsReview) {
        const enhancedPath = join(directory, 'enhanced.png');
        if (await enhanceReceiptImage(path, enhancedPath)) {
          const enhancedResult = parseReceiptText(await imageText(enhancedPath));
          if (receiptScore(enhancedResult) > receiptScore(result)) result = enhancedResult;
        }
      }
    }
    if (!result.amount && !result.items.length) throw new HttpError(422, 'Не удалось прочитать чек. Загрузите более чёткое фото или заполните позиции вручную.');
    return result;
  } catch (error) {
    if (error instanceof HttpError) throw error;
    if (error.code === 'ENOENT') throw new HttpError(503, 'Распознавание недоступно. Установите Tesseract и Poppler или запустите приложение в Docker.');
    throw new HttpError(422, 'Не удалось распознать файл. Проверьте качество чека или заполните позиции вручную.');
  } finally {
    try {
      if (directory) await rm(directory, { recursive: true, force: true });
    } finally {
      running--;
    }
  }
}
