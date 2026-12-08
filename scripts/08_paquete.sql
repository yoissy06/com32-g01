/* ============================================================================
   COM32 · Proyecto integrador · Grupo 1 · Sistema de vacunacion Delta
   Script: 08_paquete.sql · Entrega final
   Integrantes: Altamar Yoissy · Bohorquez Marcos
   Entorno: Oracle APEX (apex.oracle.com), SQL Workshop > SQL Scripts
   Contenido: CREATE PACKAGE y PACKAGE BODY, elementos publicos
              y privados, estado, sobrecarga y excepciones propias.
   ========================================================================== */


SET SERVEROUTPUT ON;

-- CREACION DEL PAQUETE PKG_DELTA

CREATE OR REPLACE PACKAGE pkg_delta IS

  -- Constante publica: umbral de stock bajo.
  c_stock_minimo CONSTANT NUMBER := 30;


  FUNCTION stock_disponible (
    p_vacuna_id   IN inventario_lote.vacuna_id%TYPE,
    p_numero_lote IN inventario_lote.numero_lote%TYPE
  ) RETURN NUMBER;

  FUNCTION total_vacunaciones (
    p_ciudadano_id IN usuario.id%TYPE
  ) RETURN NUMBER;

  FUNCTION estado_stock (
    p_stock IN NUMBER
  ) RETURN VARCHAR2;

  FUNCTION responsable_valido (
    p_usuario_id IN usuario.id%TYPE
  ) RETURN VARCHAR2;

  PROCEDURE resumen (
    p_ciudadano_id IN usuario.id%TYPE
  );

  PROCEDURE resumen (
    p_vacuna_id   IN inventario_lote.vacuna_id%TYPE,
    p_numero_lote IN inventario_lote.numero_lote%TYPE
  );

  FUNCTION consultas RETURN PLS_INTEGER;

  PROCEDURE reiniciar;

END pkg_delta;
/



-- ===========================================================================
-- CUERPO DEL PAQUETE
-- ===========================================================================

CREATE OR REPLACE PACKAGE BODY pkg_delta IS

  g_consultas PLS_INTEGER := 0;

  -- =========================================================================
  -- PROCEDIMIENTO PRIVADO: validar_lote
  -- R02: el stock no puede ser negativo.
  -- R06: el stock no puede superar la cantidad recibida.
  -- Tablas: inventario_lote.
  -- Reutiliza fn_stock_disponible de 05_funciones.sql.
  -- Esperado: lote L-2026-001 = 40 unidades.
  -- Lote inexistente: ORA-20010.
  -- Stock inconsistente: ORA-20012.
  -- =========================================================================

  PROCEDURE validar_lote (
    p_vacuna_id   IN inventario_lote.vacuna_id%TYPE,
    p_numero_lote IN inventario_lote.numero_lote%TYPE,
    p_stock       OUT inventario_lote.stock_actual%TYPE
  ) IS

    v_cantidad inventario_lote.cantidad_recibida%TYPE;

  BEGIN

    p_stock := fn_stock_disponible(p_vacuna_id, p_numero_lote);


    IF p_stock IS NULL THEN
      RAISE_APPLICATION_ERROR(-20010, 'El lote ' || p_numero_lote ||
        ' de la vacuna ID=' || p_vacuna_id ||' no existe.');
    END IF;

    SELECT cantidad_recibida
      INTO v_cantidad
      FROM inventario_lote
     WHERE vacuna_id   = p_vacuna_id
       AND numero_lote = p_numero_lote;


    IF p_stock < 0 OR p_stock > v_cantidad THEN

      RAISE_APPLICATION_ERROR(-20012, 'El stock del lote ' || p_numero_lote 
          ||' no es consistente con la cantidad recibida.');

    END IF;

  END validar_lote;

  -- =========================================================================
  -- FUNCION PUBLICA: stock_disponible
  -- R02 y R06: consultar stock consistente.
  -- Tablas: inventario_lote.
  -- Esperado: vacuna 1, lote L-2026-001 = 40.
  -- Caso limite: vacuna 5, lote L-2026-005 = 0.
  -- Lote inexistente: ORA-20010.
  -- =========================================================================

  FUNCTION stock_disponible (
    p_vacuna_id   IN inventario_lote.vacuna_id%TYPE,
    p_numero_lote IN inventario_lote.numero_lote%TYPE
  ) RETURN NUMBER IS

    v_stock inventario_lote.stock_actual%TYPE;

  BEGIN

    validar_lote(p_vacuna_id, p_numero_lote,v_stock);


    g_consultas := g_consultas + 1;

    RETURN v_stock;

  END stock_disponible;



  -- =========================================================================
  -- FUNCION PUBLICA: total_vacunaciones
  -- Consulta exclusiva de usuarios con rol CIUDADANO.
  -- Tablas: usuario, vacunacion.
  -- Reutiliza FN02 de la Entrega 2.
  -- Esperado: ciudadano ID=7 = 3 vacunaciones.
  -- Usuario inexistente: NULL.
  -- Usuario con rol incorrecto: ORA-20003.
  -- =========================================================================

  FUNCTION total_vacunaciones (
    p_ciudadano_id IN usuario.id%TYPE
  ) RETURN NUMBER IS

  BEGIN

    RETURN fn_total_vacunaciones_ciudadano(p_ciudadano_id);

  END total_vacunaciones;



  -- =========================================================================
  -- FUNCION PUBLICA: estado_stock
  -- R02: el stock no puede ser negativo.
  -- Tablas: ninguna; recibe el stock como parametro.
  -- Esperado con los stocks de 02_datos.sql:
  --   Lote 005: 0  = AGOTADO.
  --   Lote 011: 25 = BAJO.
  --   Lote 007: 30 = SUFICIENTE.
  -- Stock negativo o NULL: ORA-20011.
  -- =========================================================================

  FUNCTION estado_stock (
    p_stock IN NUMBER
  ) RETURN VARCHAR2 IS

  BEGIN

    IF p_stock IS NULL OR p_stock < 0 THEN

      RAISE_APPLICATION_ERROR(-20011,'El stock debe ser un valor no negativo.');

    END IF;

    IF p_stock = 0 THEN
      RETURN 'AGOTADO';
    ELSIF p_stock < c_stock_minimo THEN
      RETURN 'BAJO';
    ELSE
      RETURN 'SUFICIENTE';
    END IF;

  END estado_stock;

  -- =========================================================================
  -- FUNCION PUBLICA: responsable_valido
  -- R04 y R07: el responsable debe existir
  -- y tener rol PERSONAL_SALUD.
  -- Tablas: usuario.
  -- Esperado: usuario ID=3 = SI.
  -- Casos limite: usuario ID=7 = NO; ID=999 = NO.
  -- =========================================================================

  FUNCTION responsable_valido (
    p_usuario_id IN usuario.id%TYPE
  ) RETURN VARCHAR2 IS

    v_total PLS_INTEGER;

  BEGIN

    SELECT COUNT(*)
      INTO v_total
      FROM usuario
     WHERE id = p_usuario_id
       AND rol = 'PERSONAL_SALUD';

    IF v_total = 1 THEN
      RETURN 'SI';
    ELSE
      RETURN 'NO';
    END IF;
  END responsable_valido;

  -- =========================================================================
  -- PROCEDIMIENTO PUBLICO: resumen (sobrecarga 1)
  -- Consulta de vacunaciones por ciudadano.
  -- Tablas: usuario, vacunacion.
  -- Esperado: ciudadano 7, Sofia Valentina Perez,
  --           3 vacunaciones.
  -- Usuario inexistente: mensaje de usuario no encontrado.
  -- Rol incorrecto: ORA-20003.
  -- =========================================================================

  PROCEDURE resumen (
    p_ciudadano_id IN usuario.id%TYPE
  ) IS

    v_nombre VARCHAR2(130);
    v_total  NUMBER;

  BEGIN

    v_total := total_vacunaciones(p_ciudadano_id);

    IF v_total IS NULL THEN

      DBMS_OUTPUT.PUT_LINE('Ciudadano ID=' || p_ciudadano_id ||' no encontrado.');

    ELSE

      SELECT nombre || ' ' || apellido
        INTO v_nombre
        FROM usuario
       WHERE id = p_ciudadano_id;

      DBMS_OUTPUT.PUT_LINE('Ciudadano ID=' || p_ciudadano_id ||' · ' || v_nombre 
         ||' · Vacunaciones: ' || v_total);

    END IF;

  END resumen;



  -- =========================================================================
  -- PROCEDIMIENTO PUBLICO: resumen (sobrecarga 2)
  -- R02 y R06: resumen de existencias de un lote.
  -- Tablas: inventario_lote.
  -- Esperado: vacuna 1, lote L-2026-001,
  --           stock 40, estado SUFICIENTE.
  -- Caso limite: lote L-2026-005,
  --              stock 0, estado AGOTADO.
  -- Lote inexistente: ORA-20010.
  -- =========================================================================

  PROCEDURE resumen (
    p_vacuna_id   IN inventario_lote.vacuna_id%TYPE,
    p_numero_lote IN inventario_lote.numero_lote%TYPE
  ) IS

    v_stock inventario_lote.stock_actual%TYPE;

  BEGIN

    v_stock := stock_disponible(
      p_vacuna_id,
      p_numero_lote
    );

    DBMS_OUTPUT.PUT_LINE('Vacuna ID=' || p_vacuna_id ||' · Lote: ' || p_numero_lote ||
      ' · Stock: ' || v_stock ||' · Estado: ' || estado_stock(v_stock));
  END resumen;

  -- =========================================================================
  -- FUNCION PUBLICA: consultas
  -- Control interno del estado del paquete.
  -- Tablas: ninguna.
  -- Esperado: despues de dos consultas exitosas = 2.
  -- =========================================================================

  FUNCTION consultas RETURN PLS_INTEGER IS
  BEGIN
    RETURN g_consultas;
  END consultas;

  -- =========================================================================
  -- PROCEDIMIENTO PUBLICO: reiniciar
  -- Control interno del estado del paquete.
  -- Tablas: ninguna.
  -- Esperado: contador de consultas = 0.
  -- =========================================================================

  PROCEDURE reiniciar IS
  BEGIN
    g_consultas := 0;
  END reiniciar;

END pkg_delta;
/


-- Identificacion del usuario y fecha de ejecucion.

SELECT USER,
       TO_CHAR(SYSTIMESTAMP AT TIME ZONE 'America/Bogota', 'DD/MM/YYYY HH24:MI:SS TZR') AS hora_colombia
  FROM dual;

-- ===========================================================================
-- VERIFICACION V1: ESTADO DEL PAQUETE
-- Esperado: PACKAGE y PACKAGE BODY, ambos VALID.
-- ===========================================================================

SELECT object_type, status
  FROM user_objects
 WHERE object_name = 'PKG_DELTA'
 ORDER BY object_type;



-- ===========================================================================
-- VERIFICACION V2: ELEMENTOS PUBLICOS Y SOBRECARGA
-- Esperado: 8 filas de subprogramas publicos.
-- RESUMEN aparece dos veces: OVERLOAD 1 y 2.
-- VALIDAR_LOTE no aparece porque es privado.
-- ===========================================================================

SELECT procedure_name, overload
  FROM user_procedures
 WHERE object_name = 'PKG_DELTA'
   AND procedure_name IS NOT NULL
 ORDER BY procedure_name, overload;

-- V3 · Intento de invocacion de un procedimiento privado.
-- ERROR A PROPOSITO.
-- Esperado: PLS-00302: component 'VALIDAR_LOTE' must be declared.
-- Está comentado para no generar errores durante la instalacion automatica.
-- Se debe ejecutar manualmente en SQL Commands. 

/*
DECLARE
  v_stock NUMBER;
BEGIN
  pkg_delta.validar_lote(1, 'L-2026-001', v_stock);
END;
/
*/




