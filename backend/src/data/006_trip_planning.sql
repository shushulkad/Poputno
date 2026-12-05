BEGIN;
SELECT pg_advisory_xact_lock(hashtext('poputno:trip-planning-migration'));

CREATE TABLE IF NOT EXISTS route_cities (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 trip_id bigint NOT NULL REFERENCES trips(id) ON DELETE CASCADE,
 destination_id bigint REFERENCES destinations(id) ON DELETE RESTRICT,
 custom_city varchar(200),
 custom_country varchar(160),
 CHECK ((destination_id IS NOT NULL AND custom_city IS NULL AND custom_country IS NULL)
   OR (destination_id IS NULL AND custom_city IS NOT NULL AND btrim(custom_city) <> ''))
);
CREATE INDEX IF NOT EXISTS route_cities_trip_idx ON route_cities(trip_id, id);
CREATE INDEX IF NOT EXISTS route_cities_destination_idx ON route_cities(destination_id);

CREATE TABLE IF NOT EXISTS trip_photos (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 trip_id bigint NOT NULL REFERENCES trips(id) ON DELETE CASCADE,
 mime_type varchar(20) NOT NULL CHECK (mime_type IN ('image/jpeg', 'image/png', 'image/webp', 'image/gif')),
 content bytea NOT NULL CHECK (octet_length(content) BETWEEN 1 AND 5242880)
);
CREATE INDEX IF NOT EXISTS trip_photos_trip_idx ON trip_photos(trip_id);

DO $migration$
BEGIN
 IF NOT EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid = 'route_items'::regclass AND attname = 'city_id' AND NOT attisdropped) THEN
  ALTER TABLE route_items ADD COLUMN city_id bigint REFERENCES route_cities(id) ON DELETE SET NULL;
  INSERT INTO route_cities (trip_id, destination_id, custom_city)
   SELECT id, destination_id, custom_destination FROM trips
   WHERE destination_id IS NOT NULL OR custom_destination IS NOT NULL;
  UPDATE route_items r SET city_id = c.id FROM route_cities c WHERE c.trip_id = r.trip_id;
  UPDATE trips SET destination_id = NULL, custom_destination = NULL
   WHERE destination_id IS NOT NULL OR custom_destination IS NOT NULL;
 END IF;
 IF NOT EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid = 'trips'::regclass AND attname = 'agreed_option_id' AND NOT attisdropped) THEN
  ALTER TABLE trips ADD COLUMN agreed_option_id bigint REFERENCES poll_options(id) ON DELETE SET NULL;
  UPDATE trips t SET agreed_option_id = (
    SELECT o.id FROM poll_options o JOIN polls p ON p.id = o.poll_id
    WHERE p.trip_id = t.id AND p.category = 'dates' AND p.status = 'closed'
      AND o.start_date = t.start_date AND o.end_date = t.end_date
      AND NOT EXISTS (
        SELECT 1 FROM trip_members m JOIN users u ON u.id = m.user_id
        WHERE m.trip_id = t.id AND m.status = 'active' AND u.status = 'active'
          AND NOT EXISTS (SELECT 1 FROM votes v WHERE v.option_id = o.id AND v.user_id = m.user_id)
      )
    ORDER BY p.closed_at DESC, o.id DESC LIMIT 1
  ) WHERE t.start_date IS NOT NULL;
 END IF;
END $migration$;

CREATE INDEX IF NOT EXISTS route_items_city_idx ON route_items(city_id);
ALTER TABLE route_items ADD COLUMN IF NOT EXISTS end_time time CHECK (end_time IS NULL OR (start_time IS NOT NULL AND end_time > start_time));
ALTER TABLE route_items ADD COLUMN IF NOT EXISTS link_url varchar(2048);
ALTER TABLE route_items ADD COLUMN IF NOT EXISTS photo_id bigint REFERENCES trip_photos(id) ON DELETE SET NULL;
ALTER TABLE trips ADD COLUMN IF NOT EXISTS cover_photo_id bigint REFERENCES trip_photos(id) ON DELETE SET NULL;
ALTER TABLE poll_options ADD COLUMN IF NOT EXISTS description text;
ALTER TABLE poll_options ADD COLUMN IF NOT EXISTS link_url varchar(2048);
ALTER TABLE poll_options ADD COLUMN IF NOT EXISTS price_note varchar(120);
ALTER TABLE poll_options ADD COLUMN IF NOT EXISTS photo_id bigint REFERENCES trip_photos(id) ON DELETE SET NULL;
COMMIT;
