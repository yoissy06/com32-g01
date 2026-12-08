/* ============================================================================
   COM32 · Proyecto integrador · Grupo 1 · <Sistema de vacunacion Delta>
   Script: 03_validaciones.sql · Entrega E1
   Integrantes: <Altamar Yoissy> · <Bohorquez Marcos> 
   Entorno: Oracle APEX (apex.oracle.com), SQL Workshop > SQL Scripts
   Contenido: Bloques anónimos de validación, uno por regla de negocio (R01, R02…)
   ========================================================================== */

SET SERVEROUTPUT ON;

-- Un bloque por regla. Encima de cada bloque, tres líneas:
-- R0n · <regla del negocio en una frase>
-- Tablas: <tablas que lee o modifica>
-- Resultado esperado con 02_datos.sql: <valor exacto que muestra el bloque>

-- R01 · No se repite el documento de un usuario
-- Tablas: usuario
-- Resultado esperado con 02_datos.sql: 15 = 15 (OK)
DECLARE
  v_total     usuario.ID%TYPE;
  v_distintos usuario.ID%TYPE;
  c_valor_esperado CONSTANT PLS_INTEGER := 15;
BEGIN
  SELECT COUNT(*), COUNT(DISTINCT numero_documento) INTO v_total, v_distintos FROM usuario;
  DBMS_OUTPUT.PUT_LINE('R01 · usuarios=' || v_total || ' documentos_distintos=' || v_distintos ||
    CASE WHEN v_total = v_distintos THEN ' · OK' ELSE ' · FALLA' END);
  DBMS_OUTPUT.PUT_LINE ('Resultado esperado: ' || c_valor_esperado);
END;
/

-- R02 · El stock de un lote nunca es negativo (y existe el caso límite de stock en 0)
-- Tablas: inventario_lote
-- Resultado esperado con 02_datos.sql: lotes_con_stock_en_0=1
DECLARE
  v_en_cero PLS_INTEGER;
BEGIN
  SELECT COUNT(*) INTO v_en_cero FROM inventario_lote WHERE stock_actual = 0;
  DBMS_OUTPUT.PUT_LINE('R02 · lotes_con_stock_en_0=' || v_en_cero);
END;
/

-- R05 · No se repiten código de vacuna
-- Tablas: vacuna
-- Resultado esperado con 02_datos.sql: 15 = 15 (OK)
DECLARE
  v_total       PLS_INTEGER;
  v_cod_dist    PLS_INTEGER;
  
BEGIN
  SELECT COUNT(*), COUNT(DISTINCT codigo)
    INTO v_total, v_cod_dist FROM vacuna;
  DBMS_OUTPUT.PUT_LINE('R05 · vacunas=' || v_total || ' codigos=' || v_cod_dist ||
    CASE WHEN v_total = v_cod_dist THEN ' · OK' ELSE ' · FALLA' END);
END;
/

-- R06 · El stock actual nunca supera la cantidad recibida
-- Tablas: inventario_lote
-- Resultado esperado con 02_datos.sql: 0 lotes incumplen
DECLARE
  v_incumplen PLS_INTEGER;
BEGIN
  SELECT COUNT(*) INTO v_incumplen FROM inventario_lote WHERE stock_actual > cantidad_recibida;
  DBMS_OUTPUT.PUT_LINE('R06 · lotes_que_incumplen=' || v_incumplen);
END;
/
