/* ============================================================================
   COM32 · Proyecto integrador · Grupo 1 · <Sistema de vacunacion Delta>
   Script: 01_esquema.sql · Entrega E1
   Integrantes: <Altamar Yoissy> · <Bohorquez Marcos> 
   Entorno: Oracle APEX (apex.oracle.com), SQL Workshop > SQL Scripts
   Contenido: CREATE TABLE con PK, FK, NOT NULL, UNIQUE, CHECK y DEFAULT, en orden ejecutable
   ========================================================================== */

-- Una sección por tabla, en orden de dependencia: primero las que no tienen FK.
-- Nombres de restricción: pk_<tabla>, fk_<hija>_<padre>, uq_<tabla>_<col>, ck_<tabla>_<col>.

-- <Tabla padre> usuario: Guarda los usuarios con distincion de rol.
CREATE TABLE usuario (
  id                NUMBER(6)     CONSTRAINT pk_usuario PRIMARY KEY,
  numero_documento  VARCHAR2(20)  NOT NULL CONSTRAINT uq_usuario_numdoc UNIQUE,
  tipo_documento    VARCHAR2(5)   NOT NULL CONSTRAINT ck_usuario_tipodoc CHECK (tipo_documento IN ('RC','TI','CC','CE','PA')),
  nombre            VARCHAR2(60)  NOT NULL,
  apellido          VARCHAR2(60)  NOT NULL,
  email             VARCHAR2(100) NOT NULL CONSTRAINT uq_usuario_email UNIQUE,
  contrasena        VARCHAR2(200) NOT NULL,
  telefono          VARCHAR2(20),
  estado            VARCHAR2(10)  DEFAULT 'ACTIVO' NOT NULL CONSTRAINT ck_usuario_estado CHECK (estado IN ('ACTIVO','INACTIVO')),
  fecha_nacimiento  DATE          NOT NULL,
  genero            VARCHAR2(10) CONSTRAINT ck_usuario_genero CHECK (genero IN ('MASCULINO','FEMENINO','OTRO')),
  direccion         VARCHAR2(150),
  rol               VARCHAR2(15)  NOT NULL CONSTRAINT ck_usuario_rol CHECK (rol IN ('ADMINISTRADOR','PERSONAL_SALUD','CIUDADANO')),
  cargo             VARCHAR2(60)
);

-- <Tabla padre> vacuna: Guarda las vacunas, no permite que se borren registros por seguridad, solo permite inactivacion. 
CREATE TABLE vacuna (
  id                          NUMBER(6)    CONSTRAINT pk_vacuna PRIMARY KEY,
  codigo                      VARCHAR2(20) NOT NULL CONSTRAINT uq_vacuna_codigo UNIQUE,
  nombre                      VARCHAR2(80) NOT NULL,
  fabricante                  VARCHAR2(80) NOT NULL,
  dosis_totales               NUMBER(2)    NOT NULL CONSTRAINT ck_vacuna_dosistotales CHECK (dosis_totales > 0),
  via_administracion          VARCHAR2(15) CONSTRAINT ck_vacuna_via CHECK (via_administracion IN ('ORAL','INTRAMUSCULAR','SUBCUTANEA','INTRADERMICA')),
  temperatura_almacenamiento  NUMBER(4,1),
  estado                      VARCHAR2(10) DEFAULT 'ACTIVA' NOT NULL CONSTRAINT ck_vacuna_estado CHECK (estado IN ('ACTIVA','INACTIVA'))
);


-- <Tabla hija> esquema_vacunacion: aquí se almacenan las dosis que deben aplicarse por cada vacuna. 
CREATE TABLE esquema_vacunacion (
  id                       NUMBER(6)    CONSTRAINT pk_esquemavac PRIMARY KEY,
  vacuna_id                NUMBER(6)    NOT NULL CONSTRAINT fk_esquemavac_vacuna REFERENCES vacuna (id),
  dosis_numero             VARCHAR2(10) NOT NULL CONSTRAINT ck_esquemavac_dosis CHECK (dosis_numero IN ('PRIMERA','SEGUNDA','TERCERA','REFUERZO','UNICA')),
  edad_minima_aplicacion   NUMBER(4),
  edad_maxima_aplicacion   NUMBER(4),
  unidad_tiempo_edad       VARCHAR2(10) CONSTRAINT ck_esquemavac_unidad CHECK (unidad_tiempo_edad IN ('AÑOS','MESES','SEMANAS','DIAS')),
  intervalo_dias           NUMBER(5),
  criterio_calculo         VARCHAR2(15) CONSTRAINT ck_esquemavac_criterio CHECK (criterio_calculo IN ('POR_EDAD','POR_INTERVALO')),
  observaciones            VARCHAR2(300)
);


-- <Tabla hija> recordatorio: almacena los recordarios para siguientes aplicaciones de vacuna. 
CREATE TABLE recordatorio (
  id                 NUMBER(6)     CONSTRAINT pk_recordatorio PRIMARY KEY,
  ciudadano_id       NUMBER(6)     NOT NULL CONSTRAINT fk_recordatorio_ciudadano REFERENCES usuario (id),
  fecha_programada   DATE          NOT NULL,
  mensaje            VARCHAR2(300) NOT NULL,
  estado             VARCHAR2(10)  DEFAULT 'PENDIENTE' NOT NULL CONSTRAINT ck_recordatorio_estado CHECK (estado IN ('PENDIENTE','ENVIADO','FALLIDO')),
  fecha_envio        DATE
);

-- <Tabla hija> auditoria: guarda las acciones que se realicen en el sistema. 
CREATE TABLE auditoria (
  id               NUMBER(6)     CONSTRAINT pk_auditoria PRIMARY KEY,
  usuario_id       NUMBER(6)     NOT NULL CONSTRAINT fk_auditoria_usuario REFERENCES usuario (id),
  tipo_accion      VARCHAR2(10)  NOT NULL CONSTRAINT ck_auditoria_tipo CHECK (tipo_accion IN ('CREAR','EDITAR','ELIMINAR','CONSULTAR')),
  tabla_afectada   VARCHAR2(30)  NOT NULL,
  fecha_accion DATE DEFAULT (CAST(CURRENT_TIMESTAMP AT TIME ZONE 'America/Bogota' AS DATE)) NOT NULL,
  datos_anteriores VARCHAR2(500),
  datos_nuevos     VARCHAR2(500)
);

-- <Tabla hija> inventario_lote:  entidad débil de vacuna (PK compuesta)
CREATE TABLE inventario_lote (
  vacuna_id          NUMBER(6)    NOT NULL CONSTRAINT fk_inventariolote_vacuna REFERENCES vacuna(id),
  numero_lote        VARCHAR2(20) NOT NULL,
  cantidad_recibida  NUMBER(6)    NOT NULL CONSTRAINT ck_inventariolote_cantidad CHECK (cantidad_recibida > 0),
  stock_actual       NUMBER(6)    NOT NULL CONSTRAINT ck_inventariolote_stock CHECK (stock_actual >= 0),
  fecha_vencimiento  DATE         NOT NULL,
  activo             VARCHAR2(10) DEFAULT 'ACTIVO' NOT NULL CONSTRAINT ck_inventariolote_activo CHECK (activo IN ('ACTIVO', 'INACTIVO')),
  CONSTRAINT pk_inventariolote PRIMARY KEY (vacuna_id, numero_lote),
  CONSTRAINT ck_inventariolote_stockmax CHECK (stock_actual <= cantidad_recibida)
);

-- <Tabla hija> vacunacion: asociativa N:M entre ciudadano y personal_salud, referencia al lote aplicado. 
CREATE TABLE vacunacion (
  id                   NUMBER(6)    CONSTRAINT pk_vacunacion PRIMARY KEY,
  ciudadano_id         NUMBER(6)    NOT NULL CONSTRAINT fk_vacunacion_ciudadano REFERENCES usuario (id),
  personal_salud_id    NUMBER(6)    NOT NULL CONSTRAINT fk_vacunacion_personal REFERENCES usuario (id),
  vacuna_id            NUMBER(6)    NOT NULL,
  numero_lote          VARCHAR2(20) NOT NULL,
  fecha_aplicacion     DATE         NOT NULL,
  dosis                VARCHAR2(10) CONSTRAINT ck_vacunacion_dosis CHECK (dosis IN ('PRIMERA','SEGUNDA','TERCERA','REFUERZO','UNICA')),
  observaciones        VARCHAR2(300),
  reacciones_adversas VARCHAR2(2) DEFAULT 'NO' NOT NULL CONSTRAINT ck_vacunacion_reaccion CHECK (reacciones_adversas IN ('SI', 'NO')),
  CONSTRAINT fk_vacunacion_lote FOREIGN KEY (vacuna_id, numero_lote) REFERENCES inventario_lote (vacuna_id, numero_lote)
);
