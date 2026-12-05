BEGIN;
SELECT pg_advisory_xact_lock(hashtext('poputno:receipt-items-migration'));
ALTER TABLE expenses ADD COLUMN IF NOT EXISTS split_mode varchar(8) NOT NULL DEFAULT 'equal'
 CHECK (split_mode IN ('equal', 'items'));
CREATE TABLE IF NOT EXISTS expense_items (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 expense_id bigint NOT NULL REFERENCES expenses(id) ON DELETE CASCADE,
 title varchar(240) NOT NULL CHECK (btrim(title) <> ''),
 amount numeric(12,2) NOT NULL CHECK (amount > 0 AND amount <> 'NaN'::numeric),
 sort_order integer NOT NULL CHECK (sort_order >= 0)
);
CREATE INDEX IF NOT EXISTS expense_items_order_idx ON expense_items(expense_id,sort_order,id);
CREATE TABLE IF NOT EXISTS expense_item_claims (
 item_id bigint NOT NULL REFERENCES expense_items(id) ON DELETE CASCADE,
 user_id bigint NOT NULL REFERENCES users(id),
 PRIMARY KEY (item_id,user_id)
);
CREATE INDEX IF NOT EXISTS expense_item_claims_user_idx ON expense_item_claims(user_id);
COMMIT;
