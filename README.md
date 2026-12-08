# Sistema de vacunación Delta

## COM32 — Programación en Base de Datos

**Proyecto integrador — Entrega 3 (final)**

**Institución Universitaria de Barranquilla**

**Docente:** Kevin Erney De Alba Pomárico

**Grupo:** 01

## Integrantes

| Integrante | Usuario GitHub |
|---|---|
| Yoissy Altamar Jiménez | yoissy06 |
| Marcos Bohórquez Castro | itHanslee |

## Descripción del proyecto

El Sistema de vacunación Delta permite gestionar el registro y seguimiento de las vacunaciones, el inventario de vacunas por lote, los usuarios y los recordatorios asociados al esquema de vacunación.

El proyecto implementa la capa PL/SQL del negocio mediante restricciones, bloques anónimos, procedimientos, funciones, cursores, manejo de excepciones, paquetes y disparadores de validación, mantenimiento y auditoría.

## Tecnologías utilizadas

- Oracle Database.
- Oracle APEX.
- SQL y PL/SQL.
- PostgreSQL y PL/pgSQL.
- Supabase.
- GitHub y GitHub Pages.

## Estructura del repositorio

- `scripts/`: scripts SQL y PL/SQL de Oracle.
- `postgres/`: scripts de portabilidad del disparador de validación a PostgreSQL.
- `index.md`: manual técnico del proyecto.
- `README.md`: descripción e instrucciones de instalación.

## Instalación y orden de ejecución en Oracle APEX

Los scripts deben ejecutarse desde SQL Workshop → SQL Scripts, respetando el siguiente orden:

| Orden | Script | Descripción |
|---|---|---|
| 1 | 00_limpiar.sql | Eliminación de los objetos anteriores del proyecto. |
| 2 | 01_esquema.sql | Creación de las tablas y restricciones del esquema. |
| 3 | 02_datos.sql | Carga de los 105 registros iniciales. |
| 4 | 03_validaciones.sql | Validación de las reglas originales del negocio. |
| 5 | 04_procedimientos.sql | Creación de los cuatro procedimientos almacenados. |
| 6 | 05_funciones.sql | Creación y demostración de las funciones. |
| 7 | 06_cursores.sql | Cursores y manejo de excepciones. |
| 8 | 08_paquete.sql | Creación del paquete pkg_delta y verificaciones de su interfaz. |
| 9 | 09_disparadores.sql | Creación de los disparadores y la tabla de bitácora. |
| 10 | 10_pruebas.sql | Pruebas de aceptación y administración de disparadores. |

La numeración conserva el orden de las entregas anteriores. El script 07_permisos.sql no forma parte de la entrega final.

**Precaución:** el script 00_limpiar.sql elimina los objetos y registros del proyecto. Debe ejecutarse únicamente en el esquema destinado a las pruebas.

En una primera instalación pueden aparecer los errores ORA-00942, ORA-04043 y ORA-04080 cuando los objetos que se intentan eliminar todavía no existen.

## Verificaciones de aceptación

Las verificaciones V1 y V2 se encuentran en 08_paquete.sql. La verificación V3 se ejecuta manualmente desde SQL Commands, utilizando el bloque comentado que intenta acceder al procedimiento privado validar_lote.

El script 10_pruebas.sql contiene los casos T01 a T06 y las verificaciones V4 a V8.

Al finalizar la instalación se esperan:

- Ocho tablas.
- Once objetos PL/SQL válidos.
- 105 registros en las tablas originales.
- Cinco registros en bitacora_vacunacion.
- Tres disparadores habilitados.

## Portabilidad a PostgreSQL mediante Supabase

Se implementó un esquema reducido denominado delta_portabilidad para reproducir el caso T05 de Oracle mediante la verificación V9.

Desde SQL Editor de Supabase deben ejecutarse los siguientes archivos:

1. postgres/01_esquema_datos.sql
2. postgres/02_disparador.sql
3. postgres/03_pruebas_v9.sql

El tercer archivo se ejecuta por partes. La sentencia UPDATE comentada debe ejecutarse de manera independiente para provocar intencionalmente el error SQLSTATE P0001. Después debe comprobarse que el responsable de la vacunación ID=1 conserva el valor original ID=3.

La portabilidad comprende el disparador de validación y mantenimiento, no una migración integral del sistema.

## Manual técnico

El manual técnico completo se encuentra disponible en:

## Finalidad

Proyecto desarrollado con fines académicos para la asignatura Programación en Base de Datos, periodo 2026-III.
