-- Accounts of the browser tests. The password of all of them is "ocsimap".
-- Louise has addresses and lists, Nadia is a moderator, and the last one has not
-- given its name yet.
-- Each project of playwright.config.js has an account that its tests change, and
-- that starts with nothing, two whose password they change, one of them with a
-- second address and a link to choose a new password, and three that they delete:
-- one with reviews, one that reports a review, and one that only has its
-- activation link, without a name or a password. The reviews, all invented, are
-- those of two museums.
-- Replayable.

\set ON_ERROR_STOP true

BEGIN;

CREATE TEMPORARY TABLE project ON COMMIT DROP AS
SELECT browser, size, browser || size || '@ocsimap.test' AS email
FROM unnest(ARRAY['chromium', 'firefox', 'webkit']) AS browser,
     unnest(ARRAY['', '-phone']) AS size;

CREATE TEMPORARY TABLE leaver ON COMMIT DROP AS
SELECT 'leaver-' || browser || size AS name,
       'leaver-' || browser || size || '@ocsimap.test' AS email
FROM project;

CREATE TEMPORARY TABLE reporter ON COMMIT DROP AS
SELECT 'reporter-' || browser || size || '@ocsimap.test' AS email
FROM project;

CREATE TEMPORARY TABLE owner ON COMMIT DROP AS
SELECT 'owner-' || browser || size || '@ocsimap.test' AS email
FROM project;

CREATE TEMPORARY TABLE newcomer ON COMMIT DROP AS
SELECT 'newcomer-' || browser || size AS key,
       'newcomer-' || browser || size || '@ocsimap.test' AS email
FROM project;

CREATE TEMPORARY TABLE forgetful ON COMMIT DROP AS
SELECT 'forgetful-' || browser || size AS key,
       'forgetful-' || browser || size || '@ocsimap.test' AS email
FROM project;

DELETE FROM ocsigen_start.users
WHERE main_email IN (SELECT email::citext FROM leaver
                     UNION SELECT email::citext FROM reporter
                     UNION SELECT email::citext FROM owner
                     UNION SELECT email::citext FROM newcomer
                     UNION SELECT email::citext FROM forgetful
                     UNION SELECT ('second-' || email)::citext FROM forgetful);

INSERT INTO ocsigen_start.users (firstname, lastname, main_email, password)
SELECT firstname, lastname, email,
       '$2a$06$M3DqVzCmSILBVVTv/1wnZOUJfZj/ZLksYWQ5RYw7shA7X7UkWHu0G'
FROM (VALUES ('Louise', 'Garnier', 'louise@ocsimap.test'),
             ('Nadia', 'Benali', 'nadia@ocsimap.test'),
             ('', '', 'new@ocsimap.test')
      UNION SELECT 'Sacha', 'Petit', email FROM project
      UNION SELECT 'Alix', name, email FROM leaver
      UNION SELECT 'Camille', 'Morel', email FROM reporter
      UNION SELECT 'Noa', 'Roy', email FROM owner
      UNION SELECT 'Dominique', 'Leroy', email FROM forgetful)
     AS person (firstname, lastname, email)
WHERE NOT EXISTS (SELECT FROM ocsigen_start.emails e
                  WHERE e.email = person.email::citext);

INSERT INTO ocsigen_start.users (firstname, lastname, main_email)
SELECT '', '', email FROM newcomer;

INSERT INTO ocsigen_start.activation
       (activationkey, userid, email, autoconnect, action, data)
SELECT key, userid, email, true, action, ''
FROM (SELECT *, 'activation' AS action FROM newcomer
      UNION SELECT *, 'passwordreset' FROM forgetful) AS link
     JOIN ocsigen_start.users ON main_email = email::citext;

INSERT INTO ocsigen_start.emails (email, userid, validated)
SELECT main_email, userid, true
FROM ocsigen_start.users
WHERE main_email LIKE '%@ocsimap.test'
ON CONFLICT (email) DO NOTHING;

INSERT INTO ocsigen_start.emails (email, userid, validated)
SELECT 'second-' || email, userid, true
FROM forgetful JOIN ocsigen_start.users ON main_email = email::citext;

INSERT INTO ocsigen_start.user_groups (userid, groupid)
SELECT userid, groupid
FROM ocsigen_start.users, ocsigen_start.groups
WHERE main_email = 'nadia@ocsimap.test' AND name = 'admin'
EXCEPT SELECT userid, groupid FROM ocsigen_start.user_groups;

INSERT INTO ocsimap.user_address (userid, kind, address, lon, lat)
SELECT userid, kind, address, lon, lat
FROM ocsigen_start.users,
     (VALUES ('home', '24 rue du Sommerard, 75005 Paris', 2.34498, 48.85021),
             ('work', '10 rue de Rivoli, 75004 Paris', 2.35877, 48.85559))
     AS anchor (kind, address, lon, lat)
WHERE main_email = 'louise@ocsimap.test'
   OR main_email IN (SELECT email::citext FROM leaver)
ON CONFLICT (userid, kind) DO NOTHING;

INSERT INTO ocsimap.list (userid, name, symbol, tint)
SELECT userid, name, symbol, tint
FROM ocsigen_start.users,
     (VALUES ('Favoris', 'heart', 'pink'), ('À visiter', 'flag', 'orange'))
     AS list (name, symbol, tint)
WHERE main_email = 'louise@ocsimap.test'
   OR main_email IN (SELECT email::citext FROM leaver)
ON CONFLICT (userid, name) DO NOTHING;

CREATE TEMPORARY TABLE tester ON COMMIT DROP AS
SELECT userid FROM ocsigen_start.users JOIN project ON main_email = email;

DELETE FROM ocsimap.review WHERE userid IN (SELECT userid FROM tester);
DELETE FROM ocsimap.list WHERE userid IN (SELECT userid FROM tester);
DELETE FROM ocsimap.point_name WHERE userid IN (SELECT userid FROM tester);
DELETE FROM ocsimap.user_address WHERE userid IN (SELECT userid FROM tester);
DELETE FROM ocsimap.preferences WHERE userid IN (SELECT userid FROM tester);

-- A test changes the language of Nadia.
UPDATE ocsigen_start.users SET language = NULL
WHERE main_email = 'nadia@ocsimap.test';

CREATE TEMPORARY TABLE review ON COMMIT DROP AS
SELECT 'visitor-' || n || '@ocsimap.test' AS email, *
FROM (VALUES
  (1, 'Inès', 'Faure', 1, 5,
   'La salle de la Dame à la licorne vaut la visite à elle seule. Allez-y à l’ouverture, nous étions presque seuls.'),
  (2, 'Tom', 'Keller', 15, 4,
   'Très beau parcours depuis la rénovation, et les thermes romains sont impressionnants. Compter deux heures.'),
  (3, 'Élodie', 'Marchand', 40, 5, NULL),
  (4, 'Karim', 'Haddad', 70, 3, 'Beaucoup de monde le dimanche.'),
  (5, 'Jeanne', 'Roux', 100, 4, 'Le jardin est agréable pour finir la visite.'),
  (6, 'Paul', 'Nguyen', 130, 5, NULL),
  (7, 'Maya', 'Lopez', 200, 4, 'Parfait avec des enfants.'),
  (8, 'Hugo', 'Blanc', 260, 5, NULL),
  (9, 'Aïcha', 'Diallo', 300, 5, 'Les vitraux !'),
  (10, 'Léo', 'Martin', 340, 4, NULL),
  (11, 'Clara', 'Fontaine', 400, 2, 'Une partie des salles était fermée.'),
  (12, 'Yann', 'Le Goff', 800, 5, 'J’y retournerai.'))
  AS review (n, firstname, lastname, days, rating, text);

INSERT INTO ocsigen_start.users (firstname, lastname, main_email)
SELECT firstname, lastname, email FROM review
WHERE email NOT IN (SELECT main_email FROM ocsigen_start.users
                    WHERE main_email IS NOT NULL);

DELETE FROM ocsimap.review WHERE osm = 'w56640163';
INSERT INTO ocsimap.review (userid, osm, rating, text, date)
SELECT userid, 'w56640163', rating, text, now() - days * interval '1 day'
FROM review JOIN ocsigen_start.users ON main_email = email;

DELETE FROM ocsimap.review WHERE osm = 'n11259580512';
INSERT INTO ocsimap.review (userid, osm, rating, text)
SELECT userid, 'n11259580512', 4, 'De la part de ' || email
FROM leaver JOIN ocsigen_start.users ON main_email = email::citext;

COMMIT;
