/* ============================================================================
   COM32 · Proyecto integrador · Grupo 1 · Sistema de vacunacion Delta
   Script: 00_limpiar.sql · Entrega E2
   Integrantes: Altamar Yoissy · Bohorquez Marcos
   Entorno: Oracle APEX (apex.oracle.com), SQL Workshop > SQL Scripts
   Contenido: DROP de todos los objetos del proyecto, en orden inverso de dependencia
   ========================================================================== */

DROP TRIGGER trg_vacunacion_validar;
DROP TRIGGER trg_vacunacion_auditar;
DROP TRIGGER trg_vacuna_no_eliminar;

DROP PACKAGE pkg_delta;

DROP PROCEDURE pr_registrar_vacunacion;
DROP PROCEDURE pr_actualizar_stock;
DROP PROCEDURE pr_cambiar_estado_usuario;
DROP PROCEDURE pr_registrar_recordatorio;

DROP FUNCTION  fn_stock_disponible;
DROP FUNCTION  fn_total_vacunaciones_ciudadano;

DROP TABLE bitacora_vacunacion  PURGE;
DROP TABLE auditoria         PURGE;
DROP TABLE recordatorio      PURGE;
DROP TABLE vacunacion        PURGE;
DROP TABLE esquema_vacunacion PURGE;
DROP TABLE inventario_lote   PURGE;
DROP TABLE vacuna            PURGE;
DROP TABLE usuario           PURGE;