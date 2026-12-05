BEGIN;
SELECT pg_advisory_xact_lock(hashtext('poputno:route-photos-migration'));

CREATE TABLE IF NOT EXISTS route_item_photos (
 route_item_id bigint NOT NULL REFERENCES route_items(id) ON DELETE CASCADE,
 photo_id bigint NOT NULL UNIQUE REFERENCES trip_photos(id) ON DELETE CASCADE,
 PRIMARY KEY (route_item_id, photo_id)
);

INSERT INTO route_item_photos (route_item_id, photo_id)
 SELECT id, photo_id FROM route_items WHERE photo_id IS NOT NULL
 ON CONFLICT (route_item_id, photo_id) DO NOTHING;
UPDATE route_items SET photo_id = NULL WHERE photo_id IS NOT NULL;
COMMIT;
