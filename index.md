---
title: Sistema de vacunación Delta — Manual técnico
---

# Sistema de vacunación Delta

**COM32 · Programación en Base de Datos · 2026-III · Proyecto integrador · Entrega 3**  
Institución Universitaria de Barranquilla · Docente: Kevin Erney De Alba Pomárico

## Portada

| Campo | Información |
| --- | --- |
| Grupo | 01 |
| Integrantes | Yoissy Altamar Jiménez · Marcos Bohórquez Castro |
| Negocio | Registro y seguimiento digital del esquema de vacunación en Barranquilla (Sistema de vacunación Delta) |
| Workspace APEX | unibarranquilla_database |
| Usuarios de GitHub | yoissy06 · itHanslee |
| Repositorio | [com32-g01](https://github.com/yoissy06/com32-g01) |
| Manual publicado | [GitHub Pages](https://yoissy06.github.io/com32-g01/) |
| Commit evaluado | [Consultar historial de commits](https://github.com/yoissy06/com32-g01/commits/main/) | 

## 1. El negocio

### 1.1. Qué hace el negocio

El sistema de vacunación Delta es una plataforma para el registro y seguimiento del esquema de vacunación de las personas en la ciudad de Barranquilla. Hoy ese seguimiento se hace mayormente por medio de carné físico y con registros propios de cada centro de salud; el personal de salud anota a mano la vacuna aplicada, la fecha y el responsable, y las personas dependen del carné en papel para saber qué dosis faltan.

### 1.2. Qué resuelve el sistema

El sistema de vacunación Delta apoya las decisiones que se presentan día a día en el proceso de registro de vacunación: qué dosis le corresponde o le falta a un ciudadano según su esquema, si un lote tiene existencias y no está vencido antes de aplicarlo, y qué recordatorios deben programarse. Evita errores comunes como registrar a dos usuarios con el mismo número de documento, dos vacunas con el mismo código, un stock de lote en cifras negativas o superior a la cantidad recibida, y que alguien que no tiene el rol de personal_salud aparezca como responsable de vacunación. El cumplimiento de estas reglas se garantiza mediante la base de datos de Oracle, haciendo uso de restricciones y bloques de validación en la entrega 1, y mediante subprogramas, cursores y disparadores en entregas posteriores.

| Proceso del negocio | Datos que genera | Tablas donde se guardan |
| --- | --- | --- |
| Registro y aplicación de una vacuna a un ciudadano | Ciudadano, vacuna, lote, fecha de aplicación, profesional responsable. | usuario, vacuna, inventario_lote, vacunacion |
| Control del inventario de vacunas por lote | Cantidad recibida, stock actual, fecha de vencimiento. | vacuna, inventario_lote |
| Programación y envío de recordatorios según el esquema de vacunación | Dosis pendiente, fecha programada, estado del envío. | esquema_vacunacion, recordatorio |

### 1.3. Problema y justificación

El seguimiento del esquema de vacunación en Colombia presenta limitaciones que dificultan conocer qué dosis tiene una persona. Según Asprilla (2025), el portal MiVacuna solo cuenta con registros de vacunación desde el año 2010, mientras que el Ministerio de Salud (Programa Ampliado de Inmunizaciones, s. f.) informa que el PAIWEB solo registra dosis aplicadas desde 2013. En ambos casos, los registros anteriores a esa fecha son inaccesibles de manera digital. Además, las IPS vacunadoras son las responsables de registrar la información, y cuando una dosis no aparece en el sistema, las personas deben acudir personalmente para que la registren, por lo que el carné físico sigue siendo una evidencia necesaria.

Resolver este problema desde la base de datos es conveniente porque las reglas protegen la integridad de la información y estas deben cumplirse sin importar qué aplicación o persona escriba los datos. Si estas reglas dependen exclusivamente de la interfaz, un registro erróneo puede entrar por otra vía. Al implementarlas con restricciones, bloques de validación y disparadores, el historial queda íntegro y consultable, y facilita identificar las dosis pendientes de cada ciudadano.

### Objetivos

| Objetivo | Enunciado medible | Entrega |
| --- | --- | --- |
| General | Desarrollar la capa PL/SQL del Sistema de vacunación Delta que respalde el registro, la consulta y la trazabilidad del proceso de vacunación, mediante restricciones, bloques de validación, subprogramas, paquetes y disparadores. | Final |
| Específico 1 | Implementar el esquema relacional mediante tablas, llaves primarias y foráneas, restricciones CHECK y UNIQUE, que soporte el registro de usuarios, vacunas, inventario y vacunaciones. | E1 |
| Específico 2 | Programar procedimientos, funciones, cursores y manejo de excepciones para registrar vacunaciones y recordatorios, consultar historiales y controlar las existencias del inventario de vacunas. | E2 |
| Específico 3 | Integrar las operaciones del negocio en un paquete PL/SQL con elementos públicos y privados, estado y sobrecarga, e implementar disparadores que validen el responsable de una vacunación, normalicen las observaciones y registren automáticamente los cambios realizados. | Final |

## 2. Modelo de datos

### 2.1. Diagrama relacional

![Modelo relacional del Sistema de vacunación Delta](img/p03_01.png)

*Modelo relacional del Sistema de vacunación Delta.*

| Relación | Tablas | Tipo | Cómo se implementa |
| --- | --- | --- | --- |
| 1:N | Usuario (personal_salud) → vacunacion | 1:N | FK vacunacion.personal_salud_id → usuario.id |
| 1:N | Usuario (ciudadano) → vacunacion, recordatorio | 1:N | FK vacunacion.ciudadano_id, recordatorio.ciudadano_id → usuario.id |
| 1:N | Usuario → auditoria | 1:N | auditoria.usuario_id → usuario.id |
| 1:N | Vacuna → inventario_lote, esquema_vacunacion | 1:N | FK inventario_lote.vacuna_id, esquema_vacunacion.vacuna_id → vacuna.id |
| 1:N | inventario_lote → vacunacion | 1:N | FK compuesta vacunacion(vacuna_id, numero_lote) → inventario_lote(vacuna_id, numero_lote) |
| N:M | Usuario (ciudadano) – usuario (personal_salud) | N:M | Tabla intermedia vacunacion, con FK compuesta hacia inventario_lote |
| Entidad débil | Vacuna → inventario_lote | Identificadora | PK compuesta (vacuna_id, numero_lote), incluye la llave de la tabla dueña |
| Trazabilidad | Vacunacion → bitacora_vacunacion | Asociación lógica | trg_vacunacion_auditar. La columna clave conserva el identificador sin FK física. |

### 2.2. Diccionario de datos

#### usuario

| Tabla | Columna | Tipo | Restricción | Para qué sirve |
| --- | --- | --- | --- | --- |
| usuario | id | NUMBER(6) | PK | Identifica al usuario |
| usuario | numero_documento | VARCHAR2(20) | NOT NULL, UNIQUE (uq_usuario_numdoc) | Evita usuarios duplicados |
| usuario | tipo_documento | VARCHAR2(5) | NOT NULL, CHECK IN ('RC','TI','CC','CE','PA') | Tipo de documento |
| usuario | nombre | VARCHAR2(60) | NOT NULL | Nombre del usuario |
| usuario | apellido | VARCHAR2(60) | NOT NULL | Apellido del usuario |
| usuario | email | VARCHAR2(100) | NOT NULL, UNIQUE | Identifica la cuenta de acceso |
| usuario | contrasena | VARCHAR2(200) | NOT NULL | Credencial de acceso |
| usuario | telefono | VARCHAR2(20) | — | Dato de contacto |
| usuario | estado | VARCHAR2(10) | DEFAULT 'ACTIVO', CHECK IN ('ACTIVO','INACTIVO'), NOT NULL | Habilita o deshabilita el acceso |
| usuario | fecha_nacimiento | DATE | NOT NULL | Edad del ciudadano, base del esquema de vacunación |
| usuario | genero | VARCHAR2(10) | CHECK IN ('MASCULINO','FEMENINO','OTRO') | Dato demográfico |
| usuario | direccion | VARCHAR2(150) | — | Dato de contacto |
| usuario | rol | VARCHAR2(15) | NOT NULL, CHECK IN ('ADMINISTRADOR','PERSONAL_SALUD','CIUDADANO') | Controla el acceso por rol |
| usuario | cargo | VARCHAR2(60) | — | Aplica al personal de salud |

#### vacuna

| Tabla | Columna | Tipo | Restricción | Para qué sirve |
| --- | --- | --- | --- | --- |
| vacuna | id | NUMBER(6) | PK | Identifica la vacuna |
| vacuna | codigo | VARCHAR2(20) | NOT NULL, UNIQUE (uq_vacuna_codigo) | Evita vacunas duplicadas en el catálogo |
| vacuna | nombre | VARCHAR2(80) | NOT NULL | Nombre comercial; puede repetirse entre fabricantes distintos |
| vacuna | fabricante | VARCHAR2(80) | NOT NULL | Laboratorio fabricante |
| vacuna | dosis_totales | NUMBER(2) | NOT NULL, CHECK > 0 | Número de dosis del esquema completo |
| vacuna | via_administracion | VARCHAR2(15) | CHECK IN ('ORAL','INTRAMUSCULAR','SUBCUTANEA','INTRADERMICA') | Cómo se aplica |
| vacuna | temperatura_almacenamiento | NUMBER(4,1) | — | Condición de conservación |
| vacuna | estado | VARCHAR2(10) | DEFAULT 'ACTIVA', CHECK IN ('ACTIVA','INACTIVA'), NOT NULL | La vacuna no se elimina, se inactiva |

#### inventario_lote

| Tabla | Columna | Tipo | Restricción | Para qué sirve |
| --- | --- | --- | --- | --- |
| inventario_lote | vacuna_id | NUMBER(6) | PK compuesta, FK → vacuna(id), NOT NULL | A qué vacuna pertenece el lote |
| inventario_lote | numero_lote | VARCHAR2(20) | PK compuesta, NOT NULL | Identifica el lote junto con vacuna_id |
| inventario_lote | cantidad_recibida | NUMBER(6) | NOT NULL, CHECK > 0 | Unidades recibidas del lote |
| inventario_lote | stock_actual | NUMBER(6) | NOT NULL, CHECK >= 0 y <= cantidad_recibida | Existencias disponibles |
| inventario_lote | fecha_vencimiento | DATE | NOT NULL | Controla el vencimiento del lote |
| inventario_lote | activo | VARCHAR2(10) | DEFAULT 'ACTIVO', CHECK IN ('ACTIVO','INACTIVO'), NOT NULL | Si el lote sigue disponible para aplicar |

#### esquema_vacunacion

| Tabla | Columna | Tipo | Restricción | Para qué sirve |
| --- | --- | --- | --- | --- |
| esquema_vacunacion | id | NUMBER(6) | PK | Identifica la regla del esquema |
| esquema_vacunacion | vacuna_id | NUMBER(6) | NOT NULL, FK → vacuna(id) | A qué vacuna aplica |
| esquema_vacunacion | dosis_numero | VARCHAR2(10) | NOT NULL, CHECK IN ('PRIMERA','SEGUNDA','TERCERA','REFUERZO','UNICA') | Qué dosis del esquema es |
| esquema_vacunacion | edad_minima_aplicacion | NUMBER(4) | — | Edad mínima permitida |
| esquema_vacunacion | edad_maxima_aplicacion | NUMBER(4) | — | Edad máxima recomendada |
| esquema_vacunacion | unidad_tiempo_edad | VARCHAR2(10) | CHECK IN ('AÑOS','MESES','SEMANAS','DIAS') | Unidad de las edades |
| esquema_vacunacion | intervalo_dias | NUMBER(5) | — | Días mínimos desde la dosis anterior |
| esquema_vacunacion | criterio_calculo | VARCHAR2(15) | CHECK IN ('POR_EDAD','POR_INTERVALO') | Cómo se calcula si la dosis está pendiente |
| esquema_vacunacion | observaciones | VARCHAR2(300) | — | Notas del esquema |

#### vacunacion

| Tabla | Columna | Tipo | Restricción | Para qué sirve |
| --- | --- | --- | --- | --- |
| vacunacion | id | NUMBER(6) | PK | Identifica el registro de aplicación |
| vacunacion | ciudadano_id | NUMBER(6) | NOT NULL, FK → usuario(id) | A quién se le aplicó |
| vacunacion | personal_salud_id | NUMBER(6) | NOT NULL, FK → usuario(id) | Quién la aplicó |
| vacunacion | vacuna_id | NUMBER(6) | FK compuesta con numero_lote → inventario_lote | Vacuna del lote |
| vacunacion | numero_lote | VARCHAR2(20) | FK compuesta con vacuna_id → inventario_lote | Lote del que salió la dosis |
| vacunacion | fecha_aplicacion | DATE | NOT NULL | Fecha del evento |
| vacunacion | dosis | VARCHAR2(10) | CHECK IN ('PRIMERA','SEGUNDA','TERCERA','REFUERZO','UNICA') | Qué dosis se aplicó |
| vacunacion | observaciones | VARCHAR2(300) | — | Notas clínicas |
| vacunacion | reacciones_adversas | VARCHAR2(2) | NOT NULL, DEFAULT 'NO', CHECK IN ('SI','NO') | Si hubo reacción |

#### recordatorio

| Tabla | Columna | Tipo | Restricción | Para qué sirve |
| --- | --- | --- | --- | --- |
| recordatorio | id | NUMBER(6) | PK | Identifica el recordatorio |
| recordatorio | ciudadano_id | NUMBER(6) | NOT NULL, FK → usuario(id) | A quién se notifica |
| recordatorio | fecha_programada | DATE | NOT NULL | Cuándo debe enviarse |
| recordatorio | mensaje | VARCHAR2(300) | NOT NULL | Contenido del aviso |
| recordatorio | estado | VARCHAR2(10) | NOT NULL, DEFAULT 'PENDIENTE', CHECK IN ('PENDIENTE','ENVIADO','FALLIDO') | Estado del envío |
| recordatorio | fecha_envio | DATE | — | Cuándo se envió realmente |

#### auditoria

| Tabla | Columna | Tipo | Restricción | Para qué sirve |
| --- | --- | --- | --- | --- |
| auditoria | id | NUMBER(6) | PK | Identifica el registro de auditoría |
| auditoria | usuario_id | NUMBER(6) | NOT NULL, FK → usuario(id) | Quién hizo la acción |
| auditoria | tipo_accion | VARCHAR2(10) | NOT NULL, CHECK IN ('CREAR','EDITAR','ELIMINAR','CONSULTAR') | Qué se hizo |
| auditoria | tabla_afectada | VARCHAR2(30) | NOT NULL | Sobre qué tabla |
| auditoria | fecha_accion | DATE | NOT NULL, DEFAULT fecha/hora actual (America/Bogota) | Cuándo ocurrió |
| auditoria | datos_anteriores | VARCHAR2(500) | — | Estado antes del cambio |
| auditoria | datos_nuevos | VARCHAR2(500) | — | Estado después del cambio |

#### bitacora_vacunacion

| Tabla | Columna | Tipo | Restricción | Para qué sirve |
| --- | --- | --- | --- | --- |
| bitacora_vacunacion | id | NUMBER | PK, GENERATED ALWAYS AS IDENTITY | Identifica automáticamente cada entrada de auditoría |
| bitacora_vacunacion | operacion | VARCHAR2(10) | NOT NULL, CHECK IN ('INSERT','UPDATE','DELETE') | Identifica la operación realizada |
| bitacora_vacunacion | clave | NUMBER(6) | NOT NULL | Identifica la vacunación afectada |
| bitacora_vacunacion | datos_antes | CLOB | — | Valores anteriores en formato JSON |
| bitacora_vacunacion | datos_despues | CLOB | — | Valores posteriores en formato JSON |
| bitacora_vacunacion | usuario | VARCHAR2(255) | NOT NULL | Usuario de ejecución |
| bitacora_vacunacion | fecha_accion | TIMESTAMP WITH TIME ZONE | NOT NULL, DEFAULT SYSTIMESTAMP AT TIME ZONE 'America/Bogota' | Fecha y hora de la operación con zona horaria |

### 2.3. Normalización

El esquema está en la forma normal 3FN, ya que cada tabla tiene una llave primaria que determina de manera funcional las demás columnas; no hay dependencias transitivas. Se desnormalizó intencionalmente la jerarquía de usuario (administrador/personal_salud/ciudadano) del diagrama de clases al agruparlas en una sola tabla con una columna de distinción por rol, en lugar de cuatro tablas con relación 1:1; así se evitan joins adicionales en cada consulta de autenticación.

La incorporación de la tabla bitacora_vacunacion no modifica la estructura normalizada de las siete tablas operativas del sistema. Esta tabla almacena intencionalmente una representación histórica de los registros de vacunación en formato JSON, permitiendo consultar los datos anteriores y posteriores a cada modificación. La ausencia de una llave foránea hacia la tabla vacunacion permite conservar la trazabilidad incluso después de eliminar el registro original.

## 3. Catálogo de reglas de negocio

| Regla | Enunciado | Tablas | Implementada en | Script | Entrega | Responsable |
| --- | --- | --- | --- | --- | --- | --- |
| R01 | No se puede repetir el número de documento de un usuario. | usuario | UNIQUE (uq_usuario_numdoc) | 01_esquema.sql | E1 | Yoissy Altamar |
| R02 | El stock actual de un lote nunca debe ser negativo. | inventario_lote | CHECK (ck_inventariolote_stock), PR01 y PR02, validación de pkg_delta. | 01_esquema.sql, 04_procedimientos.sql, 08_paquete.sql | E1, E2 y Final | Marcos Bohórquez |
| R03 | No se puede eliminar una vacuna del catálogo, solo inactivarla. | vacuna | trg_vacuna_no_eliminar impide DELETE. | 09_disparadores.sql | Final | Marcos Bohórquez |
| R04 | Solo un usuario con el rol personal_salud puede quedar como responsable de una vacunación. | usuario, vacunacion | pr_registrar_vacunacion, pkg_delta.responsable_valido y trg_vacunacion_validar BEFORE INSERT OR UPDATE. | 04_procedimientos.sql, 08_paquete.sql, 09_disparadores.sql | E2 y Final | Yoissy Altamar |
| R05 | No se pueden registrar dos vacunas con el mismo código. | vacuna | UNIQUE (uq_vacuna_codigo) | 01_esquema.sql | E1 | Yoissy Altamar |
| R06 | El stock actual de un lote nunca puede superar la cantidad recibida. | inventario_lote | CHECK (ck_inventariolote_stockmax), pr_actualizar_stock y validación de pkg_delta. | 01_esquema.sql, 04_procedimientos.sql, 08_paquete.sql | E1, E2 y Final | Marcos Bohórquez |
| R07 | El responsable de una vacunación debe existir y tener rol PERSONAL_SALUD antes de registrar. | usuario, vacunacion | FK (fk_vacunacion_personal), pr_registrar_vacunacion, pkg_delta.responsable_valido y trg_vacunacion_validar. | 01_esquema.sql, 04_procedimientos.sql, 08_paquete.sql, 09_disparadores.sql | E1, E2 y Final | Yoissy Altamar |
| R08 | Un lote vencido o inactivo no puede usarse en una nueva vacunación. | inventario_lote | pr_registrar_vacunacion | 04_procedimientos.sql | E2 | Yoissy Altamar |
| R09 | Solo un usuario con rol CIUDADANO puede recibir un recordatorio. | usuario, recordatorio | pr_registrar_recordatorio | 04_procedimientos.sql | E2 | Marcos Bohórquez |
| R10 | El estado de un usuario solo puede ser ACTIVO o INACTIVO. | usuario | CHECK (ck_usuario_estado) y pr_cambiar_estado_usuario. | 01_esquema.sql, 04_procedimientos.sql | E1 y E2 | Yoissy Altamar |

## 4. Bloques de validación

| Regla | Técnicas PL/SQL | Resultado esperado | Resultado obtenido |
| --- | --- | --- | --- |
| R01 | Bloque anónimo, SELECT COUNT, variable PLS_INTEGER | 15 usuarios = 15 documentos distintos | usuarios=15, documentos_distintos=15, OK |
| R02 | Bloque anónimo, SELECT COUNT con condición | 1 lote con stock_actual = 0 | lotes_con_stock_en_0=1 |
| R05 | Bloque anónimo, SELECT COUNT, DISTINCT | 15 vacunas = 15 códigos | vacunas=15, codigos=15, OK |
| R06 | Bloque anónimo, SELECT COUNT con condición | 0 lotes con stock_actual > cantidad_recibida | lotes_que_incumplen=0 |

### 4.1. Salida obtenida

```text
R01 · usuarios=15 documentos_distintos=15 · OK
Resultado esperado: 15
R02 · lotes_con_stock_en_0=1
R05 · vacunas=15 codigos=15 · OK
R06 · lotes_que_incumplen=0
```

## 5. Subprogramas

| Nombre | Tipo | Parámetros (modo y tipo) | Devuelve | Excepciones | Ejemplo de invocación |
| --- | --- | --- | --- | --- | --- |
| pr_registrar_vacunacion | Procedimiento | p_id IN NUMBER; p_ciudadano_id IN NUMBER; p_personal_id IN NUMBER; p_vacuna_id IN NUMBER; p_numero_lote IN VARCHAR2; p_fecha IN DATE; p_dosis IN VARCHAR2; p_observaciones IN VARCHAR2 DEFAULT NULL; p_id_generado OUT NUMBER | p_id_generado con el ID insertado | e_ciudadano_inactivo, e_rol_invalido, e_lote_vencido, e_stock_insuficiente, NO_DATA_FOUND | `pr_registrar_vacunacion(16, 15, 3, 1, 'L-2026-001', DATE '2026-11-22', 'UNICA', NULL, v_id);` |
| pr_actualizar_stock | Procedimiento | p_vacuna_id IN NUMBER; p_numero_lote IN VARCHAR2; p_cantidad IN NUMBER; p_stock_nuevo IN OUT NUMBER | p_stock_nuevo con el stock resultante | e_stock_negativo, e_stock_excedido, NO_DATA_FOUND | `pr_actualizar_stock(2, 'L-2026-002', 5, v_stock);` |
| pr_cambiar_estado_usuario | Procedimiento | p_usuario_id IN NUMBER; p_estado_nuevo IN VARCHAR2; p_estado_ant IN OUT VARCHAR2 | Estado anterior mediante p_estado_ant | e_estado_invalido, e_mismo_estado, NO_DATA_FOUND, WHEN OTHERS | `pr_cambiar_estado_usuario(12, 'INACTIVO', v_estado);` |
| pr_registrar_recordatorio | Procedimiento | p_id IN NUMBER; p_ciudadano_id IN NUMBER; p_fecha_prog IN DATE; p_mensaje IN VARCHAR2; p_estado IN VARCHAR2 DEFAULT 'PENDIENTE'; p_id_generado OUT NUMBER | p_id_generado con ID insertado | e_rol_invalido, RAISE_APPLICATION_ERROR(-20001), NO_DATA_FOUND | `pr_registrar_recordatorio(p_id => 17, p_ciudadano_id => 8, p_fecha_prog => DATE '2026-12-29', p_mensaje => 'Recordatorio', p_estado => 'ENVIADO', p_id_generado => v_id);` |
| fn_stock_disponible | Función | p_vacuna_id IN NUMBER; p_numero_lote IN VARCHAR2 | NUMBER: stock actual del lote; NULL si no existe | NO_DATA_FOUND, TOO_MANY_ROWS, WHEN OTHERS con registro y propagación | `SELECT fn_stock_disponible(1, 'L-2026-001') FROM dual;` |
| fn_total_vacunaciones_ciudadano | Función | p_ciudadano_id IN NUMBER | NUMBER: total de vacunaciones; NULL si el ciudadano no existe | NO_DATA_FOUND, e_rol_invalido (ORA-20003), WHEN OTHERS | `SELECT fn_total_vacunaciones_ciudadano(7) FROM dual;` |

Para la entrega final se conserva la definición de los cuatro procedimientos de la entrega 2. El bloque de demostración de las invocaciones posicionales y nombradas se mantiene comentado en `04_procedimientos.sql`, con el propósito de evitar alteraciones en los datos iniciales durante la instalación. Las funciones de consulta se mantienen operativas y se reutilizan desde el paquete del negocio. Las pruebas de aceptación de la entrega final se centralizan en `10_pruebas.sql`.

## 6. Cursores y manejo de excepciones

| Cursor | Explícito o FOR | Qué recorre | Reporte |
| --- | --- | --- | --- |
| c_vacunaciones | Explícito con parámetro (OPEN/FETCH/CLOSE) | JOIN vacunacion + vacuna filtrado por ciudadano_id | Lista de vacunas aplicadas a un ciudadano: nombre de vacuna, lote, dosis, fecha y reacción adversa |
| Cursor FOR | FOR | JOIN inventario_lote + vacuna donde stock_actual < 30 | Lotes con stock bajo: nombre de vacuna, número de lote, stock actual, fecha de vencimiento y estado |

| Excepción | Predefinida o del usuario | Dónde se lanza | Mensaje para el usuario |
| --- | --- | --- | --- |
| NO_DATA_FOUND | Predefinida | SELECT INTO del ciudadano inexistente ID=999 | Ciudadano ID=999 no existe en el sistema. |
| e_ciudadano_sin_vacunaciones | Del usuario | Ciudadano ID=14 sin vacunaciones del 1 de octubre al 31 de diciembre de 2026 | El ciudadano ID=14 no tiene vacunaciones registradas en el periodo consultado. |
| RAISE_APPLICATION_ERROR (-20002) | Del usuario | Fecha de vencimiento del lote L-2026-009 anterior a la fecha actual | ORA-20002: El lote L-2026-009 vencio el 2026-09-15. No se puede usar en consultas de disponibilidad. |

## 8. Paquete del negocio

| Elemento | Tipo | Visibilidad | Parámetros (modo y tipo) | Regla | Función en el negocio |
| --- | --- | --- | --- | --- | --- |
| c_stock_minimo | Constante NUMBER | Pública | — | R02 | Define 30 unidades como umbral de stock bajo. |
| stock_disponible | Función | Pública | p_vacuna_id IN NUMBER(6); p_numero_lote IN VARCHAR2(20) | R02, R06 | Consulta y valida las existencias de un lote e incrementa el contador de consultas exitosas. |
| total_vacunaciones | Función | Pública | p_ciudadano_id IN NUMBER(6) | Consulta del negocio | Devuelve el total de vacunaciones de un ciudadano. |
| estado_stock | Función | Pública | p_stock IN NUMBER | R02 | Clasifica las existencias como AGOTADO, BAJO o SUFICIENTE. |
| responsable_valido | Función | Pública | p_usuario_id IN NUMBER(6) | R04, R07 | Verifica que el responsable exista y tenga rol PERSONAL_SALUD. |
| validar_lote | Procedimiento | Privada | p_vacuna_id IN NUMBER(6); p_numero_lote IN VARCHAR2(20); p_stock OUT NUMBER(6) | R02, R06 | Comprueba la existencia y consistencia del stock del lote. |
| g_consultas | Variable PLS_INTEGER | Privada | — | Control interno | Conserva el número de consultas exitosas de stock durante la sesión. |
| resumen (1) | Procedimiento | Pública | p_ciudadano_id IN NUMBER(6) | Consulta del negocio | Presenta el nombre del ciudadano y el total de vacunaciones. |
| resumen (2) | Procedimiento | Pública | p_vacuna_id IN NUMBER(6); p_numero_lote IN VARCHAR2(20) | R02, R06 | Presenta el stock y la clasificación de existencias de un lote. |
| consultas | Función | Pública | — | Control interno | Devuelve el valor actual del contador privado. |
| reiniciar | Procedimiento | Pública | — | Control interno | Restablece el contador privado a cero. |

Los parámetros asociados a columnas se declaran mediante `%TYPE`; la tabla indica los tipos de referencia.

### Por qué cada elemento privado es privado y qué cambia si se modifica la especificación

El procedimiento `validar_lote` es privado porque representa una operación interna que debe ejecutarse como parte de la función pública `stock_disponible`, evitando que los usuarios accedan directamente a la lógica de validación. La variable `g_consultas` también es privada para impedir que su valor se modifique directamente desde fuera del paquete. Su consulta y reinicio se realizan exclusivamente mediante los subprogramas públicos `consultas` y `reiniciar`.

La especificación constituye la interfaz pública del paquete. Si se modifica, pueden invalidarse el cuerpo y los objetos dependientes, los cuales deberán recompilarse o adaptarse cuando cambien las firmas. Si se modifica únicamente el cuerpo, conservando la especificación, las invocaciones externas mantienen su interfaz.

### E2. Salida de V1 y V2; error de V3

```sql
SELECT USER, TO_CHAR(SYSTIMESTAMP AT TIME ZONE 'America/Bogota', 'DD/MM/YYYY HH24:MI:SS TZR') AS hora_colombia FROM dual;
```

![E2 — Identificación de ejecución](img/p12_01.png)

*E2 — Identificación de ejecución.*

```sql
SELECT object_type, status FROM user_objects WHERE object_name = 'PKG_DELTA';
```

![V1 — PACKAGE y PACKAGE BODY válidos](img/p12_02.png)

*V1 — PACKAGE y PACKAGE BODY válidos.*

```sql
SELECT procedure_name, overload
FROM user_procedures
WHERE object_name = 'PKG_DELTA'
  AND procedure_name IS NOT NULL
ORDER BY procedure_name, overload;
```

![V2 — Subprogramas públicos y sobrecarga](img/p12_03.png)

*V2 — Subprogramas públicos y sobrecarga.*

```sql
DECLARE
  v_stock NUMBER;
BEGIN
  pkg_delta.validar_lote(1, 'L-2026-001', v_stock);
END;
/
```

```text
ORA-06550: línea 4, columna 13:
PLS-00302: el componente 'VALIDAR_LOTE' se debe declarar
ORA-06550: línea 4, columna 3:
PL/SQL: Statement ignored
```

La especificación y el cuerpo de pkg_delta se encuentran compilados correctamente. El diccionario de datos muestra los ocho subprogramas públicos, incluyendo las dos versiones sobrecargadas de resumen. El procedimiento privado validar_lote no aparece entre los elementos públicos y su invocación directa genera el error PLS-00302, demostrando el encapsulamiento del paquete.

## 9. Disparadores

| Disparador | Tabla | Momento | Nivel | Evento | Función y regla |
| --- | --- | --- | --- | --- | --- |
| trg_vacunacion_validar | vacunacion | BEFORE | Fila | INSERT OR UPDATE | Validación R04 y R07. Comprueba el rol del responsable consultando usuario mediante el paquete. Normaliza espacios de observaciones. Un CHECK no permite consultar otra tabla ni modificar :NEW. |
| trg_vacunacion_auditar | vacunacion | AFTER | Fila | INSERT OR UPDATE OR DELETE | Auditoría y trazabilidad. Registra datos anteriores y posteriores de cada fila. Un CHECK no permite insertar registros en otra tabla. |
| trg_vacuna_no_eliminar | vacuna | BEFORE | Fila | DELETE | R03. Impide eliminación física mediante ORA-20031. Un CHECK no permite rechazar directamente un DELETE. |

| Columna de auditoría | Origen en el disparador |
| --- | --- |
| operacion | Variable v_operacion asignada mediante INSERTING, UPDATING y DELETING. |
| clave | NVL(:NEW.id, :OLD.id), clave del registro afectado. |
| datos_antes y datos_despues | JSON_OBJECT con :OLD y :NEW. En INSERT, datos_antes es NULL; en DELETE, datos_despues es NULL. |
| usuario y fecha | COALESCE(SYS_CONTEXT('APEX$SESSION','APP_USER'), USER); DEFAULT SYSTIMESTAMP AT TIME ZONE 'America/Bogota'. |
| id | IDENTITY de bitacora_vacunacion. |

### E5. Salida de V8

![E5 — Identificación](img/p13_01.png)

*E5 — Identificación.*

![Estado inicial de los disparadores](img/p13_02.png)

*Estado inicial de los disparadores.*

![Estado después de DISABLE](img/p14_01.png)

*Estado después de DISABLE.*

```text
=== V8 · DISPARADOR DESHABILITADO ===
Filas afectadas: 1
Responsable con disparador deshabilitado: 7
Responsable despues de ROLLBACK: 3
```

![Rehabilitación del disparador](img/p14_02.png)

*Rehabilitación del disparador.*

![Estado ENABLED](img/p14_03.png)

*Estado ENABLED.*

![Rechazo posterior a ENABLE](img/p14_04.png)

*Rechazo posterior a ENABLE.*

Al deshabilitar el disparador de validación, la sentencia que asigna un ciudadano como responsable de una vacunación es aceptada, debido a que la llave foránea solo verifica la existencia del usuario. La modificación se revierte mediante ROLLBACK. Al habilitar nuevamente el disparador, la misma sentencia es rechazada mediante ORA-20030, demostrando la aplicación de las reglas R04 y R07 desde la base de datos.

## 10. Pruebas

| Caso | Objeto probado | Entrada | Resultado esperado | Resultado observado | Coincide |
| --- | --- | --- | --- | --- | --- |
| T01 | Subprogramas públicos de pkg_delta | Lote 001, ciudadano 7, responsable 3, stock 40 | Stock 40; 3 vacunaciones; SUFICIENTE; SI; contador 2 y reinicio a 0 | Stock 40; 3 vacunaciones; SUFICIENTE; SI; contador 2 y reinicio a 0 | Sí |
| T02 | Casos límite de pkg_delta | Lote 005, lote inexistente, usuario 999, administrador 1, ciudadano 7, stock 0, 25, 30, -1 y NULL | Stock 0; NULL para usuario inexistente; NO para responsable inválido; AGOTADO, BAJO, SUFICIENTE; ORA-20003, ORA-20010 y ORA-20011; contador final 2 | Valores límite y excepciones propias obtenidos según lo esperado | Sí |
| T03 | stock_disponible, consultas, reiniciar | Lotes 001 y 002 en la misma sesión | Stock 40 y contador 1; stock 80 y contador 2 | Stock 40 y 80; contador 1 y 2 | Sí |
| T04 | trg_vacunacion_validar y trg_vacunacion_auditar | UPDATE vacunación 1, responsable 3, observación con espacios redundantes | Una fila, auditoría de 0 a 1, texto normalizado | Una fila, una entrada y texto Control de rutina | Sí |
| T05 | trg_vacunacion_validar | UPDATE vacunación 1, responsable 7 | ORA-20030, responsable 3, auditoría permanece en 1 | ORA-20030, responsable sin cambios, cero entradas nuevas | Sí |
| T06 | trg_vacunacion_auditar | INSERT 16, UPDATE 1 y 16, DELETE 16 | Cuatro entradas nuevas: 1 INSERT, 2 UPDATE, 1 DELETE; acumulado 5 | Cuatro nuevas, cinco acumuladas, 15 vacunaciones finales | Sí |

### E3. Salidas V4 a V7

```text
=== T03 / V4 · ESTADO DEL PAQUETE ===
Primera llamada: stock=40 · Consultas=1
Segunda llamada: stock=80 · Consultas=2
=== FIN T03 ===

=== T04 / V5 · OPERACION ACEPTADA ===
Filas afectadas: 1
Auditoria antes: 0
Auditoria despues: 1
Filas nuevas de auditoria: 1
Observaciones normalizadas: [Control de rutina]
=== FIN T04 ===

V6 · OPERACION RECHAZADA
ORA-20030: El usuario ID=7 no existe o no tiene rol PERSONAL_SALUD.
ORA-06512: en "WKSP_UNIBARRANQUILLADATABASE.TRG_VACUNACION_VALIDAR", línea 11
ORA-04088: error durante la ejecución del disparador 'WKSP_UNIBARRANQUILLADATABASE.TRG_VACUNACION_VALIDAR'
Responsable antes: 3
Responsable despues: 3
Observaciones antes: Control de rutina
Observaciones despues: Control de rutina
Auditoria antes: 1
Auditoria despues: 1
Filas nuevas de auditoria: 0
=== FIN T05 ===

=== T06 / V7 · AUDITORIA DML ===
Auditoria inicial: 1
INSERT · Filas afectadas: 1
INSERT · Nuevas entradas: 1
UPDATE · Filas afectadas: 2
UPDATE · Nuevas entradas: 2
DELETE · Filas afectadas: 1
DELETE · Nuevas entradas: 1
DELETE · Entradas con datos correctos: 1
Total nuevas entradas T06: 4
Auditoria acumulada: 5
Total final de vacunaciones: 15
=== FIN T06 ===
```

![V6 — Error esperado del disparador](img/p16_01.png)

*V6 — Error esperado del disparador.*

### E4. Auditoría después de T04 a T06

```sql
SELECT operacion, COUNT(*) AS total
FROM bitacora_vacunacion
GROUP BY operacion
ORDER BY operacion;
```

![E4 — Conteos por operación](img/p16_02.png)

*E4 — Conteos por operación.*

```sql
SELECT id, operacion, clave, datos_antes, datos_despues, usuario,
       TO_CHAR(fecha_accion AT TIME ZONE 'America/Bogota',
               'DD/MM/YYYY HH24:MI:SS TZR') AS fecha_colombia
FROM bitacora_vacunacion
ORDER BY id;
```

![E4 — Detalle de la bitácora](img/p17_01.png)

*E4 — Detalle de la bitácora.*

## 11. Instalación y ejecución en limpio

| Script | Objetos que crea o borra | Resultado en SQL Scripts |
| --- | --- | --- |
| 00_limpiar.sql | Elimina tres disparadores, un paquete, cuatro procedimientos, dos funciones y ocho tablas. | Objetos eliminados. ORA-00942, ORA-04043 y ORA-04080 admisibles si aún no existen. |
| 01_esquema.sql | Crea siete tablas originales con restricciones. | Siete tablas creadas. |
| 02_datos.sql | Inserta 15 registros por cada tabla original. | 105 registros insertados y COMMIT. |
| 03_validaciones.sql | Bloques R01, R02, R05 y R06. | 15/15, 1, 15/15 y 0. |
| 04_procedimientos.sql | Crea cuatro procedimientos almacenados. | Cuatro VALID, sin modificar datos. |
| 05_funciones.sql | Crea dos funciones y ejecuta demostraciones. | Dos VALID y resultados esperados. |
| 06_cursores.sql | Dos cursores y bloque de excepciones. | Tres vacunaciones, tres lotes con stock bajo y excepciones controladas. |
| 08_paquete.sql | Especificación y cuerpo de pkg_delta. | PACKAGE y PACKAGE BODY VALID; ocho subprogramas públicos. |
| 09_disparadores.sql | bitacora_vacunacion y tres disparadores. | Tres VALID y ENABLED; bitácora vacía. |
| 10_pruebas.sql | T01 a T06, E4, V8 y verificaciones finales. | Resultados esperados, cinco entradas y tres disparadores ENABLED. |

### E1. Resultados de SQL Scripts

![00_limpiar](img/p17_02.png)

*00_limpiar.*

![01_esquema](img/p18_01.png)

*01_esquema.*

![02_datos](img/p18_02.png)

*02_datos.*

![03_validaciones](img/p18_03.png)

*03_validaciones.*

![04_procedimientos](img/p19_01.png)

*04_procedimientos.*

![05_funciones](img/p19_02.png)

*05_funciones.*

![06_cursores — C01](img/p19_03.png)

*06_cursores — C01.*

![06_cursores — C02](img/p19_04.png)

*06_cursores — C02.*

![06_cursores — excepciones](img/p20_01.png)

*06_cursores — excepciones.*

![08_paquete](img/p20_02.png)

*08_paquete.*

![09_disparadores](img/p20_03.png)

*09_disparadores.*

![10_pruebas — identificación](img/p20_04.png)

*10_pruebas — identificación.*

![10_pruebas — disparadores](img/p20_05.png)

*10_pruebas — disparadores.*

![Verificación final](img/p21_01.png)

*Verificación final.*

![Historial de ejecución en orden](img/p21_02.png)

*Historial de ejecución en orden.*

### Correcciones de la entrega 2

| Observación | Corrección o justificación | Script |
| --- | --- | --- |
| Las demostraciones de los procedimientos modificaban los datos iniciales durante la instalación. | Se conserva el bloque de invocaciones de E2 como comentario, evitando alterar registros y existencias antes de las pruebas de aceptación. | 04_procedimientos.sql |
| La función de stock podía ocultar errores inesperados. | Se diferenciaron NO_DATA_FOUND, TOO_MANY_ROWS y WHEN OTHERS. Los errores inesperados se registran y propagan mediante RAISE. | 05_funciones.sql |
| La función de vacunaciones no diferenciaba usuarios existentes con rol distinto de CIUDADANO. | Validación del rol mediante ORA-20003 y NULL para usuarios inexistentes. | 05_funciones.sql |
| El ciudadano ID=14 tenía una vacunación, por lo que no se activaba la excepción propia. | Consulta delimitada al último trimestre de 2026, sin vacunaciones para el ciudadano. | 06_cursores.sql |
| El manejo de excepciones podía confundir errores esperados e inesperados. | Comprobación de SQLCODE para identificar ORA-20002 y propagar cualquier otro error. | 06_cursores.sql |

## 12. Evidencia en línea y portabilidad

### Manual publicado

[Manual técnico en GitHub Pages](https://yoissy06.github.io/com32-g01/)

<!-- Después de publicar, subir img/github_pages.png y habilitar la siguiente línea:
![Manual publicado en GitHub Pages](img/github_pages.png)
-->

![Evidencia del manual publicado en GitHub Pages](img/github_pages.png)

*Figura. Manual técnico del Sistema de vacunación Delta publicado en GitHub Pages y verificado desde una ventana de navegación privada.*


### Equivalencias Oracle y PostgreSQL

| Concepto | Oracle (09_disparadores.sql) | PostgreSQL (postgres/) |
| --- | --- | --- |
| Dónde va el código | Dentro de CREATE TRIGGER mediante un bloque PL/SQL. | En fn_vacunacion_validar, RETURNS trigger, asociada mediante CREATE TRIGGER. |
| Fila nueva y anterior | :NEW / :OLD | NEW / OLD |
| Rechazar | RAISE_APPLICATION_ERROR(-20030, mensaje) | RAISE EXCEPTION, SQLSTATE P0001 |
| Qué devuelve el BEFORE | No retorna explícitamente un valor; modifica :NEW directamente. | RETURN NEW para permitir la operación y conservar los valores modificados. |

### E6. Portabilidad V9

```sql
SELECT CURRENT_USER AS usuario,
       TO_CHAR(CURRENT_TIMESTAMP AT TIME ZONE 'America/Bogota',
               'DD/MM/YYYY HH24:MI:SS') || ' America/Bogota' AS hora_colombia;
```

![V9 — Identificación de ejecución](img/p22_01.png)

*V9 — Identificación de ejecución.*

```sql
SELECT id, personal_salud_id, observaciones
FROM delta_portabilidad.vacunacion WHERE id = 1;
```

![V9 — Estado inicial](img/p22_02.png)

*V9 — Estado inicial.*

```sql
UPDATE delta_portabilidad.vacunacion
SET personal_salud_id = 7
WHERE id = 1;
```

```text
ERROR: P0001: El usuario ID=7 no existe o no tiene rol PERSONAL_SALUD.
CONTEXT: PL/pgSQL function delta_portabilidad.fn_vacunacion_validar() line 22 at RAISE
```

![V9 — Error P0001](img/p23_01.png)

*V9 — Error P0001.*

```sql
SELECT id, personal_salud_id, observaciones
FROM delta_portabilidad.vacunacion WHERE id = 1;
```

![V9 — Estado posterior](img/p23_02.png)

*V9 — Estado posterior.*

La prueba V9 reproduce satisfactoriamente el caso T05 de Oracle en PostgreSQL. El disparador de validación rechaza la asignación del usuario ID=7 como responsable de la vacunación ID=1, generando el error SQLSTATE P0001. La consulta posterior confirma que el responsable conserva su valor original ID=3, demostrando la equivalencia funcional entre ambos motores de bases de datos.

## 13. Participación y fuentes

| Integrante | Usuario GitHub | Scripts y secciones a cargo | Enlaces a commits (verificar) |
| --- | --- | --- | --- |
| Yoissy Altamar Jiménez | yoissy06 | Paquete del negocio: stock_disponible, validar_lote, responsable_valido y control del estado. Disparador trg_vacunacion_validar, reglas R04 y R07 y mantenimiento de observaciones. Pruebas T01, T02, T03 y T05. Portabilidad del disparador a PostgreSQL y prueba V9. Secciones 8, 9, 10 y 12. | [Commit 1](https://github.com/yoissy06/com32-g01/commit/8bb6fe6f8a1dfbcecab4a6c6d7870006c2cc2dc91e2aa87cdd2e70f2a099699d) · [Commit 2](https://github.com/yoissy06/com32-g01/commit/463aa6ee614321503cf14b395c667f9636bcbe67aff24a52d38822d2cb956212) |
| Marcos Bohórquez Castro | itHanslee | Paquete del negocio: constante pública, total_vacunaciones, estado_stock y sobrecarga de resumen. Tabla bitacora_vacunacion, disparadores trg_vacunacion_auditar y trg_vacuna_no_eliminar (R03). Pruebas T04, T06 y V8. Limpieza del esquema, instalación en limpio y esquema reducido PostgreSQL. Secciones 8, 9, 10, 11 y 12. | [Commit 1](https://github.com/yoissy06/com32-g01/commit/3811d5c1b115128cad67dd49a0f60d1b33bdec0dc4045661e24d18e42d7c8705) · [Commit 2](https://github.com/yoissy06/com32-g01/commit/6d8e2f911c1952f75067fc2df0c2457d7c06fce46e60659405a39ef506220b61) |

<!-- Los enlaces de commits se conservan tal como aparecen en el PDF recibido; verificar y sustituir si no abren. -->

### Fuentes consultadas

- Asprilla, T. (24 de abril de 2025). [Consultor Salud: carné digital MiVacuna](https://consultorsalud.com/carne-digital-mivacuna-fiebre-amarilla/).
- Oracle. (s. f.). [SQL Language Reference](https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/).
- Oracle. (abril de 2026). [PL/SQL Language Reference](https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/).
- PostgreSQL. (19 de noviembre de 2026). [Trigger Functions](https://www.postgresql.org/docs/current/plpgsql-trigger.html).
- PostgreSQL. (19 de noviembre de 2026). [Errors and Messages](https://www.postgresql.org/docs/current/plpgsql-errors-and-messages.html).
- Programa Ampliado de Inmunizaciones (PAI). (s. f.). [Registro de vacunación](https://vacunacion.minsalud.gov.co/Vacunas/Paginas/registro-de-la-vacunacion.aspx).
- Supabase. (18 de noviembre de 2026). [Database Functions](https://supabase.com/docs/guides/database/functions).

## 14. Limitaciones

El Sistema de vacunación Delta implementa las principales reglas del negocio mediante restricciones, subprogramas, paquetes y disparadores. Sin embargo, la validación del vencimiento de los lotes y el descuento del inventario dependen del procedimiento de registro de vacunaciones, por lo que las operaciones SQL directas no garantizan completamente estas reglas. La portabilidad a PostgreSQL se limita al disparador de validación y no contempla la migración integral del sistema. Como trabajo futuro, se propone ampliar las validaciones, completar la migración y consolidar la integración con la aplicación.
