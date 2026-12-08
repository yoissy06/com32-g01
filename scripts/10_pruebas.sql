
/* ============================================================================
   COM32 · Proyecto integrador · Grupo 1 · Sistema de vacunacion Delta
   Script: 10_pruebas.sql · Entrega final
   Integrantes: Altamar Yoissy · Bohorquez Marcos
   Entorno: Oracle APEX (apex.oracle.com), SQL Workshop > SQL Scripts
   Contenido: Pruebas ordinarias, casos limite, estado del paquete,
              validacion, normalizacion, auditoria y administracion
              de disparadores.
   ========================================================================== */

SET SERVEROUTPUT ON;


-- ===========================================================================
-- IDENTIFICACION DE LA EJECUCION
-- ===========================================================================

SELECT USER,
       TO_CHAR(SYSTIMESTAMP AT TIME ZONE 'America/Bogota', 'DD/MM/YYYY HH24:MI:SS TZR') AS hora_colombia
  FROM dual;


-- ===========================================================================
-- T01 · CASOS ORDINARIOS DEL PAQUETE
--
-- Resultados esperados con 02_datos.sql:
-- Constante c_stock_minimo = 30.
-- stock_disponible(1, 'L-2026-001') = 40.
-- total_vacunaciones(7) = 3.
-- estado_stock(40) = SUFICIENTE.
-- responsable_valido(3) = SI.
-- resumen(7): 3 vacunaciones.
-- resumen(1, 'L-2026-001'): 40, SUFICIENTE.
-- consultas = 2.
-- reiniciar: contador = 0.
-- ===========================================================================

DECLARE

  v_stock NUMBER;

BEGIN

  DBMS_OUTPUT.PUT_LINE('=== T01 · CASOS ORDINARIOS ===');

  pkg_delta.reiniciar;

  DBMS_OUTPUT.PUT_LINE('Constante publica: ' || pkg_delta.c_stock_minimo);

  -- Funcion stock_disponible.

  v_stock := pkg_delta.stock_disponible(1, 'L-2026-001');

  DBMS_OUTPUT.PUT_LINE('Stock disponible: ' || v_stock);

  -- Funcion total_vacunaciones.

  DBMS_OUTPUT.PUT_LINE('Total vacunaciones ciudadano 7: ' || pkg_delta.total_vacunaciones(7));

  -- Funcion estado_stock.

  DBMS_OUTPUT.PUT_LINE('Estado del stock: ' || pkg_delta.estado_stock(v_stock));

  -- Funcion responsable_valido.

  DBMS_OUTPUT.PUT_LINE('Responsable ID=3: ' || pkg_delta.responsable_valido(3));

  -- Procedimiento resumen: sobrecarga 1.

  pkg_delta.resumen(7);

  -- Procedimiento resumen: sobrecarga 2.

  pkg_delta.resumen(1, 'L-2026-001');

  -- Funcion consultas.

  DBMS_OUTPUT.PUT_LINE('Consultas exitosas de stock: ' || pkg_delta.consultas);

  -- Procedimiento reiniciar.

  pkg_delta.reiniciar;

  DBMS_OUTPUT.PUT_LINE('Consultas despues de reiniciar: ' || pkg_delta.consultas);

  DBMS_OUTPUT.PUT_LINE('=== FIN T01 ===');

END;
/



-- ===========================================================================
-- T02 · CASOS LIMITE DEL PAQUETE
--
-- Resultados esperados con 02_datos.sql:
-- stock_disponible(5, 'L-2026-005') = 0.
-- Lote inexistente: ORA-20010.
-- Ciudadano inexistente: NULL.
-- Usuario sin rol CIUDADANO: ORA-20003.
-- estado_stock(0) = AGOTADO.
-- estado_stock(25) = BAJO.
-- estado_stock(30) = SUFICIENTE.
-- estado_stock(-1) = ORA-20011.
-- estado_stock(NULL) = ORA-20011.
-- responsable_valido(7) = NO.
-- responsable_valido(999) = NO.
-- resumen(999): ciudadano no encontrado.
-- resumen(5, 'L-2026-005'): 0, AGOTADO.
-- resumen de lote inexistente: ORA-20010.
-- consultas antes de consultar lotes = 0.
-- reiniciar sobre contador en cero = 0.
-- ===========================================================================

DECLARE

  v_stock  NUMBER;
  v_total  NUMBER;
  v_estado VARCHAR2(20);

BEGIN

  DBMS_OUTPUT.PUT_LINE('=== T02 · CASOS LIMITE ===');

  pkg_delta.reiniciar;

  -- Caso limite de consultas.

  DBMS_OUTPUT.PUT_LINE('Contador inicial: ' || pkg_delta.consultas);

  -- Caso limite de reiniciar: contador que ya esta en cero.

  pkg_delta.reiniciar;

  DBMS_OUTPUT.PUT_LINE('Reiniciar contador en cero: ' ||
    pkg_delta.consultas);


  -- stock_disponible: lote agotado.

  v_stock := pkg_delta.stock_disponible(5, 'L-2026-005');

  DBMS_OUTPUT.PUT_LINE('Stock lote agotado: ' || v_stock);

  -- stock_disponible: lote inexistente.

  BEGIN

    v_stock := pkg_delta.stock_disponible(
      99, 'L-9999-999'
    );

    DBMS_OUTPUT.PUT_LINE(
      'FALLA: Se esperaba ORA-20010.'
    );

  EXCEPTION

    WHEN OTHERS THEN

      IF SQLCODE = -20010 THEN
        DBMS_OUTPUT.PUT_LINE('Error esperado: ' || SQLERRM);
      ELSE
        RAISE;
      END IF;

  END;


  -- total_vacunaciones: usuario inexistente.

  v_total := pkg_delta.total_vacunaciones(999);

  DBMS_OUTPUT.PUT_LINE('Vacunaciones usuario inexistente: ' || NVL(TO_CHAR(v_total), 'NULL'));

  -- total_vacunaciones: usuario con rol incorrecto.

  BEGIN

    v_total := pkg_delta.total_vacunaciones(1);

    DBMS_OUTPUT.PUT_LINE('FALLA: Se esperaba ORA-20003.');

  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = -20003 THEN
        DBMS_OUTPUT.PUT_LINE('Error esperado: ' || SQLERRM);
      ELSE
        RAISE;
      END IF;
  END;


  -- estado_stock: valores reales y frontera del inventario.

  DBMS_OUTPUT.PUT_LINE('Stock 0: ' || pkg_delta.estado_stock(0));

  DBMS_OUTPUT.PUT_LINE('Stock 25: ' || pkg_delta.estado_stock(25));

  DBMS_OUTPUT.PUT_LINE('Stock 30: ' || pkg_delta.estado_stock(30));

  -- estado_stock: valor negativo.

  BEGIN

    v_estado := pkg_delta.estado_stock(-1);

    DBMS_OUTPUT.PUT_LINE('FALLA: Se esperaba ORA-20011.');

  EXCEPTION

    WHEN OTHERS THEN

      IF SQLCODE = -20011 THEN
        DBMS_OUTPUT.PUT_LINE('Error esperado para stock negativo: ' || SQLERRM);
      ELSE
        RAISE;
      END IF;

  END;


  -- estado_stock: valor NULL.

  BEGIN

    v_estado := pkg_delta.estado_stock(NULL);

    DBMS_OUTPUT.PUT_LINE('FALLA: Se esperaba ORA-20011.');

  EXCEPTION

    WHEN OTHERS THEN

      IF SQLCODE = -20011 THEN
        DBMS_OUTPUT.PUT_LINE('Error esperado para stock NULL: ' || SQLERRM);
      ELSE
        RAISE;
      END IF;

  END;


  -- responsable_valido: ciudadano.

  DBMS_OUTPUT.PUT_LINE('Responsable ID=7: ' || pkg_delta.responsable_valido(7));

  -- responsable_valido: usuario inexistente.

  DBMS_OUTPUT.PUT_LINE('Responsable ID=999: ' || pkg_delta.responsable_valido(999));

  -- resumen sobrecarga 1: ciudadano inexistente.

  pkg_delta.resumen(999);

  -- resumen sobrecarga 2: lote agotado.

  pkg_delta.resumen(5, 'L-2026-005');

  -- resumen sobrecarga 2: lote inexistente.

  BEGIN

    pkg_delta.resumen(99, 'L-9999-999');

    DBMS_OUTPUT.PUT_LINE('FALLA: Se esperaba ORA-20010.');

  EXCEPTION

    WHEN OTHERS THEN

      IF SQLCODE = -20010 THEN
        DBMS_OUTPUT.PUT_LINE('Error esperado en resumen: ' || SQLERRM);
      ELSE
        RAISE;
      END IF;

  END;
  -- Solo las dos consultas exitosas incrementan el contador.

  DBMS_OUTPUT.PUT_LINE('Consultas exitosas finales: ' || pkg_delta.consultas);
  DBMS_OUTPUT.PUT_LINE('=== FIN T02 ===');

END;
/

-- ===========================================================================
-- T03 / V4 · PERSISTENCIA DEL ESTADO DEL PAQUETE
--
-- Dos llamadas consecutivas dentro de la misma sesion.
-- Resultados esperados:
-- Primera llamada: stock 40, contador 1.
-- Segunda llamada: stock 80, contador 2.
-- ===========================================================================

DECLARE

  v_stock NUMBER;

BEGIN

  DBMS_OUTPUT.PUT_LINE('=== T03 / V4 · ESTADO DEL PAQUETE ===');

  pkg_delta.reiniciar;

  v_stock := pkg_delta.stock_disponible(1, 'L-2026-001');

  DBMS_OUTPUT.PUT_LINE('Primera llamada: stock=' || v_stock ||' · Consultas=' || pkg_delta.consultas);

  v_stock := pkg_delta.stock_disponible(2, 'L-2026-002');

  DBMS_OUTPUT.PUT_LINE('Segunda llamada: stock=' || v_stock ||' · Consultas=' || pkg_delta.consultas);

  DBMS_OUTPUT.PUT_LINE('=== FIN T03 ===');

END;
/



-- ===========================================================================
-- T04 / V5 · OPERACION ACEPTADA POR EL DISPARADOR
--
-- R04 y R07: el responsable debe tener rol PERSONAL_SALUD.
-- Se actualiza la vacunacion ID=1 con el responsable ID=3.
-- Se comprueba tambien la normalizacion de observaciones.
--
-- Resultados esperados:
-- Filas afectadas = 1.
-- Auditoria antes = 0 (instalacion limpia).
-- Auditoria despues = 1.
-- Filas nuevas de auditoria = 1.
-- Observaciones = 'Control de rutina'.
-- ===========================================================================

DECLARE

  v_antes        NUMBER;
  v_despues      NUMBER;
  v_filas        NUMBER;
  v_observacion  vacunacion.observaciones%TYPE;

BEGIN

  DBMS_OUTPUT.PUT_LINE('=== T04 / V5 · OPERACION ACEPTADA ===');

  SELECT COUNT(*) INTO v_antes
    FROM bitacora_vacunacion;

  UPDATE vacunacion
     SET personal_salud_id = 3,
         observaciones = '  Control   de rutina  '
   WHERE id = 1;

  v_filas := SQL%ROWCOUNT;

  SELECT observaciones INTO v_observacion
    FROM vacunacion
   WHERE id = 1;

  SELECT COUNT(*) INTO v_despues
    FROM bitacora_vacunacion;

  DBMS_OUTPUT.PUT_LINE('Filas afectadas: ' || v_filas);

  DBMS_OUTPUT.PUT_LINE('Auditoria antes: ' || v_antes);

  DBMS_OUTPUT.PUT_LINE('Auditoria despues: ' || v_despues);

  DBMS_OUTPUT.PUT_LINE('Filas nuevas de auditoria: ' ||(v_despues - v_antes));

  DBMS_OUTPUT.PUT_LINE('Observaciones normalizadas: [' || v_observacion || ']');
  
  COMMIT;

  DBMS_OUTPUT.PUT_LINE('=== FIN T04 ===');

END;
/



-- ===========================================================================
-- T05 / V6 · OPERACION RECHAZADA POR EL DISPARADOR
--
-- Se intenta asignar el ciudadano ID=7 como responsable
-- de la vacunacion ID=1.
--
-- Resultados esperados:
-- ORA-20030.
-- ORA-06512 y ORA-04088 asociados al disparador.
-- Responsable antes = 3.
-- Responsable despues = 3.
-- Auditoria antes = 1.
-- Auditoria despues = 1.
-- Filas nuevas de auditoria = 0.
-- ===========================================================================

DECLARE

  v_antes           NUMBER;
  v_despues         NUMBER;

  v_personal_antes  vacunacion.personal_salud_id%TYPE;
  v_personal_desp   vacunacion.personal_salud_id%TYPE;

  v_obs_antes       vacunacion.observaciones%TYPE;
  v_obs_desp        vacunacion.observaciones%TYPE;

BEGIN

  DBMS_OUTPUT.PUT_LINE('=== T05 / V6 · OPERACION RECHAZADA ===');

  SELECT COUNT(*) INTO v_antes
    FROM bitacora_vacunacion;

  SELECT personal_salud_id, observaciones
    INTO v_personal_antes, v_obs_antes
    FROM vacunacion
   WHERE id = 1;


  BEGIN

    UPDATE vacunacion
       SET personal_salud_id = 7
     WHERE id = 1;

    DBMS_OUTPUT.PUT_LINE('FALLA: Se esperaba ORA-20030.');
    ROLLBACK;

  EXCEPTION
    WHEN OTHERS THEN

      IF SQLCODE = -20030 THEN

        DBMS_OUTPUT.PUT_LINE('Error esperado:');

        DBMS_OUTPUT.PUT_LINE(DBMS_UTILITY.FORMAT_ERROR_STACK);

      ELSE

        DBMS_OUTPUT.PUT_LINE('Error inesperado: ' || SQLERRM);

        RAISE;

      END IF;

  END;


  SELECT personal_salud_id, observaciones
    INTO v_personal_desp, v_obs_desp
    FROM vacunacion
   WHERE id = 1;

  SELECT COUNT(*) INTO v_despues
    FROM bitacora_vacunacion;

  DBMS_OUTPUT.PUT_LINE('Responsable antes: ' || v_personal_antes);

  DBMS_OUTPUT.PUT_LINE('Responsable despues: ' || v_personal_desp);

  DBMS_OUTPUT.PUT_LINE('Observaciones antes: ' || v_obs_antes);

  DBMS_OUTPUT.PUT_LINE('Observaciones despues: ' || v_obs_desp);

  DBMS_OUTPUT.PUT_LINE('Auditoria antes: ' || v_antes);

  DBMS_OUTPUT.PUT_LINE('Auditoria despues: ' || v_despues);

  DBMS_OUTPUT.PUT_LINE('Filas nuevas de auditoria: ' ||(v_despues - v_antes));

  DBMS_OUTPUT.PUT_LINE('=== FIN T05 ===');

END;
/



-- ===========================================================================
-- T06 / V7 · AUDITORIA DE INSERT, UPDATE Y DELETE
--
-- INSERT: se crea la vacunacion temporal ID=16.
-- UPDATE: se modifican las vacunaciones ID=1 e ID=16.
-- DELETE: se elimina la vacunacion temporal ID=16.
--
-- La actualizacion restablece a NULL las observaciones de ID=1,
-- recuperando su valor original en 02_datos.sql.
--
-- Resultados esperados:
-- INSERT: 1 fila afectada y 1 entrada de auditoria.
-- UPDATE: 2 filas afectadas y 2 entradas de auditoria.
-- DELETE: 1 fila afectada y 1 entrada de auditoria.
-- Total de nuevas entradas: 1 + 2 + 1 = 4.
-- Auditoria acumulada: 5 registros.
-- Vacunaciones finales: 15.
-- DELETE: datos_antes lleno, datos_despues NULL.
-- ===========================================================================

DECLARE

  v_antes          NUMBER;
  v_despues_insert NUMBER;
  v_despues_update NUMBER;
  v_despues_delete NUMBER;
  v_filas          NUMBER;
  v_total          NUMBER;
  v_ultimo_id      NUMBER;
  v_delete_valido  NUMBER;

BEGIN

  DBMS_OUTPUT.PUT_LINE('=== T06 / V7 · AUDITORIA DML ===');

  SELECT COUNT(*), NVL(MAX(id), 0)
    INTO v_antes, v_ultimo_id
    FROM bitacora_vacunacion;

  DBMS_OUTPUT.PUT_LINE(
    'Auditoria inicial: ' || v_antes
  );


  -- INSERT de una fila.

  INSERT INTO vacunacion (id,ciudadano_id,personal_salud_id,vacuna_id,numero_lote,fecha_aplicacion,dosis,observaciones,reacciones_adversas) 
      VALUES ( 16, 15, 3, 1, 'L-2026-001', DATE '2026-11-22', 'UNICA', 'Registro temporal de prueba', 'NO');

  v_filas := SQL%ROWCOUNT;

  SELECT COUNT(*) INTO v_despues_insert
    FROM bitacora_vacunacion;

  DBMS_OUTPUT.PUT_LINE('INSERT · Filas afectadas: ' || v_filas);

  DBMS_OUTPUT.PUT_LINE('INSERT · Nuevas entradas: ' ||(v_despues_insert - v_antes));


  -- UPDATE de dos filas.

  UPDATE vacunacion
     SET observaciones = NULL
   WHERE id IN (1, 16);

  v_filas := SQL%ROWCOUNT;

  SELECT COUNT(*) INTO v_despues_update
    FROM bitacora_vacunacion;

  DBMS_OUTPUT.PUT_LINE('UPDATE · Filas afectadas: ' || v_filas);

  DBMS_OUTPUT.PUT_LINE('UPDATE · Nuevas entradas: ' ||(v_despues_update - v_despues_insert));

  -- DELETE de una fila.

  DELETE FROM vacunacion
   WHERE id = 16;

  v_filas := SQL%ROWCOUNT;

  SELECT COUNT(*) INTO v_despues_delete
    FROM bitacora_vacunacion;

  DBMS_OUTPUT.PUT_LINE('DELETE · Filas afectadas: ' || v_filas);

  DBMS_OUTPUT.PUT_LINE('DELETE · Nuevas entradas: ' ||(v_despues_delete - v_despues_update));

  -- Comprobacion de los datos anteriores y posteriores del DELETE.

  SELECT COUNT(*) INTO v_delete_valido
    FROM bitacora_vacunacion
   WHERE id > v_ultimo_id
     AND operacion = 'DELETE'
     AND clave = 16
     AND datos_antes IS NOT NULL
     AND datos_despues IS NULL;

  DBMS_OUTPUT.PUT_LINE('DELETE · Entradas con datos correctos: ' ||v_delete_valido);

  -- Comprobacion del total de registros generados.

  DBMS_OUTPUT.PUT_LINE('Total nuevas entradas T06: ' ||(v_despues_delete - v_antes));

  DBMS_OUTPUT.PUT_LINE('Auditoria acumulada: ' || v_despues_delete);

  -- Comprobar que se conserva el total inicial de vacunaciones.

  SELECT COUNT(*) INTO v_total
    FROM vacunacion;

  DBMS_OUTPUT.PUT_LINE('Total final de vacunaciones: ' || v_total);

  COMMIT;

  DBMS_OUTPUT.PUT_LINE('=== FIN T06 ===');

END;
/



-- ===========================================================================
-- E4 · CONSULTA DE LA BITACORA
--
-- Resultados esperados en una instalacion limpia:
-- INSERT = 1.
-- UPDATE = 3.
-- DELETE = 1.
-- Total = 5 registros.
-- ===========================================================================

SELECT operacion,
       COUNT(*) AS total
  FROM bitacora_vacunacion
 GROUP BY operacion
 ORDER BY operacion;


SELECT id,
       operacion,
       clave,
       datos_antes,
       datos_despues,
       usuario,
       TO_CHAR(fecha_accion AT TIME ZONE 'America/Bogota', 'DD/MM/YYYY HH24:MI:SS TZR') AS fecha_colombia
  FROM bitacora_vacunacion
 ORDER BY id;


-- ===========================================================================
-- V8 / E5 · ADMINISTRACION DE DISPARADORES
--
-- Resultados esperados:
-- Inicialmente: tres disparadores ENABLED.
-- Deshabilitado: T05 permite modificar el responsable a ID=7.
-- ROLLBACK: responsable original ID=3, bitacora sin cambios.
-- Rehabilitado: T05 genera ORA-20030.
-- Estado final: tres disparadores ENABLED.
-- ===========================================================================


-- Estado inicial de los disparadores.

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


-- Deshabilitar el disparador de validacion.

ALTER TRIGGER trg_vacunacion_validar DISABLE;


SELECT trigger_name, status
  FROM user_triggers
 WHERE trigger_name = 'TRG_VACUNACION_VALIDAR';


-- Repetir T05 con el disparador deshabilitado.
-- Esperado: una fila afectada y responsable ID=7.

DECLARE
  v_personal vacunacion.personal_salud_id%TYPE;
  v_filas    NUMBER;
BEGIN

  DBMS_OUTPUT.PUT_LINE(
    '=== V8 · DISPARADOR DESHABILITADO ==='
  );

  UPDATE vacunacion
     SET personal_salud_id = 7
   WHERE id = 1;

  v_filas := SQL%ROWCOUNT;

  SELECT personal_salud_id INTO v_personal
    FROM vacunacion
   WHERE id = 1;

  DBMS_OUTPUT.PUT_LINE(
    'Filas afectadas: ' || v_filas
  );

  DBMS_OUTPUT.PUT_LINE(
    'Responsable con disparador deshabilitado: ' ||
    v_personal
  );

  -- Revertir la modificacion y su auditoria temporal.

  ROLLBACK;

  SELECT personal_salud_id INTO v_personal
    FROM vacunacion
   WHERE id = 1;

  DBMS_OUTPUT.PUT_LINE(
    'Responsable despues de ROLLBACK: ' ||
    v_personal
  );

EXCEPTION

  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE(SQLERRM);
    RAISE;

END;
/


-- Habilitar nuevamente el disparador.

ALTER TRIGGER trg_vacunacion_validar ENABLE;


SELECT trigger_name, status
  FROM user_triggers
 WHERE trigger_name = 'TRG_VACUNACION_VALIDAR';


-- Repetir T05 con el disparador habilitado.
-- Esperado: ORA-20030 y responsable ID=3.

DECLARE
  v_personal vacunacion.personal_salud_id%TYPE;
BEGIN

  DBMS_OUTPUT.PUT_LINE('=== V8 · DISPARADOR REHABILITADO ===');

  BEGIN

    UPDATE vacunacion
       SET personal_salud_id = 7
     WHERE id = 1;

    DBMS_OUTPUT.PUT_LINE('FALLA: Se esperaba ORA-20030.');

    ROLLBACK;

  EXCEPTION

    WHEN OTHERS THEN

      IF SQLCODE = -20030 THEN
        DBMS_OUTPUT.PUT_LINE('Error esperado: ' || SQLERRM);
      ELSE
        RAISE;
      END IF;
  END;

  SELECT personal_salud_id INTO v_personal
    FROM vacunacion
   WHERE id = 1;

  DBMS_OUTPUT.PUT_LINE('Responsable final: ' || v_personal);

  DBMS_OUTPUT.PUT_LINE('=== FIN V8 ===');

END;
/


-- ===========================================================================
-- VERIFICACION FINAL DEL SISTEMA
--
-- Resultados esperados en una instalacion limpia:
-- Tres disparadores ENABLED.
-- 15 vacunaciones.
-- 15 vacunas.
-- 5 entradas en la nueva bitacora.
-- ===========================================================================

SELECT trigger_name, status
  FROM user_triggers
 WHERE trigger_name IN (
   'TRG_VACUNACION_VALIDAR',
   'TRG_VACUNACION_AUDITAR',
   'TRG_VACUNA_NO_ELIMINAR'
 )
 ORDER BY trigger_name;


SELECT
  (SELECT COUNT(*) FROM vacunacion)
    AS total_vacunaciones,

  (SELECT COUNT(*) FROM vacuna)
    AS total_vacunas,

  (SELECT COUNT(*) FROM bitacora_vacunacion)
    AS total_bitacora

FROM dual;

SELECT id,  personal_salud_id, observaciones FROM vacunacion WHERE id = 1;

SELECT vacuna_id, numero_lote, stock_actual FROM inventario_lote WHERE vacuna_id IN (1, 2, 5) ORDER BY vacuna_id;
