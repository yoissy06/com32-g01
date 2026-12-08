/* ============================================================================
   COM32 · Proyecto integrador · Grupo 1 · Sistema de vacunacion Delta
   Script: 04_procedimientos.sql · Entrega E2
   Integrantes: Altamar Yoissy · Bohorquez Marcos
   Entorno: Oracle APEX (apex.oracle.com), SQL Workshop > SQL Scripts
   Contenido: 4 procedimientos con parametros IN, OUT e IN OUT, valor DEFAULT,
              excepciones propias, e invocacion posicional y nombrada
   ========================================================================== */

SET SERVEROUTPUT ON;

-- ===========================================================================
-- Excepciones propias compartidas (declaradas como variables de paquete
-- no aplica en bloque anonimo; se declaran dentro de cada subprograma)
-- ===========================================================================


-- PR01 · Registrar una vacunacion para un ciudadano
-- Regla: R02 (stock >= 0), R04 (solo personal_salud vacuna),
--        lote debe estar ACTIVO y no vencido
-- Parametros:
--   p_id              IN  NUMBER    -- ID del nuevo registro
--   p_ciudadano_id    IN  NUMBER    -- FK usuario (rol CIUDADANO)
--   p_personal_id     IN  NUMBER    -- FK usuario (rol PERSONAL_SALUD)
--   p_vacuna_id       IN  NUMBER    -- FK vacuna
--   p_numero_lote     IN  VARCHAR2  -- numero de lote
--   p_fecha           IN  DATE      -- fecha de aplicacion
--   p_dosis           IN  VARCHAR2  -- PRIMERA, SEGUNDA, TERCERA, REFUERZO, UNICA
--   p_observaciones   IN  VARCHAR2 DEFAULT NULL
--   p_id_generado     OUT NUMBER    -- devuelve el ID insertado

CREATE OR REPLACE PROCEDURE pr_registrar_vacunacion (
  p_id            IN  NUMBER,
  p_ciudadano_id  IN  NUMBER,
  p_personal_id   IN  NUMBER,
  p_vacuna_id     IN  NUMBER,
  p_numero_lote   IN  VARCHAR2,
  p_fecha         IN  DATE,
  p_dosis         IN  VARCHAR2,
  p_observaciones IN  VARCHAR2 DEFAULT NULL,
  p_id_generado   OUT NUMBER
) AS
  -- Excepciones propias
  e_ciudadano_inactivo   EXCEPTION;
  e_rol_invalido         EXCEPTION;
  e_lote_vencido         EXCEPTION;
  e_stock_insuficiente   EXCEPTION;

  v_estado_ciudadano  usuario.estado%TYPE;
  v_rol_personal      usuario.rol%TYPE;
  v_fecha_venc        inventario_lote.fecha_vencimiento%TYPE;
  v_stock             inventario_lote.stock_actual%TYPE;
  v_activo_lote       inventario_lote.activo%TYPE;
BEGIN
  -- Verificar que el ciudadano exista y este ACTIVO
  SELECT estado INTO v_estado_ciudadano
    FROM usuario
   WHERE id = p_ciudadano_id;

  IF v_estado_ciudadano = 'INACTIVO' THEN
    RAISE e_ciudadano_inactivo;
  END IF;

  -- Verificar que el responsable tenga rol PERSONAL_SALUD
  SELECT rol INTO v_rol_personal
    FROM usuario
   WHERE id = p_personal_id;

  IF v_rol_personal != 'PERSONAL_SALUD' THEN
    RAISE e_rol_invalido;
  END IF;

  -- Verificar estado y vencimiento del lote
  SELECT fecha_vencimiento, stock_actual, activo
    INTO v_fecha_venc, v_stock, v_activo_lote
    FROM inventario_lote
   WHERE vacuna_id = p_vacuna_id
     AND numero_lote = p_numero_lote;

  IF v_fecha_venc < SYSDATE OR v_activo_lote = 'INACTIVO' THEN
    RAISE e_lote_vencido;
  END IF;

  IF v_stock <= 0 THEN
    RAISE e_stock_insuficiente;
  END IF;

  -- Insertar registro de vacunacion
  INSERT INTO vacunacion (
    id, ciudadano_id, personal_salud_id, vacuna_id,
    numero_lote, fecha_aplicacion, dosis, observaciones, reacciones_adversas
  ) VALUES (
    p_id, p_ciudadano_id, p_personal_id, p_vacuna_id,
    p_numero_lote, p_fecha, p_dosis, p_observaciones, 'NO'
  );

  -- Descontar una unidad del stock del lote
  UPDATE inventario_lote
     SET stock_actual = stock_actual - 1
   WHERE vacuna_id = p_vacuna_id
     AND numero_lote = p_numero_lote;

  COMMIT;
  p_id_generado := p_id;

  DBMS_OUTPUT.PUT_LINE('PR01 · Vacunacion registrada. ID=' || p_id_generado);

EXCEPTION
  WHEN e_ciudadano_inactivo THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('PR01 · ERROR: El ciudadano con ID=' || p_ciudadano_id || ' esta INACTIVO.');
  WHEN e_rol_invalido THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('PR01 · ERROR: El usuario ID=' || p_personal_id || ' no tiene rol PERSONAL_SALUD.');
  WHEN e_lote_vencido THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('PR01 · ERROR: El lote ' || p_numero_lote || ' esta vencido o inactivo.');
  WHEN e_stock_insuficiente THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('PR01 · ERROR: El lote ' || p_numero_lote || ' no tiene stock disponible.');
  WHEN NO_DATA_FOUND THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('PR01 · ERROR: Ciudadano, personal o lote no encontrado.');
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('PR01 · ERROR inesperado: ' || SQLERRM);
    RAISE;
END pr_registrar_vacunacion;
/


-- PR02 · Actualizar el stock de un lote (IN OUT)
-- Regla: R02 (stock >= 0), R06 (stock <= cantidad_recibida)
-- Parametros:
--   p_vacuna_id    IN     NUMBER    -- identifica el lote
--   p_numero_lote  IN     VARCHAR2
--   p_cantidad     IN     NUMBER    -- unidades a restar (positivo) o sumar (negativo)
--   p_stock_nuevo  IN OUT NUMBER    -- entra con stock actual; sale con stock resultante

CREATE OR REPLACE PROCEDURE pr_actualizar_stock (
  p_vacuna_id    IN     NUMBER,
  p_numero_lote  IN     VARCHAR2,
  p_cantidad     IN     NUMBER,
  p_stock_nuevo  IN OUT NUMBER
) AS
  e_stock_negativo   EXCEPTION;
  e_stock_excedido   EXCEPTION;

  v_cant_recibida  inventario_lote.cantidad_recibida%TYPE;
BEGIN
  -- Leer stock y cantidad recibida actuales
  SELECT stock_actual, cantidad_recibida
    INTO p_stock_nuevo, v_cant_recibida
    FROM inventario_lote
   WHERE vacuna_id = p_vacuna_id
     AND numero_lote = p_numero_lote;

  p_stock_nuevo := p_stock_nuevo - p_cantidad;

  IF p_stock_nuevo < 0 THEN
    RAISE e_stock_negativo;
  END IF;

  IF p_stock_nuevo > v_cant_recibida THEN
    RAISE e_stock_excedido;
  END IF;

  UPDATE inventario_lote
     SET stock_actual = p_stock_nuevo
   WHERE vacuna_id = p_vacuna_id
     AND numero_lote = p_numero_lote;

  COMMIT;
  DBMS_OUTPUT.PUT_LINE('PR02 · Stock actualizado. Lote=' || p_numero_lote ||
                       ' Stock nuevo=' || p_stock_nuevo);

EXCEPTION
  WHEN e_stock_negativo THEN
    ROLLBACK;
    p_stock_nuevo := -1;
    DBMS_OUTPUT.PUT_LINE('PR02 · ERROR: El ajuste dejaria el stock en negativo.');
  WHEN e_stock_excedido THEN
    ROLLBACK;
    p_stock_nuevo := -2;
    DBMS_OUTPUT.PUT_LINE('PR02 · ERROR: El stock resultante superaria la cantidad recibida.');
  WHEN NO_DATA_FOUND THEN
    ROLLBACK;
    p_stock_nuevo := -3;
    DBMS_OUTPUT.PUT_LINE('PR02 · ERROR: Lote no encontrado.');
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('PR02 · ERROR inesperado: ' || SQLERRM);
    RAISE;
END pr_actualizar_stock;
/


-- PR03 · Cambiar estado de un usuario (IN OUT)
-- Regla: solo los valores ACTIVO/INACTIVO son validos (ya garantizado por CHECK,
--        pero se valida en el procedimiento tambien)
-- Parametros:
--   p_usuario_id    IN     NUMBER    -- ID del usuario a modificar
--   p_estado_nuevo  IN     VARCHAR2  -- ACTIVO o INACTIVO
--   p_estado_ant    IN OUT VARCHAR2  -- entra ignorado; sale con el estado anterior

CREATE OR REPLACE PROCEDURE pr_cambiar_estado_usuario (
  p_usuario_id    IN     NUMBER,
  p_estado_nuevo  IN     VARCHAR2,
  p_estado_ant    IN OUT VARCHAR2
) AS
  e_estado_invalido  EXCEPTION;
  e_mismo_estado     EXCEPTION;
BEGIN
  IF p_estado_nuevo NOT IN ('ACTIVO', 'INACTIVO') THEN
    RAISE e_estado_invalido;
  END IF;

  SELECT estado INTO p_estado_ant
    FROM usuario
   WHERE id = p_usuario_id;

  IF p_estado_ant = p_estado_nuevo THEN
    RAISE e_mismo_estado;
  END IF;

  UPDATE usuario
     SET estado = p_estado_nuevo
   WHERE id = p_usuario_id;

  COMMIT;
  DBMS_OUTPUT.PUT_LINE('PR03 · Usuario ID=' || p_usuario_id ||
                       ' estado cambiado de ' || p_estado_ant ||
                       ' a ' || p_estado_nuevo);

EXCEPTION
  WHEN e_estado_invalido THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('PR03 · ERROR: Estado invalido. Use ACTIVO o INACTIVO.');
  WHEN e_mismo_estado THEN
    DBMS_OUTPUT.PUT_LINE('PR03 · AVISO: El usuario ya tiene el estado ' || p_estado_nuevo || '.');
  WHEN NO_DATA_FOUND THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('PR03 · ERROR: Usuario con ID=' || p_usuario_id || ' no encontrado.');
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('PR03 · ERROR inesperado: ' || SQLERRM);
    RAISE;
END pr_cambiar_estado_usuario;
/


-- PR04 · Registrar un recordatorio para un ciudadano
-- Regla: el ciudadano debe existir y tener rol CIUDADANO
-- Parametros:
--   p_id              IN  NUMBER
--   p_ciudadano_id    IN  NUMBER
--   p_fecha_prog      IN  DATE
--   p_mensaje         IN  VARCHAR2
--   p_estado          IN  VARCHAR2 DEFAULT 'PENDIENTE'   <- valor DEFAULT
--   p_id_generado     OUT NUMBER

CREATE OR REPLACE PROCEDURE pr_registrar_recordatorio (
  p_id            IN  NUMBER,
  p_ciudadano_id  IN  NUMBER,
  p_fecha_prog    IN  DATE,
  p_mensaje       IN  VARCHAR2,
  p_estado        IN  VARCHAR2 DEFAULT 'PENDIENTE',
  p_id_generado   OUT NUMBER
) AS
  e_rol_invalido  EXCEPTION;
  v_rol           usuario.rol%TYPE;
BEGIN
  SELECT rol INTO v_rol
    FROM usuario
   WHERE id = p_ciudadano_id;

  IF v_rol != 'CIUDADANO' THEN
    RAISE e_rol_invalido;
  END IF;

  IF p_estado NOT IN ('PENDIENTE', 'ENVIADO', 'FALLIDO') THEN
    RAISE_APPLICATION_ERROR(-20001,
      'PR04 · Estado invalido: ' || p_estado ||
      '. Los valores permitidos son PENDIENTE, ENVIADO, FALLIDO.');
  END IF;

  INSERT INTO recordatorio (id, ciudadano_id, fecha_programada, mensaje, estado)
  VALUES (p_id, p_ciudadano_id, p_fecha_prog, p_mensaje, p_estado);

  COMMIT;
  p_id_generado := p_id;
  DBMS_OUTPUT.PUT_LINE('PR04 · Recordatorio registrado. ID=' || p_id_generado);

EXCEPTION
  WHEN e_rol_invalido THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('PR04 · ERROR: El usuario ID=' || p_ciudadano_id ||
                         ' no tiene rol CIUDADANO.');
  WHEN NO_DATA_FOUND THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('PR04 · ERROR: Ciudadano con ID=' || p_ciudadano_id || ' no encontrado.');
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('PR04 · ERROR inesperado: ' || SQLERRM);
    RAISE;
END pr_registrar_recordatorio;
/


-- ENTREGA 3: Bloque de demostracion deshabilitado.
-- Se conserva como referencia de la Entrega 2.
-- No se ejecuta durante la instalacion para evitar
-- modificaciones en los datos base de 02_datos.sql.
-- Las nuevas pruebas se realizaran en 10_pruebas.sql.

-- Demostracion posicional y nombrada
-- Se ejecuta sobre los datos de 02_datos.sql
/*
DECLARE
  v_id_gen    NUMBER;
  v_stock     NUMBER := 0;
  v_estado    VARCHAR2(10) := '';
BEGIN
  DBMS_OUTPUT.PUT_LINE('=== INVOCACIONES DE PRUEBA ===');

  -- PR01 · Invocacion POSICIONAL (caso exitoso)
  -- Ciudadano ID=15 (Sofia Rodriguez, ACTIVO), personal ID=3 (Diana Gomez),
  -- vacuna 1 lote L-2026-001 (stock=40, vence 2027-01-15), dosis UNICA
  DBMS_OUTPUT.PUT_LINE('-- PR01 posicional (caso exitoso) --');
  pr_registrar_vacunacion(
    16, 15, 3, 1, 'L-2026-001', DATE '2026-11-22', 'UNICA', NULL, v_id_gen
  );

  -- PR01 · Invocacion NOMBRADA (caso error: lote vencido L-2026-009, vence 2026-09-15)
  DBMS_OUTPUT.PUT_LINE('-- PR01 nombrada (caso error: lote vencido) --');
  pr_registrar_vacunacion(
    p_id           => 17,
    p_ciudadano_id => 12,
    p_personal_id  => 4,
    p_vacuna_id    => 9,
    p_numero_lote  => 'L-2026-009',
    p_fecha        => DATE '2026-11-22',
    p_dosis        => 'UNICA',
    p_id_generado  => v_id_gen
  );

  -- PR02 · Invocacion POSICIONAL (restar 5 unidades del lote L-2026-002, stock=80)
  DBMS_OUTPUT.PUT_LINE('-- PR02 posicional --');
  pr_actualizar_stock(2, 'L-2026-002', 5, v_stock);

  -- PR02 · Invocacion NOMBRADA (caso error: stock insuficiente, lote L-2026-005 stock=0)
  DBMS_OUTPUT.PUT_LINE('-- PR02 nombrada (caso error: stock insuficiente) --');
  pr_actualizar_stock(
    p_vacuna_id   => 5,
    p_numero_lote => 'L-2026-005',
    p_cantidad    => 1,
    p_stock_nuevo => v_stock
  );

  -- PR03 · Invocacion POSICIONAL (inactivar usuario ID=12)
  DBMS_OUTPUT.PUT_LINE('-- PR03 posicional --');
  pr_cambiar_estado_usuario(12, 'INACTIVO', v_estado);

  -- PR03 · Invocacion NOMBRADA (reactivar usuario ID=12)
  DBMS_OUTPUT.PUT_LINE('-- PR03 nombrada --');
  pr_cambiar_estado_usuario(
    p_usuario_id   => 12,
    p_estado_nuevo => 'ACTIVO',
    p_estado_ant   => v_estado
  );

  -- PR04 · Invocacion POSICIONAL (con DEFAULT en p_estado)
  DBMS_OUTPUT.PUT_LINE('-- PR04 posicional (estado DEFAULT) --');
  pr_registrar_recordatorio(16, 7, DATE '2026-12-28', 'Control vacunacion anual', 'PENDIENTE', v_id_gen);

  -- PR04 · Invocacion NOMBRADA (estado explicito ENVIADO)
  DBMS_OUTPUT.PUT_LINE('-- PR04 nombrada (estado explicito) --');
  pr_registrar_recordatorio(
    p_id           => 17,
    p_ciudadano_id => 8,
    p_fecha_prog   => DATE '2026-12-29',
    p_mensaje      => 'Recordatorio segunda dosis Pentavalente',
    p_estado       => 'ENVIADO',
    p_id_generado  => v_id_gen
  );

  DBMS_OUTPUT.PUT_LINE('=== FIN DE INVOCACIONES ===');
END;
/
*/