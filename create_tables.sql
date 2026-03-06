-- ================================================
-- CineGest 2.0 -- Creación de tablas (Oracle)
-- ================================================

CREATE TABLE CINES (
    id_cine  NUMBER PRIMARY KEY,
    nombre   VARCHAR2(100) NOT NULL,
    ciudad   VARCHAR2(80)
);

CREATE TABLE PELICULAS (
    id_pelicula NUMBER PRIMARY KEY,
    titulo      VARCHAR2(150) NOT NULL,
    director    VARCHAR2(100),
    genero      VARCHAR2(50)
);

CREATE TABLE PROYECCIONES (
    id_proyeccion NUMBER PRIMARY KEY,
    id_cine       NUMBER REFERENCES CINES(id_cine),
    id_pelicula   NUMBER REFERENCES PELICULAS(id_pelicula),
    fecha         DATE,
    hora          VARCHAR2(5),
    recaudacion   NUMBER(10,2)
);
