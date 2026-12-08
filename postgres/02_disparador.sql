
-- ===========================================================================
-- COM32 · Proyecto integrador · Grupo 1
-- Sistema de vacunacion Delta
-- PostgreSQL / Supabase
-- Script: 02_disparador.sql
-- Portabilidad del disparador trg_vacunacion_validar.
-- Reglas R04 y R07, mantenimiento de observaciones.
-- ===========================================================================


CREATE OR REPLACE FUNCTION
  delta_portabilidad.fn_vacunacion_validar()

RETURNS TRIGGER

LANGUAGE plpgsql

AS $$

DECLARE

  v_total INTEGER;

BEGIN

  -- D3: normalizacion de observaciones.

  NEW.observaciones := REGEXP_REPLACE(TRIM(NEW.observaciones), '\s+', ' ', 'g');

  -- D2: verificar la existencia y el rol del responsable.

  SELECT COUNT(*) INTO v_total FROM delta_portabilidad.usuario
     WHERE id = NEW.personal_salud_id
     AND rol = 'PERSONAL_SALUD';


  IF v_total = 0 THEN

    RAISE EXCEPTION
      'El usuario ID=% no existe o no tiene rol PERSONAL_SALUD.',
      NEW.personal_salud_id;

  END IF;


  RETURN NEW;

END;

$$;



-- Asociar la funcion con la tabla vacunacion.

CREATE TRIGGER trg_vacunacion_validar

BEFORE INSERT OR UPDATE
ON delta_portabilidad.vacunacion

FOR EACH ROW

EXECUTE FUNCTION
  delta_portabilidad.fn_vacunacion_validar();



-- Verificar la creacion del disparador.

SELECT trigger_name,
       event_object_table,
       action_timing,
       event_manipulation,
       action_orientation

  FROM information_schema.triggers

 WHERE trigger_schema = 'delta_portabilidad'
   AND trigger_name = 'trg_vacunacion_validar'

 ORDER BY event_manipulation;
