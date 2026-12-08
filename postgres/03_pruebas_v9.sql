
-- ===========================================================================
-- COM32 · Proyecto integrador · Grupo 1
-- Sistema de vacunacion Delta
-- PostgreSQL / Supabase
-- Script: 03_prueba_v9.sql
-- V9 / E6: reproducir el caso T05 de Oracle.
-- ===========================================================================


-- Identificacion de la ejecucion.

SELECT CURRENT_USER AS usuario,
       TO_CHAR(CURRENT_TIMESTAMP AT TIME ZONE 'America/Bogota', 'DD/MM/YYYY HH24:MI:SS') || ' America/Bogota' AS hora_colombia;

-- Estado inicial.
-- Esperado: personal_salud_id = 3.

SELECT id, personal_salud_id, observaciones FROM delta_portabilidad.vacunacion WHERE id = 1;

-- V9: ERROR A PROPOSITO.
-- El usuario ID=7 tiene rol CIUDADANO.
-- Esperado: SQLSTATE P0001.
--
-- Ejecutar esta sentencia por separado.

/*

UPDATE delta_portabilidad.vacunacion
   SET personal_salud_id = 7
 WHERE id = 1;

*/

-- Verificacion posterior.
-- Ejecutar despues del error esperado.
-- El responsable debe conservar el valor 3.

SELECT id, personal_salud_id, observaciones FROM delta_portabilidad.vacunacion WHERE id = 1;
