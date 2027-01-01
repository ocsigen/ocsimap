-- The tables of the ocsimap application. The tables of Ocsigen
-- Start are in ocsigen_start.sql.
--
-- `make db-update` applies ocsigen_start.sql, then this file. Keep this
-- file replayable, so that the same command creates the schema of a new
-- database and brings an existing one up to date: guard every statement
-- (CREATE TABLE IF NOT EXISTS, ALTER TABLE ... ADD COLUMN IF NOT EXISTS,
-- CREATE INDEX IF NOT EXISTS, CREATE OR REPLACE FUNCTION, DROP TRIGGER IF
-- EXISTS before CREATE TRIGGER, a DO block for a data migration) and append
-- the changes at the end instead of rewriting earlier statements, since
-- existing databases have already run them. The same goes for the columns
-- you add to the tables of Ocsigen Start, for example:
--
--   ALTER TABLE ocsigen_start.users ADD COLUMN IF NOT EXISTS birthday date;

\set ON_ERROR_STOP true
SET client_min_messages TO WARNING;

BEGIN;

CREATE EXTENSION IF NOT EXISTS btree_gist SCHEMA public;
CREATE EXTENSION IF NOT EXISTS pg_trgm SCHEMA public;
CREATE EXTENSION IF NOT EXISTS unaccent SCHEMA public;

CREATE SCHEMA IF NOT EXISTS ocsimap;

-- What a search compares: words without case, accents or punctuation.
CREATE OR REPLACE FUNCTION ocsimap.search_key(text) RETURNS text
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE AS $$
  SELECT trim(regexp_replace(
    lower(public.unaccent('public.unaccent'::regdictionary, $1)),
    '[^a-z0-9]+', ' ', 'g'))
$$;

-- The words of what a search finds
CREATE OR REPLACE FUNCTION ocsimap.words(text) RETURNS tsvector
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE AS $$
  SELECT to_tsvector('pg_catalog.simple'::regconfig, ocsimap.search_key($1))
$$;

-- Each word of the query must start one of them. NULL, which nothing matches,
-- if the query has no word.
CREATE OR REPLACE FUNCTION ocsimap.starts_of_words(query text) RETURNS tsquery
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE AS $$
  SELECT to_tsquery('pg_catalog.simple'::regconfig,
                    string_agg(word || ':*', ' & '))
    FROM regexp_split_to_table(ocsimap.search_key(query), ' ') word
   WHERE word <> ''
$$;

-- "28 rue du Sommerard, 75005 Paris"
CREATE OR REPLACE FUNCTION ocsimap.address_text
       (number text, street text, postcode text, town text) RETURNS text
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE AS $$
  SELECT number || ' ' || lower(left(street, 1)) || substr(street, 2)
         || ', ' || postcode || ' ' || town
$$;

-- The places and the addresses are filled by import/. A place that is not in
-- OpenStreetMap any more is gone, but stays with its reviews.
CREATE TABLE IF NOT EXISTS ocsimap.place (
       osm text PRIMARY KEY, -- n, w or r, then the identifier
       name text NOT NULL,
       category text NOT NULL,
       lon double precision NOT NULL,
       lat double precision NOT NULL,
       address text, -- NULL if there is none near
       opening_hours text,
       website text,
       wheelchair text,
       importance real NOT NULL, -- from 0 to 1
       gone boolean NOT NULL DEFAULT false,
       key text NOT NULL GENERATED ALWAYS AS (ocsimap.search_key(name)) STORED,
       words tsvector NOT NULL GENERATED ALWAYS AS -- with the town
         (ocsimap.words(name || ' ' || split_part(coalesce(address, ''), ', ', 2)))
         STORED,
       position point NOT NULL GENERATED ALWAYS AS (point(lon, lat)) STORED
);

CREATE INDEX IF NOT EXISTS place_words ON ocsimap.place USING gin (words);
CREATE INDEX IF NOT EXISTS place_key
       ON ocsimap.place USING gin (key public.gin_trgm_ops);
CREATE INDEX IF NOT EXISTS place_position
       ON ocsimap.place USING gist (category, position);

CREATE TABLE IF NOT EXISTS ocsimap.town (
       insee text PRIMARY KEY,
       name text NOT NULL,
       lon double precision NOT NULL,
       lat double precision NOT NULL,
       importance real NOT NULL,
       key text NOT NULL GENERATED ALWAYS AS (ocsimap.search_key(name)) STORED,
       words tsvector NOT NULL GENERATED ALWAYS AS (ocsimap.words(name)) STORED
);

CREATE TABLE IF NOT EXISTS ocsimap.street (
       streetid integer PRIMARY KEY,
       name text NOT NULL,
       postcode text NOT NULL,
       town text NOT NULL,
       lon double precision NOT NULL,
       lat double precision NOT NULL,
       key text NOT NULL GENERATED ALWAYS AS (ocsimap.search_key(name)) STORED,
       words tsvector NOT NULL GENERATED ALWAYS AS
         (ocsimap.words(name || ' ' || postcode || ' ' || town)) STORED
);

CREATE INDEX IF NOT EXISTS street_words ON ocsimap.street USING gin (words);
CREATE INDEX IF NOT EXISTS street_key
       ON ocsimap.street USING gin (key public.gin_trgm_ops);

CREATE TABLE IF NOT EXISTS ocsimap.address (
       streetid integer NOT NULL REFERENCES ocsimap.street ON DELETE CASCADE,
       number text NOT NULL, -- "28 bis"
       lon double precision NOT NULL,
       lat double precision NOT NULL,
       position point NOT NULL GENERATED ALWAYS AS (point(lon, lat)) STORED,
       PRIMARY KEY (streetid, number)
);

CREATE INDEX IF NOT EXISTS address_position
       ON ocsimap.address USING gist (position);

-- The home and the work of the users, which only they can see.
CREATE TABLE IF NOT EXISTS ocsimap.user_address (
       userid bigint NOT NULL REFERENCES ocsigen_start.users ON DELETE CASCADE,
       kind text NOT NULL CHECK (kind IN ('home', 'work')),
       address text NOT NULL,
       lon double precision NOT NULL,
       lat double precision NOT NULL,
       PRIMARY KEY (userid, kind)
);

-- What the users prefer, null if they have not chosen
CREATE TABLE IF NOT EXISTS ocsimap.preferences (
       userid bigint PRIMARY KEY REFERENCES ocsigen_start.users ON DELETE CASCADE,
       theme text,
       mode text
);

-- A review by person and by place
CREATE TABLE IF NOT EXISTS ocsimap.review (
       reviewid bigserial PRIMARY KEY,
       userid bigint NOT NULL REFERENCES ocsigen_start.users ON DELETE CASCADE,
       osm text NOT NULL REFERENCES ocsimap.place,
       rating integer NOT NULL CHECK (rating BETWEEN 1 AND 5),
       text text,
       date timestamptz NOT NULL DEFAULT now(),
       UNIQUE (osm, userid)
);

CREATE INDEX IF NOT EXISTS review_userid ON ocsimap.review (userid, date);

-- The files are in the directory of the photos
CREATE TABLE IF NOT EXISTS ocsimap.review_photo (
       photoid bigserial PRIMARY KEY,
       reviewid bigint NOT NULL REFERENCES ocsimap.review ON DELETE CASCADE,
       file text NOT NULL UNIQUE
);

CREATE INDEX IF NOT EXISTS review_photo_reviewid
       ON ocsimap.review_photo (reviewid);

-- The reviews that visitors ask a moderator to read
CREATE TABLE IF NOT EXISTS ocsimap.review_report (
       reportid bigserial PRIMARY KEY,
       reviewid bigint NOT NULL REFERENCES ocsimap.review ON DELETE CASCADE,
       userid bigint NOT NULL REFERENCES ocsigen_start.users ON DELETE CASCADE,
       reason text NOT NULL,
       date timestamptz NOT NULL DEFAULT now(),
       UNIQUE (reviewid, userid)
);

CREATE INDEX IF NOT EXISTS review_report_userid
       ON ocsimap.review_report (userid, date);

-- The moderators
INSERT INTO ocsigen_start.groups (name, description)
VALUES ('admin', 'Decide what becomes of the reported reviews')
ON CONFLICT (name) DO NOTHING;

-- These two functions are not STRICT: PostgreSQL can then put their bodies in
-- the queries, which makes searches several times faster.

-- In metres, for places of the same region
CREATE OR REPLACE FUNCTION ocsimap.distance(a point, b point)
RETURNS double precision
LANGUAGE sql IMMUTABLE PARALLEL SAFE AS $$
  SELECT 111320 * sqrt((a[1] - b[1]) ^ 2
                       + (cos(radians(a[1])) * (a[0] - b[0])) ^ 2)
$$;

-- Higher for what the user probably looks for: a name like the query, a
-- well-known place, not too far.
CREATE OR REPLACE FUNCTION ocsimap.search_score
       (query text, key text, importance real, distance double precision)
RETURNS double precision
LANGUAGE sql IMMUTABLE PARALLEL SAFE AS $$
  SELECT CASE WHEN key = query THEN 1
              WHEN key LIKE query || '%' THEN 0.7
              WHEN key LIKE '% ' || query || '%' THEN 0.5
              ELSE 0.4 * public.word_similarity(query, key)
         END
         + 0.6 * importance - 0.05 * ln(1 + distance / 1000)
$$;

-- The nearest address, or NULL if it is 200 metres away or more. The index
-- compares degrees: it only finds the candidates.
CREATE OR REPLACE FUNCTION ocsimap.nearest_address(place point) RETURNS text
LANGUAGE sql STABLE PARALLEL SAFE AS $$
  SELECT ocsimap.address_text(a.number, s.name, s.postcode, s.town)
    FROM (SELECT streetid, number, position FROM ocsimap.address
           ORDER BY position <-> place LIMIT 10) a
    JOIN ocsimap.street s USING (streetid)
   WHERE ocsimap.distance(a.position, place) < 200
   ORDER BY ocsimap.distance(a.position, place) LIMIT 1
$$;

-- The lists of the users: places, and points of the map
CREATE TABLE IF NOT EXISTS ocsimap.list (
       listid bigserial PRIMARY KEY,
       userid bigint NOT NULL REFERENCES ocsigen_start.users ON DELETE CASCADE,
       name text NOT NULL,
       symbol text NOT NULL,
       tint text NOT NULL,
       UNIQUE (userid, name)
);

CREATE TABLE IF NOT EXISTS ocsimap.list_item (
       listid bigint NOT NULL REFERENCES ocsimap.list ON DELETE CASCADE,
       osm text NOT NULL REFERENCES ocsimap.place,
       date timestamptz NOT NULL DEFAULT now(),
       PRIMARY KEY (listid, osm)
);

CREATE TABLE IF NOT EXISTS ocsimap.list_point (
       listid bigint NOT NULL REFERENCES ocsimap.list ON DELETE CASCADE,
       lon double precision NOT NULL,
       lat double precision NOT NULL,
       date timestamptz NOT NULL DEFAULT now(),
       PRIMARY KEY (listid, lon, lat)
);

-- The names that the users give to points of the map, only for themselves. They
-- stay when the point moves to another list.
CREATE TABLE IF NOT EXISTS ocsimap.point_name (
       userid bigint NOT NULL REFERENCES ocsigen_start.users ON DELETE CASCADE,
       lon double precision NOT NULL,
       lat double precision NOT NULL,
       name text NOT NULL,
       PRIMARY KEY (userid, lon, lat)
);

-- All that the application knows of its users, for those who want their data
CREATE OR REPLACE VIEW ocsimap.user_data AS
SELECT userid,
       jsonb_pretty(jsonb_build_object(
         'first_name', firstname,
         'last_name', lastname,
         'picture', avatar,
         'language', language,
         'emails',
           ARRAY(SELECT email
                 FROM ocsigen_start.emails
                 WHERE emails.userid = users.userid
                 ORDER BY email),
         'preferences',
           (SELECT jsonb_build_object('theme', theme, 'travel_mode', mode)
            FROM ocsimap.preferences
            WHERE preferences.userid = users.userid),
         'addresses',
           ARRAY(SELECT jsonb_build_object(
                          'kind', kind, 'address', address,
                          'longitude', lon, 'latitude', lat)
                 FROM ocsimap.user_address
                 WHERE user_address.userid = users.userid
                 ORDER BY kind),
         'lists',
           ARRAY(SELECT jsonb_build_object(
                          'name', list.name, 'symbol', symbol, 'colour', tint,
                          'places',
                            ARRAY(SELECT jsonb_build_object(
                                           'openstreetmap', osm,
                                           'name', place.name)
                                  FROM ocsimap.list_item
                                  JOIN ocsimap.place USING (osm)
                                  WHERE list_item.listid = list.listid
                                  ORDER BY list_item.date),
                          'points',
                            ARRAY(SELECT jsonb_build_object(
                                           'longitude', lon, 'latitude', lat)
                                  FROM ocsimap.list_point
                                  WHERE list_point.listid = list.listid
                                  ORDER BY list_point.date))
                 FROM ocsimap.list
                 WHERE list.userid = users.userid
                 ORDER BY listid),
         'named_points',
           ARRAY(SELECT jsonb_build_object(
                          'name', name, 'longitude', lon, 'latitude', lat)
                 FROM ocsimap.point_name
                 WHERE point_name.userid = users.userid
                 ORDER BY name),
         'reviews',
           ARRAY(SELECT jsonb_build_object(
                          'openstreetmap', osm, 'name', place.name,
                          'rating', rating, 'text', text, 'date', review.date,
                          'photos',
                            ARRAY(SELECT 'photos/' || file
                                  FROM ocsimap.review_photo
                                  WHERE review_photo.reviewid = review.reviewid
                                  ORDER BY photoid))
                 FROM ocsimap.review
                 JOIN ocsimap.place USING (osm)
                 WHERE review.userid = users.userid
                 ORDER BY review.date),
         'reports',
           ARRAY(SELECT jsonb_build_object(
                          'openstreetmap', osm, 'name', place.name,
                          'reason', reason, 'date', review_report.date)
                 FROM ocsimap.review_report
                 JOIN ocsimap.review USING (reviewid)
                 JOIN ocsimap.place USING (osm)
                 WHERE review_report.userid = users.userid
                 ORDER BY review_report.date))) AS data
FROM ocsigen_start.users;

-- A report stays when its author leaves: a moderator must still read the review.
ALTER TABLE ocsimap.review_report
      ALTER COLUMN userid DROP NOT NULL,
      DROP CONSTRAINT IF EXISTS review_report_userid_fkey,
      ADD CONSTRAINT review_report_userid_fkey
          FOREIGN KEY (userid) REFERENCES ocsigen_start.users ON DELETE SET NULL;

COMMIT;
