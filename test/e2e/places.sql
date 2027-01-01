-- Places of the browser tests, for a database without the data of
-- OpenStreetMap. Replayable.

\set ON_ERROR_STOP true

INSERT INTO ocsimap.place
       (osm, name, category, lon, lat, address, opening_hours, website,
        wheelchair, importance)
VALUES ('w56640163', 'Musée de Cluny', 'museum', 2.3437396, 48.8506604,
        '6 place Paul Painlevé, 75005 Paris', 'Tu-Su 09:30-18:15',
        'https://www.musee-moyenage.fr/', 'yes', 0.423),
       ('r7515426', 'Musée du Louvre', 'museum', 2.3358637, 48.8611474,
        '10 P place du Carrousel, 75001 Paris', NULL,
        'https://www.louvre.fr/', NULL, 0.588),
       ('n2575207518', 'Olympie', 'restaurant', 2.3453429, 48.8525994,
        '13 rue Xavier Privas, 75005 Paris', NULL, NULL, NULL, 0)
ON CONFLICT (osm) DO NOTHING;
