-- Replaces the towns, the streets and the addresses by those of the standard
-- input: files of the Base Adresse Nationale, without their first lines.

\set ON_ERROR_STOP true
SET client_min_messages TO WARNING;

BEGIN;

CREATE TEMP TABLE ban (
       id text, id_fantoir text, numero integer, rep text, nom_voie text,
       code_postal text, code_insee text, nom_commune text,
       code_insee_ancienne_commune text, nom_ancienne_commune text,
       x text, y text, lon double precision, lat double precision,
       type_position text, alias text, nom_ld text, libelle_acheminement text,
       nom_afnor text, source_position text, source_nom_voie text,
       certification_commune text, cad_parcelles text
) ON COMMIT DROP;

\copy ban FROM PSTDIN WITH (FORMAT csv, DELIMITER ';')

DO $$ BEGIN
  IF NOT EXISTS (SELECT FROM ban) THEN
    RAISE EXCEPTION 'No address to import';
  END IF;
END $$;

-- 9999 and the like are not real numbers.
DELETE FROM ban WHERE nom_voie IS NULL OR numero NOT BETWEEN 1 AND 4999;

-- The districts of a large city are a single town.
UPDATE ban SET nom_commune = regexp_replace(nom_commune, ' \d+er? .*$', '')
 WHERE nom_commune LIKE '% Arrondissement';

TRUNCATE ocsimap.town, ocsimap.street, ocsimap.address;

INSERT INTO ocsimap.town (insee, name, lon, lat, importance)
SELECT min(code_insee), nom_commune, avg(lon), avg(lat),
       least(1, ln(count(*)) / ln(200000))
  FROM ban GROUP BY nom_commune, left(code_insee, 2);

CREATE TEMP TABLE numbered ON COMMIT DROP AS
SELECT dense_rank() OVER (ORDER BY code_postal, nom_commune, nom_voie) AS streetid,
       concat_ws(' ', numero, lower(rep)) AS number,
       nom_voie, code_postal, nom_commune, lon, lat
  FROM ban;

INSERT INTO ocsimap.street (streetid, name, postcode, town, lon, lat)
SELECT streetid, min(nom_voie), min(code_postal), min(nom_commune),
       avg(lon), avg(lat)
  FROM numbered GROUP BY streetid;

INSERT INTO ocsimap.address (streetid, number, lon, lat)
SELECT DISTINCT ON (streetid, number) streetid, number, lon, lat
  FROM numbered ORDER BY streetid, number;

COMMIT;

ANALYZE ocsimap.town, ocsimap.street, ocsimap.address;
