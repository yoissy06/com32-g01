
-- ===========================================================================
-- COM32 · Proyecto integrador · Grupo 1
-- Sistema de vacunacion Delta
-- PostgreSQL / Supabase
-- Script: 01_esquema_datos.sql
-- Esquema reducido para la prueba de portabilidad V9.
-- ===========================================================================

CREATE SCHEMA delta_portabilidad;


-- Tabla de usuarios.

CREATE TABLE delta_portabilidad.usuario (
  id INTEGER PRIMARY KEY,
  rol VARCHAR(15) NOT NULL,
  
  CONSTRAINT ck_usuario_rol
    CHECK (rol IN ('ADMINISTRADOR', 'PERSONAL_SALUD', 'CIUDADANO'))
);


-- Tabla de vacunaciones.
-- Se conservan las columnas necesarias para V9.

CREATE TABLE delta_portabilidad.vacunacion (
  id INTEGER PRIMARY KEY,
  ciudadano_id INTEGER NOT NULL,
  personal_salud_id INTEGER NOT NULL,
  observaciones VARCHAR(300),

  CONSTRAINT fk_vacunacion_ciudadano
    FOREIGN KEY (ciudadano_id)
    REFERENCES delta_portabilidad.usuario(id),

  CONSTRAINT fk_vacunacion_personal
    FOREIGN KEY (personal_salud_id)
    REFERENCES delta_portabilidad.usuario(id)
);


-- Datos de prueba equivalentes a 02_datos.sql.

INSERT INTO delta_portabilidad.usuario (id, rol)
    VALUES (3, 'PERSONAL_SALUD'), (7, 'CIUDADANO');


INSERT INTO delta_portabilidad.vacunacion ( id, ciudadano_id, personal_salud_id, observaciones)
    VALUES ( 1, 7, 3, NULL);


-- Verificacion inicial.

SELECT * FROM delta_portabilidad.usuario ORDER BY id;

SELECT * FROM delta_portabilidad.vacunacion ORDER BY id;

-- Habilitar seguridad a nivel de fila.

ALTER TABLE delta_portabilidad.usuario
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE delta_portabilidad.vacunacion
  ENABLE ROW LEVEL SECURITY;
