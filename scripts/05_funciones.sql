/* ============================================================================
   COM32 · Proyecto integrador · Grupo 1 · Sistema de vacunacion Delta
   Script: 05_funciones.sql · Entrega E2
   Integrantes: Altamar Yoissy · Bohorquez Marcos
   Entorno: Oracle APEX (apex.oracle.com), SQL Workshop > SQL Scripts
   Contenido: 2 funciones invocables desde SQL
   ============================================================================ */


SET SERVEROUTPUT ON;


-- FN01 · Consultar el stock disponible de un lote especifico
-- Regla: R02 (stock >= 0), R06 (stock <= cantidad_recibida)
-- Sin DML. Invocable desde SELECT y WHERE.
-- Parametros:
--   p_vacuna_id    IN NUMBER    -- ID de la vacuna
--   p_numero_lote  IN VARCHAR2  -- numero del lote
-- Retorna:
--   NUMBER  stock actual del lote; NULL si el lote no existe


CREATE OR REPLACE FUNCTION fn_stock_disponible (
  p_vacuna_id   IN NUMBER,
  p_numero_lote IN VARCHAR2
) RETURN NUMBER IS
  v_stock inventario_lote.stock_actual%TYPE;
BEGIN
  SELECT stock_actual
    INTO v_stock
    FROM inventario_lote
   WHERE vacuna_id   = p_vacuna_id
     AND numero_lote = p_numero_lote;

  RETURN v_stock;

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RETURN NULL;
  WHEN TOO_MANY_ROWS THEN
    DBMS_OUTPUT.PUT_LINE('ERROR: Se encontro mas de un lote con la misma clave');
    RAISE; 
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('FN01 · ERROR inesperado: ' || SQLERRM);
    RAISE;
END fn_stock_disponible;
/


-- FN02 · Contar el total de vacunaciones registradas para un ciudadano
-- Regla: solo usuarios con rol CIUDADANO tienen vacunaciones
-- Sin DML. Invocable desde SELECT y WHERE.
-- Parametros:
--   p_ciudadano_id  IN NUMBER  -- ID del ciudadano
-- Retorna:
--   NUMBER  total de registros en vacunacion para ese ciudadano;
--           NULL si el ciudadano no existe en la tabla usuario
--   ORA-20003 si el usuario no tiene rol CIUDADANO.

CREATE OR REPLACE FUNCTION fn_total_vacunaciones_ciudadano (
  p_ciudadano_id IN NUMBER
) RETURN NUMBER IS
  v_rol   usuario.rol%TYPE;
  v_total NUMBER;

  e_rol_invalido EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_rol_invalido, -20003);

BEGIN
  -- Verificar que el ciudadano existe
  SELECT rol INTO v_rol
    FROM usuario
   WHERE id = p_ciudadano_id;

  -- Verificar que tenga rol CIUDADANO.
  IF v_rol <> 'CIUDADANO' THEN

    RAISE_APPLICATION_ERROR(-20003, 'El usuario ID=' || p_ciudadano_id ||
      ' no tiene rol CIUDADANO.');

  END IF;   

  -- Contar sus vacunaciones (puede ser 0, es valido)
  SELECT COUNT(*)
    INTO v_total
    FROM vacunacion
   WHERE ciudadano_id = p_ciudadano_id;

  RETURN v_total;

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RETURN NULL;
  WHEN e_rol_invalido THEN
    RAISE;
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('ERROR inesperado: ' || SQLERRM);
    RAISE;
END fn_total_vacunaciones_ciudadano;
/



-- DEMOSTRACIONES DE FN01 Y FN02
-- No modifican los datos de 02_datos.sql.

DECLARE

  v_resultado NUMBER;

  e_rol_invalido EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_rol_invalido, -20003);

BEGIN

  DBMS_OUTPUT.PUT_LINE('=== INVOCACIONES FN01 y FN02 ===');

  -- FN01 · Caso ordinario.
  -- Esperado: 40 unidades.

  v_resultado := fn_stock_disponible(1, 'L-2026-001');

  DBMS_OUTPUT.PUT_LINE(
    'FN01 · Stock lote L-2026-001: ' || v_resultado
  );

  -- FN01 · Caso limite: stock en cero.
  -- Esperado: 0 unidades.

  v_resultado := fn_stock_disponible(5, 'L-2026-005');

  DBMS_OUTPUT.PUT_LINE(
    'FN01 · Stock lote L-2026-005: ' || v_resultado
  );

  -- FN01 · Caso limite: lote inexistente.
  -- Esperado: NULL.

  v_resultado := fn_stock_disponible(99, 'L-9999-999');

  DBMS_OUTPUT.PUT_LINE(
    'FN01 · Lote inexistente: ' ||
    NVL(TO_CHAR(v_resultado), 'NULL')
  );

  -- FN02 · Caso ordinario.
  -- Esperado: 3 vacunaciones.

  v_resultado := fn_total_vacunaciones_ciudadano(7);

  DBMS_OUTPUT.PUT_LINE(
    'FN02 · Vacunaciones ciudadano ID=7: ' || v_resultado
  );

  -- FN02 · Usuario inexistente.
  -- Esperado: NULL.

  v_resultado := fn_total_vacunaciones_ciudadano(999);

  DBMS_OUTPUT.PUT_LINE(
    'FN02 · Usuario inexistente: ' ||
    NVL(TO_CHAR(v_resultado), 'NULL')
  );

  -- FN02 · Usuario con rol incorrecto.
  -- Usuario ID=1: ADMINISTRADOR.
  -- Esperado: ORA-20003.

  BEGIN

    v_resultado := fn_total_vacunaciones_ciudadano(1);

    DBMS_OUTPUT.PUT_LINE(
      'FN02 · FALLA: Se esperaba ORA-20003.'
    );

  EXCEPTION

    WHEN e_rol_invalido THEN
      DBMS_OUTPUT.PUT_LINE(
        'FN02 · Error esperado: ' || SQLERRM
      );

  END;

  DBMS_OUTPUT.PUT_LINE('=== FIN INVOCACIONES ===');

END;
/



-- RESULTADO ESPERADO DE LAS DEMOSTRACIONES
-- Calculado a partir de 02_datos.sql.
/*

FN01 · Stock lote L-2026-001: 40
FN01 · Stock lote L-2026-005: 0
FN01 · Lote inexistente: NULL
FN02 · Vacunaciones ciudadano ID=7: 3
FN02 · Usuario inexistente: NULL
FN02 · Error esperado: ORA-20003: El usuario ID=1 no tiene rol CIUDADANO.
*/

-- FN01 invocada desde SELECT: stock de cada lote activo
SELECT v.nombre                          AS vacuna,
       il.numero_lote,
       fn_stock_disponible(il.vacuna_id, il.numero_lote) AS stock_disponible
  FROM inventario_lote il
  JOIN vacuna v ON v.id = il.vacuna_id
 WHERE il.activo = 'ACTIVO'
 ORDER BY v.nombre, il.numero_lote;

-- FN02 invocada desde WHERE:
-- Ciudadanos con mas de una vacunacion.

SELECT u.id,
       u.nombre || ' ' || u.apellido AS ciudadano,
       fn_total_vacunaciones_ciudadano(u.id)
         AS total_vacunaciones
  FROM usuario u
 WHERE CASE
         WHEN u.rol = 'CIUDADANO' THEN
           fn_total_vacunaciones_ciudadano(u.id)
         ELSE 0
       END > 1
 ORDER BY total_vacunaciones DESC, u.id;