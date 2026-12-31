-- Accounts of the browser tests. The password of all of them is "ocsimap".
-- Replayable.

\set ON_ERROR_STOP true

BEGIN;

INSERT INTO ocsigen_start.users (firstname, lastname, main_email, password)
SELECT firstname, lastname, email,
       '$2a$06$M3DqVzCmSILBVVTv/1wnZOUJfZj/ZLksYWQ5RYw7shA7X7UkWHu0G'
FROM (VALUES ('Camille', 'Moreau', 'camille@ocsimap.test'),
             ('Nadia', 'Benali', 'nadia@ocsimap.test'))
     AS person (firstname, lastname, email)
WHERE NOT EXISTS (SELECT FROM ocsigen_start.emails e
                  WHERE e.email = person.email::citext);

INSERT INTO ocsigen_start.emails (email, userid, validated)
SELECT main_email, userid, true
FROM ocsigen_start.users
WHERE main_email LIKE '%@ocsimap.test'
ON CONFLICT (email) DO NOTHING;

COMMIT;
