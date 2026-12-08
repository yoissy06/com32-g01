
/* ============================================================================
   COM32 · Proyecto integrador · Grupo 1 · Sistema de vacunacion Delta
   Script: 09_disparadores.sql · Entrega final
   Integrantes: Altamar Yoissy · Bohorquez Marcos
   Entorno: Oracle APEX (apex.oracle.com), SQL Workshop > SQL Scripts
   Contenido: Disparadores de validacion, mantenimiento y auditoria.
   ========================================================================== */

SET SERVEROUTPUT ON;


-- ===========================================================================
-- D1 · TABLA DE BITACORA
-- Registra las operaciones INSERT, UPDATE y DELETE sobre vacunacion.
-- Conserva la clave del registro, los datos anteriores y posteriores,
-- el usuario que realiza la operacion y la fecha con zona horaria.
-- Resultado esperado inicial: 0 registros.
-- ===========================================================================

CREATE TABLE bitacora_vacunacion (
  id              NUMBER GENERATED ALWAYS AS IDENTITY
                  CONSTRAINT pk_bitacora_vacunacion PRIMARY KEY,

  operacion       VARCHAR2(10) NOT NULL
                  CONSTRAINT ck_bitacora_operacion
                  CHECK (operacion IN ('INSERT', 'UPDATE', 'DELETE')),

  clave           NUMBER(6) NOT NULL,

  datos_antes     CLOB,

  datos_despues   CLOB,

  usuario         VARCHAR2(255) NOT NULL,

  fecha_accion    TIMESTAMP WITH TIME ZONE
                  DEFAULT (SYSTIMESTAMP AT TIME ZONE 'America/Bogota')
                  NOT NULL
);



-- ===========================================================================
-- D2 Y D3 · DISPARADOR BEFORE DE VALIDACION Y MANTENIMIENTO
-- Nombre: trg_vacunacion_validar
-- Tabla: vacunacion.
-- Evento: INSERT OR UPDATE.
-- Nivel: por fila.
--
-- R04 y R07: el responsable de una vacunacion debe existir
--            y tener rol PERSONAL_SALUD.
--
-- Mantenimiento:
--   Normaliza los espacios en las observaciones.
--
-- Reutiliza pkg_delta.responsable_valido de 08_paquete.sql.
--
-- Resultado esperado con 02_datos.sql:
--   Personal ID=3: operacion permitida.
--   Ciudadano ID=7 como responsable: ORA-20030.
--   Observacion '  Control   de rutina  ': 'Control de rutina'.
-- ===========================================================================

CREATE OR REPLACE TRIGGER trg_vacunacion_validar
  BEFORE INSERT OR UPDATE ON vacunacion
  FOR EACH ROW

BEGIN


  :NEW.observaciones :=
    REGEXP_REPLACE(TRIM(:NEW.observaciones), '\s+', ' ');



  IF pkg_delta.responsable_valido(:NEW.personal_salud_id) = 'NO' THEN

    RAISE_APPLICATION_ERROR(
      -20030,
      'El usuario ID=' || :NEW.personal_salud_id ||
      ' no existe o no tiene rol PERSONAL_SALUD.'
    );

  END IF;

END trg_vacunacion_validar;
/



-- ===========================================================================
-- D4 · DISPARADOR AFTER DE AUDITORIA
-- Nombre: trg_vacunacion_auditar
-- Tabla: vacunacion.
-- Evento: INSERT OR UPDATE OR DELETE.
-- Nivel: por fila.
--
-- Regla: conservar la trazabilidad de las modificaciones
--        realizadas sobre los registros de vacunacion.
--
-- Tabla destino: bitacora_vacunacion.
--
-- Resultado esperado:
--   INSERT: datos_antes NULL y datos_despues con valores de :NEW.
--   UPDATE: datos_antes con :OLD y datos_despues con :NEW.
--   DELETE: datos_antes con :OLD y datos_despues NULL.
--
-- Se genera un registro de bitacora por cada fila afectada.
-- ===========================================================================

CREATE OR REPLACE TRIGGER trg_vacunacion_auditar
  AFTER INSERT OR UPDATE OR DELETE ON vacunacion
  FOR EACH ROW

DECLARE

  v_operacion bitacora_vacunacion.operacion%TYPE;

BEGIN


  IF INSERTING THEN

    v_operacion := 'INSERT';

  ELSIF UPDATING THEN

    v_operacion := 'UPDATE';

  ELSIF DELETING THEN

    v_operacion := 'DELETE';

  END IF;


  INSERT INTO bitacora_vacunacion (
    operacion,
    clave,
    datos_antes,
    datos_despues,
    usuario
  )
  VALUES (
    v_operacion,

    NVL(:NEW.id, :OLD.id),

    CASE
      WHEN v_operacion <> 'INSERT' THEN

        JSON_OBJECT(
          'id'                  VALUE :OLD.id,
          'ciudadano_id'        VALUE :OLD.ciudadano_id,
          'personal_salud_id'   VALUE :OLD.personal_salud_id,
          'vacuna_id'           VALUE :OLD.vacuna_id,
          'numero_lote'         VALUE :OLD.numero_lote,
          'fecha_aplicacion'    VALUE TO_CHAR(
            :OLD.fecha_aplicacion, 'YYYY-MM-DD HH24:MI:SS'
          ),
          'dosis'               VALUE :OLD.dosis,
          'observaciones'       VALUE :OLD.observaciones,
          'reacciones_adversas' VALUE :OLD.reacciones_adversas
          RETURNING CLOB
        )

    END,

    CASE
      WHEN v_operacion <> 'DELETE' THEN

        JSON_OBJECT(
          'id'                  VALUE :NEW.id,
          'ciudadano_id'        VALUE :NEW.ciudadano_id,
          'personal_salud_id'   VALUE :NEW.personal_salud_id,
          'vacuna_id'           VALUE :NEW.vacuna_id,
          'numero_lote'         VALUE :NEW.numero_lote,
          'fecha_aplicacion'    VALUE TO_CHAR(
            :NEW.fecha_aplicacion, 'YYYY-MM-DD HH24:MI:SS'
          ),
          'dosis'               VALUE :NEW.dosis,
          'observaciones'       VALUE :NEW.observaciones,
          'reacciones_adversas' VALUE :NEW.reacciones_adversas
          RETURNING CLOB
        )

    END,

    COALESCE(
      SYS_CONTEXT('APEX$SESSION', 'APP_USER'),
      USER
    )

  );

END trg_vacunacion_auditar;
/



-- ===========================================================================
-- DISPARADOR BEFORE DE PROTECCION DE VACUNAS
-- Nombre: trg_vacuna_no_eliminar
-- Tabla: vacuna.
-- Evento: DELETE.
-- Nivel: por fila.
--
-- R03: las vacunas no pueden eliminarse fisicamente;
--      solo se permite cambiar su estado a INACTIVA.
--
-- Resultado esperado con 02_datos.sql:
--   DELETE de vacuna ID=1: ORA-20031.
--   Se conservan las 15 vacunas originales.
-- ===========================================================================

CREATE OR REPLACE TRIGGER trg_vacuna_no_eliminar
  BEFORE DELETE ON vacuna
  FOR EACH ROW

BEGIN

  RAISE_APPLICATION_ERROR(-20031, 'No se permite eliminar la vacuna ID=' || :OLD.id 
      || '. Debe cambiar su estado a INACTIVA.');

END trg_vacuna_no_eliminar;
/



-- ===========================================================================
-- VERIFICACIONES DE LOS DISPARADORES
-- ===========================================================================

-- Identificacion del usuario y fecha de ejecucion.

SELECT USER,
       TO_CHAR(SYSTIMESTAMP AT TIME ZONE 'America/Bogota', 'DD/MM/YYYY HH24:MI:SS TZR') AS hora_colombia
  FROM dual;


-- Verificacion del estado de compilacion.
-- Esperado: 3 disparadores en estado VALID.

SELECT object_name, object_type, status
  FROM user_objects
 WHERE object_name IN (
   'TRG_VACUNACION_VALIDAR',
   'TRG_VACUNACION_AUDITAR',
   'TRG_VACUNA_NO_ELIMINAR'
 )
 ORDER BY object_name;


-- V8 · Consulta inicial de los disparadores.
-- Esperado: los 3 disparadores en estado ENABLED.
-- La desactivacion, prueba y reactivacion se realizaran
-- posteriormente en 10_pruebas.sql.

SELECT trigger_name,
       trigger_type,
       triggering_event,
       status
  FROM user_triggers
 WHERE trigger_name IN (
   'TRG_VACUNACION_VALIDAR',
   'TRG_VACUNACION_AUDITAR',
   'TRG_VACUNA_NO_ELIMINAR'
 )
 ORDER BY trigger_name;


-- Verificacion inicial de la bitacora.
-- Esperado: 0 registros.

SELECT COUNT(*) AS total_bitacora
  FROM bitacora_vacunacion;
