BEGIN;
SELECT pg_advisory_xact_lock(hashtext('poputno:expense-currencies-migration'));
DO $$
BEGIN
 IF NOT EXISTS (
  SELECT 1 FROM pg_attribute
  WHERE attrelid = 'expenses'::regclass AND attname = 'currency' AND NOT attisdropped
 ) THEN
  ALTER TABLE expenses ADD COLUMN currency varchar(3) NOT NULL DEFAULT 'BYN'
   CHECK (currency ~ '^[A-Z]{3}$');
  -- Сохраняем прежний предел целой части и допускаем разные разрядности валют.
  ALTER TABLE expenses ALTER COLUMN amount TYPE numeric(14,4);
  ALTER TABLE expense_items ALTER COLUMN amount TYPE numeric(14,4);
  ALTER TABLE expense_shares ALTER COLUMN amount TYPE numeric(14,4);
 END IF;
END $$;
COMMIT;
