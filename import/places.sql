-- Adds or updates the places of the standard input, written by osm_places.ml,
-- and marks as gone those that it does not contain.

\set ON_ERROR_STOP true
SET client_min_messages TO WARNING;

BEGIN;

CREATE TEMP TABLE imported (
       osm text, name text, category text,
       lon double precision, lat double precision,
       address text, opening_hours text, website text, wheelchair text,
       importance real
) ON COMMIT DROP;

\copy imported FROM PSTDIN

DO $$ BEGIN
  IF NOT EXISTS (SELECT FROM imported) THEN
    RAISE EXCEPTION 'No place to import';
  END IF;
END $$;

UPDATE imported SET address = ocsimap.nearest_address(point(lon, lat))
 WHERE address IS NULL;

UPDATE ocsimap.place SET gone = true
 WHERE NOT gone AND osm NOT IN (SELECT osm FROM imported);

INSERT INTO ocsimap.place
       (osm, name, category, lon, lat, address, opening_hours, website,
        wheelchair, importance)
SELECT osm, name, category, lon, lat, address, opening_hours,
       website, wheelchair, importance
  FROM imported
    ON CONFLICT (osm) DO UPDATE
   SET name = excluded.name, category = excluded.category,
       lon = excluded.lon, lat = excluded.lat, address = excluded.address,
       opening_hours = excluded.opening_hours, website = excluded.website,
       wheelchair = excluded.wheelchair, importance = excluded.importance,
       gone = false;

COMMIT;

ANALYZE ocsimap.place;
