-- Accounts of the browser tests. The password of all of them is "ocsimap".
-- The first one has a home and a work, and the last one has not given its name
-- yet. Replayable.

\set ON_ERROR_STOP true

BEGIN;

INSERT INTO ocsigen_start.users (firstname, lastname, main_email, password)
SELECT firstname, lastname, email,
       '$2a$06$M3DqVzCmSILBVVTv/1wnZOUJfZj/ZLksYWQ5RYw7shA7X7UkWHu0G'
FROM (VALUES ('Camille', 'Moreau', 'camille@ocsimap.test'),
             ('Nadia', 'Benali', 'nadia@ocsimap.test'),
             ('', '', 'new@ocsimap.test'))
     AS person (firstname, lastname, email)
WHERE NOT EXISTS (SELECT FROM ocsigen_start.emails e
                  WHERE e.email = person.email::citext);

INSERT INTO ocsigen_start.emails (email, userid, validated)
SELECT main_email, userid, true
FROM ocsigen_start.users
WHERE main_email LIKE '%@ocsimap.test'
ON CONFLICT (email) DO NOTHING;

INSERT INTO ocsimap.user_address (userid, kind, address, lon, lat)
SELECT userid, kind, address, lon, lat
FROM ocsigen_start.users,
     (VALUES ('home', '24 rue du Sommerard, 75005 Paris', 2.34498, 48.85021),
             ('work', '10 rue de Rivoli, 75004 Paris', 2.35877, 48.85559))
     AS anchor (kind, address, lon, lat)
WHERE main_email = 'camille@ocsimap.test'
ON CONFLICT (userid, kind) DO NOTHING;

COMMIT;
