/* ============================================================================
   COM32 · Proyecto integrador · Grupo 1 · Sistema de vacunacion Delta
   Script: 06_cursores.sql · Entrega E2
   Integrantes: Altamar Yoissy · Bohorquez Marcos
   Entorno: Oracle APEX (apex.oracle.com), SQL Workshop > SQL Scripts
   Contenido: Un cursor explícito y un cursor FOR que producen un reporte
   ========================================================================== */


SET SERVEROUTPUT ON;


-- C01 · Cursor explicito con parametro
-- Regla: un ciudadano solo tiene vacunaciones registradas a su nombre
-- Reporte: lista todas las vacunaciones de un ciudadano dado,
--          con nombre de vacuna, lote, dosis y fecha de aplicacion
-- Tablas: usuario, vacunacion, vacuna.
-- Resultado esperado con 02_datos.sql:
-- Ciudadano ID=7: 3 vacunaciones registradas.

DECLARE
  -- Cursor con parametro: recibe el ID del ciudadano
  CURSOR c_vacunaciones (p_ciudadano_id NUMBER) IS
    SELECT v.nombre        AS vacuna,
           vc.numero_lote,
           vc.dosis,
           vc.fecha_aplicacion,
           vc.reacciones_adversas
      FROM vacunacion vc
      JOIN vacuna v ON v.id = vc.vacuna_id
     WHERE vc.ciudadano_id = p_ciudadano_id
     ORDER BY vc.fecha_aplicacion, vc.id;

  -- Variables de fetch
  v_vacuna             vacuna.nombre%TYPE;
  v_lote               inventario_lote.numero_lote%TYPE;
  v_dosis              vacunacion.dosis%TYPE;
  v_fecha              vacunacion.fecha_aplicacion%TYPE;
  v_reacciones         vacunacion.reacciones_adversas%TYPE;

  -- ID del ciudadano a consultar (ciudadano ID=7, Sofia Perez, tiene 3 vacunaciones)
  v_ciudadano_id       NUMBER := 7;
  v_nombre_ciudadano   VARCHAR2(130);
  v_contador           NUMBER := 0;

BEGIN

  SELECT nombre || ' ' || apellido
    INTO v_nombre_ciudadano
    FROM usuario
   WHERE id = v_ciudadano_id;

  DBMS_OUTPUT.PUT_LINE('=== C01 · Vacunaciones del ciudadano: ' ||
                        v_nombre_ciudadano || ' (ID=' || v_ciudadano_id || ') ===');
  DBMS_OUTPUT.PUT_LINE(RPAD('Vacuna', 25) || RPAD('Lote', 15) ||
                       RPAD('Dosis', 10) || RPAD('Fecha', 12) || 'Reaccion');
  DBMS_OUTPUT.PUT_LINE(RPAD('-', 75, '-'));

  OPEN c_vacunaciones(v_ciudadano_id);
  LOOP
    FETCH c_vacunaciones INTO v_vacuna, v_lote, v_dosis, v_fecha, v_reacciones;
    EXIT WHEN c_vacunaciones%NOTFOUND;

    v_contador := v_contador + 1;
    DBMS_OUTPUT.PUT_LINE(
      RPAD(v_vacuna, 25) ||
      RPAD(v_lote, 15)   ||
      RPAD(v_dosis, 10)  ||
      RPAD(TO_CHAR(v_fecha, 'YYYY-MM-DD'), 12) ||
      v_reacciones
    );
  END LOOP;
  CLOSE c_vacunaciones;

  DBMS_OUTPUT.PUT_LINE(RPAD('-', 75, '-'));
  DBMS_OUTPUT.PUT_LINE('Total de vacunaciones: ' || v_contador);
  DBMS_OUTPUT.PUT_LINE('');

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    DBMS_OUTPUT.PUT_LINE('C01 · ERROR: Ciudadano con ID=' ||
                          v_ciudadano_id || ' no encontrado.');
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('C01 · ERROR inesperado: ' || SQLERRM);
    RAISE;
END;
/


-- C02 · Cursor FOR sobre JOIN
-- Regla: R02 (stock >= 0), inventario con stock bajo requiere atencion
-- Reporte: lotes con stock_actual < 30, con nombre de vacuna y fecha de vencimiento
-- Tablas: inventario_lote, vacuna.
-- Resultado esperado con 02_datos.sql:
-- 3 lotes con stock inferior a 30 unidades.

DECLARE
  v_contador NUMBER := 0;
BEGIN
  DBMS_OUTPUT.PUT_LINE('=== C02 · Lotes con stock bajo (menos de 30 unidades) ===');
  DBMS_OUTPUT.PUT_LINE(RPAD('Vacuna', 25) || RPAD('Lote', 15) ||
                       RPAD('Stock', 8)   || RPAD('Vencimiento', 14) || 'Estado');
  DBMS_OUTPUT.PUT_LINE(RPAD('-', 75, '-'));


  FOR reg IN (
    SELECT v.nombre          AS vacuna,
           il.numero_lote,
           il.stock_actual,
           il.fecha_vencimiento,
           il.activo
      FROM inventario_lote il
      JOIN vacuna v ON v.id = il.vacuna_id
     WHERE il.stock_actual < 30
     ORDER BY il.stock_actual ASC
  ) LOOP
    v_contador := v_contador + 1;
    DBMS_OUTPUT.PUT_LINE(
      RPAD(reg.vacuna, 25)                              ||
      RPAD(reg.numero_lote, 15)                         ||
      RPAD(reg.stock_actual, 8)                         ||
      RPAD(TO_CHAR(reg.fecha_vencimiento, 'YYYY-MM-DD'), 14) ||
      reg.activo
    );
  END LOOP;

  DBMS_OUTPUT.PUT_LINE(RPAD('-', 75, '-'));
  DBMS_OUTPUT.PUT_LINE('Total de lotes con stock bajo: ' || v_contador);
  DBMS_OUTPUT.PUT_LINE('');

EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('C02 · ERROR inesperado: ' || SQLERRM);
    RAISE;
END;
/



-- BLOQUE DE EXCEPCIONES
-- Excepcion predefinida: NO_DATA_FOUND
-- Excepcion propia 1: e_ciudadano_sin_vacunaciones
-- Excepcion propia 2: RAISE_APPLICATION_ERROR (lote vencido)

DECLARE

  -- Excepcion propia
  e_ciudadano_sin_vacunaciones EXCEPTION;

  v_total     NUMBER;
  v_fecha     inventario_lote.fecha_vencimiento%TYPE;
  v_lote      inventario_lote.numero_lote%TYPE := 'L-2026-009';
  v_vacuna_id NUMBER := 9;

BEGIN

  DBMS_OUTPUT.PUT_LINE('=== BLOQUE DE EXCEPCIONES ===');


  -- Excepcion predefinida: ciudadano inexistente.
  -- Esperado: NO_DATA_FOUND para el usuario ID=999.

  DBMS_OUTPUT.PUT_LINE('-- Prueba NO_DATA_FOUND --');

  BEGIN

    SELECT id INTO v_total FROM usuario WHERE id = 999;

  EXCEPTION

    WHEN NO_DATA_FOUND THEN
      DBMS_OUTPUT.PUT_LINE('NO_DATA_FOUND · Ciudadano ID=999 no existe en el sistema.');
  END;

  -- Excepcion propia: ciudadano sin vacunaciones
  -- durante el ultimo trimestre de 2026.
  -- Esperado: 0 vacunaciones para el ciudadano ID=14.

  DBMS_OUTPUT.PUT_LINE('-- Prueba excepcion propia e_ciudadano_sin_vacunaciones --');

  BEGIN

    SELECT COUNT(*) INTO v_total
      FROM vacunacion
     WHERE ciudadano_id = 14
       AND fecha_aplicacion >= DATE '2026-10-01'
       AND fecha_aplicacion < DATE '2027-01-01';

    IF v_total = 0 THEN
      RAISE e_ciudadano_sin_vacunaciones;
    END IF;

    DBMS_OUTPUT.PUT_LINE('Ciudadano ID=14 tiene ' || v_total ||
      ' vacunacion(es) en el periodo consultado.');

  EXCEPTION

    WHEN e_ciudadano_sin_vacunaciones THEN

      DBMS_OUTPUT.PUT_LINE('e_ciudadano_sin_vacunaciones · ' ||
        'El ciudadano ID=14 no tiene vacunaciones ' || 'registradas en el periodo consultado.' );

  END;


  -- Excepcion propia: lote vencido.
  -- Fecha de vencimiento del lote: 2026-09-15.
  -- Esperado durante la entrega: ORA-20002.

  DBMS_OUTPUT.PUT_LINE('-- Prueba RAISE_APPLICATION_ERROR (lote vencido) --');

  BEGIN

    SELECT fecha_vencimiento INTO v_fecha
      FROM inventario_lote
     WHERE vacuna_id = v_vacuna_id
       AND numero_lote = v_lote;

    IF v_fecha < SYSDATE THEN

      RAISE_APPLICATION_ERROR(
        -20002,
        'El lote ' || v_lote || ' vencio el ' ||
        TO_CHAR(v_fecha, 'YYYY-MM-DD') ||
        '. No se puede usar en consultas de disponibilidad.'
      );

    END IF;

  EXCEPTION

    WHEN OTHERS THEN

      IF SQLCODE = -20002 THEN
        DBMS_OUTPUT.PUT_LINE('RAISE_APPLICATION_ERROR · ' || SQLERRM);
      ELSE
        DBMS_OUTPUT.PUT_LINE('ERROR inesperado: ' || SQLERRM);
        RAISE;

      END IF;

  END;
  
END;
/
