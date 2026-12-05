import assert from 'node:assert/strict';
import test from 'node:test';
import { parseReceiptText } from '../src/receipt-ocr.js';

test('uses a product name from the preceding line and ignores duplicate price rows', () => {
  const result = parseReceiptText(`
КАССОВЫЙ ЧЕК
картофель печёный
квь115,00 % 1 Wt   115,00
Напиток
... 85,00 ¥ lyr.  85,00
. ....85,00 * lur,  85,00
Десерт
85,00 × 1 шт.
85,00
ИТОГО 285,00
НАЛИЧНЫЕ 300,00
СДАЧА 15,00
`);
  assert.deepEqual(result, {
    currency: null,
    amount: '285.00',
    items: [{ title: 'картофель печёный', amount: '115.00' }, { title: 'Напиток', amount: '85.00' }, { title: 'Десерт', amount: '85.00' }],
    needsReview: false,
  });
});

test('skips an orphan price row and keeps the printed receipt total', () => {
  const result = parseReceiptText(`
КАССОВЫЙ ЧЕК
... 85,00 ¥ lyr.  85,00
Картофель печёный 115,00
К ОПЛАТЕ:
200,00 руб.
`);
  assert.deepEqual(result, { currency: null, amount: '200.00', items: [{ title: 'Картофель печёный', amount: '115.00' }], needsReview: true });
});

test('leaves the total blank when only part of the receipt can be read', () => {
  assert.deepEqual(parseReceiptText('... 85,00 * lur,\nКартофель печёный 115,00'), {
    currency: null, amount: null, items: [{ title: 'Картофель печёный', amount: '115.00' }], needsReview: true,
  });
});

test('applies quantity in either order and prefers a printed line total', () => {
  const result = parseReceiptText(`
Кофе 2 x 3,00
Яблоки
12,40 × 0,250 кг
Чай 3 x 4,00 = 11,90
nToro 21,00
`);
  assert.deepEqual(result, {
    currency: null,
    amount: '21.00',
    items: [{ title: 'Кофе', amount: '6.00' }, { title: 'Яблоки', amount: '3.10' }, { title: 'Чай', amount: '11.90' }],
    needsReview: false,
  });
});

test('keeps two individually printed purchases with the same name and amount', () => {
  assert.deepEqual(parseReceiptText('Вода 85,00\nВода 85,00\nИТОГО 170,00'), {
    currency: null, amount: '170.00', items: [{ title: 'Вода', amount: '85.00' }, { title: 'Вода', amount: '85.00' }], needsReview: false,
  });
});

test('does not use a discount or tender as the receipt total', () => {
  assert.deepEqual(parseReceiptText('Кофе 6.00\nСумма скидки 1.00\nИТОГО 5.00\nНаличные 10.00\nСдача 5.00'), {
    currency: null, amount: '5.00', items: [{ title: 'Кофе', amount: '6.00' }], needsReview: true,
  });
});

test('recognizes the misread total from the screenshot and distrusts the stray pound sign', () => {
  const items = [{ title: 'Обед', amount: '625.00' }, { title: 'морс', amount: '160.00' }];
  assert.deepEqual(parseReceiptText('Обед 625,00\nморс 160,00\nHTor £ 785,00'), {
    currency: null, amount: '785.00', items, needsReview: false,
  });
  assert.deepEqual(parseReceiptText('Обед 625,00 RUB\nморс 160,00\nHTor £\n785,00'), {
    currency: 'RUB', amount: '785.00', items, needsReview: false,
  });
});

test('reads currency labels and symbols around amounts without including them in item names', () => {
  for (const [line, total, currency, amount] of [
    ['Кофе 12,70 ₽', 'ИТОГО 12,70 ₽', 'RUB', '12.70'],
    ['Кофе 1.234,50 €', 'TOTAL 1.234,50€', 'EUR', '1234.50'],
    ['Кофе £12.70', 'TOTAL £12.70', 'GBP', '12.70'],
    ['Кофе CA$1,234.56', 'TOTAL CAD 1,234.56', 'CAD', '1234.56'],
    ['Кофе 12,70 zł', 'ИТОГО 12,70', 'PLN', '12.70'],
    ['Кофе 1,201 JPY', 'TOTAL JPY 1,201', 'JPY', '1201'],
    ['Кофе 1.201 KWD', 'TOTAL KWD 1.201', 'KWD', '1.201'],
  ]) {
    assert.deepEqual(parseReceiptText(line + '\n' + total), {
      currency, amount, items: [{ title: 'Кофе', amount }], needsReview: false,
    });
  }
});

test('requires the country or currency code to resolve an ambiguous symbol', () => {
  assert.equal(parseReceiptText('Кофе 12.70 $\nTOTAL $12.70').currency, null);
  assert.equal(parseReceiptText('Кофе 12.70 $\nTOTAL $12.70 USD').currency, 'USD');
  assert.equal(parseReceiptText('Республика Беларусь\nКофе 12,70 руб.\nИТОГО 12,70 руб.').currency, 'BYN');
  assert.equal(parseReceiptText('ФН: 1234567890123456\nКофе 12,70 руб.\nИТОГО 12,70 руб.').currency, 'RUB');
  assert.equal(parseReceiptText('ИНН: 1234567890\nКофе 12,70 р.\nИТОГО, Р. 12,70\nРН ККТ: 1234567').currency, 'RUB');
  assert.equal(parseReceiptText('Валюта: CHF\nКофе 12.70\nTOTAL 12.70').currency, 'CHF');
  assert.equal(parseReceiptText('Кофе 12.70 EUR\nTOTAL 12.70 USD').currency, null);
});
