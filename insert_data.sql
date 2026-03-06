-- ================================================
-- CineGest 2.0 -- Inserción de datos de prueba (Oracle)
-- ================================================

INSERT INTO CINES VALUES (1, 'Cine Odeon',   'Madrid');
INSERT INTO CINES VALUES (2, 'Cine Capitol', 'Barcelona');
INSERT INTO CINES VALUES (3, 'Cine Sur',     'Sevilla');  -- sin proyecciones

INSERT INTO PELICULAS VALUES (1, 'Dune: Parte 2',  'Denis Villeneuve',  'Ciencia Ficcion');
INSERT INTO PELICULAS VALUES (2, 'Oppenheimer',     'Christopher Nolan', 'Drama');
INSERT INTO PELICULAS VALUES (3, 'Interstellar',    'Christopher Nolan', 'Ciencia Ficcion');
INSERT INTO PELICULAS VALUES (4, 'El Padrino',      'Francis F. Coppola','Drama');

INSERT INTO PROYECCIONES VALUES (1, 1, 1, DATE '2023-03-15', '18:00', 3200);
INSERT INTO PROYECCIONES VALUES (2, 1, 2, DATE '2023-07-21', '20:30', 4800);
INSERT INTO PROYECCIONES VALUES (3, 2, 3, DATE '2023-11-05', '17:00', 6100);
INSERT INTO PROYECCIONES VALUES (4, 2, 4, DATE '2023-12-24', '21:00', 2500);
INSERT INTO PROYECCIONES VALUES (5, 1, 3, DATE '2024-01-10', '19:00', 5500);

COMMIT;
