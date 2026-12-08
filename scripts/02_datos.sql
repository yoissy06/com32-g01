/* ============================================================================
   COM32 · Proyecto integrador · Grupo 1 · <Sistema de vacunacion Delta>
   Script: 02_datos.sql · Entrega E1
   Integrantes: <Altamar Yoissy> · <Bohorquez Marcos> 
   Entorno: Oracle APEX (apex.oracle.com), SQL Workshop > SQL Scripts
   Contenido: INSERT con mínimo 15 filas por tabla, casos límite incluidos, y COMMIT
   ========================================================================== */

-- Mínimo 15 filas por tabla, con datos verosímiles del negocio. Fechas fijas
-- (DATE '2026-10-01'), nunca SYSDATE: los resultados esperados de 03 dependen de ellas.
-- Incluya los casos límite que necesitan las reglas de 03 (existencias en 0, fecha
-- vencida, cupo lleno…) y márquelos con un comentario.

-- usuario (15 filas: 2 ADMINISTRADOR, 4 PERSONAL_SALUD, 9 CIUDADANO)
INSERT INTO usuario VALUES (1,'1237482874','CC','Maria Fernanda','Lopez','mflopez@delta.gov.co','Hash$Adm001',NULL,'ACTIVO',DATE '1985-03-10','FEMENINO','Cra 50 #70-20, Barranquilla','ADMINISTRADOR',NULL);
INSERT INTO usuario VALUES (2,'1384372832','CC','Jorge Andres','Martinez','jamartinez@delta.gov.co','Hash$Adm002',NULL,'ACTIVO',DATE '1980-07-22','MASCULINO','Cl 45 #30-15, Barranquilla','ADMINISTRADOR',NULL);
INSERT INTO usuario VALUES (3,'1003746323','CC','Diana Patricia','Gomez','dpgomez@delta.gov.co','Hash$Sal001','3001112233','ACTIVO',DATE '1988-02-14','FEMENINO','Cl 72 #45-10, Barranquilla','PERSONAL_SALUD','Enfermera Jefe');
INSERT INTO usuario VALUES (4,'1928374004','CC','Luis Alberto','Rojas','larojas@delta.gov.co','Hash$Sal002','3002223344','ACTIVO',DATE '1979-11-05','MASCULINO','Cl 80 #50-30, Barranquilla','PERSONAL_SALUD','Medico General');
INSERT INTO usuario VALUES (5,'1393824505','CC','Carolina Andrea','Vargas','cavargas@delta.gov.co','Hash$Sal003','3003334455','ACTIVO',DATE '1992-05-18','FEMENINO','Cra 38 #60-12, Barranquilla','PERSONAL_SALUD','Enfermera');
INSERT INTO usuario VALUES (6,'1037483296','CC','Eduardo Jose','Castro','ejcastro@delta.gov.co','Hash$Sal004','3004445566','ACTIVO',DATE '1990-09-30','MASCULINO','Cra 42 #55-08, Barranquilla','PERSONAL_SALUD','Vacunador');
INSERT INTO usuario VALUES (7,'1044214957','RC','Sofia Valentina','Perez','tutor.perez@mail.com','Hash$Ciu001',NULL,'ACTIVO',DATE '2024-01-15','FEMENINO','Cl 84 #43-20, Barranquilla','CIUDADANO',NULL);
INSERT INTO usuario VALUES (8,'1100948328','RC','Mateo Alejandro','Diaz','tutor.diaz@mail.com','Hash$Ciu002',NULL,'ACTIVO',DATE '2023-06-20','MASCULINO','Cl 90 #46-33, Barranquilla','CIUDADANO',NULL);
INSERT INTO usuario VALUES (9,'1237463429','RC','Isabella Maria','Torres','tutor.torres@mail.com','Hash$Ciu003',NULL,'ACTIVO',DATE '2025-02-02','FEMENINO','Cra 65 #35-18, Barranquilla','CIUDADANO',NULL);
INSERT INTO usuario VALUES (10,'1049838440','RC','Samuel David','Ortiz','tutor.ortiz@mail.com','Hash$Ciu004',NULL,'ACTIVO',DATE '2024-08-11','MASCULINO','Cl 76 #41-05, Barranquilla','CIUDADANO',NULL);
INSERT INTO usuario VALUES (11,'1304838831','RC','Valentina Sofia','Ramirez','tutor.ramirez@mail.com','Hash$Ciu005',NULL,'ACTIVO',DATE '2023-12-25','FEMENINO','Cra 44 #38-14, Barranquilla','CIUDADANO',NULL);
INSERT INTO usuario VALUES (12,'1294949492','TI','Juan Esteban','Morales','jemorales@mail.com','Hash$Ciu006',NULL,'ACTIVO',DATE '2015-04-09','MASCULINO','Cl 53 #27-40, Barranquilla','CIUDADANO',NULL);
INSERT INTO usuario VALUES (13,'1000000323','TI','Maria Jose','Hernandez','mjhernandez@mail.com','Hash$Ciu007',NULL,'ACTIVO',DATE '2014-10-17','FEMENINO','Cra 30 #52-22, Barranquilla','CIUDADANO',NULL);
INSERT INTO usuario VALUES (14,'1374738014','RC','Santiago Andres','Lopez','tutor.lopez@mail.com','Hash$Ciu008',NULL,'ACTIVO',DATE '2025-05-30','MASCULINO','Cl 68 #33-19, Barranquilla','CIUDADANO',NULL);
INSERT INTO usuario VALUES (15,'1394840015','RC','Camila Andrea','Rodriguez','tutor.rodriguez@mail.com','Hash$Ciu009',NULL,'ACTIVO',DATE '2024-03-03','FEMENINO','Cra 21 #58-27, Barranquilla','CIUDADANO',NULL);

-- vacuna (15 filas; id 15 queda INACTIVA, caso límite)
INSERT INTO vacuna VALUES (1,'VAC-BCG','BCG','Biosano',1,'INTRADERMICA',6.0,'ACTIVA');
INSERT INTO vacuna VALUES (2,'VAC-HEPB','Hepatitis B','Biosano',1,'INTRAMUSCULAR',5.0,'ACTIVA');
INSERT INTO vacuna VALUES (3,'VAC-PENTA','Pentavalente','GSK',3,'INTRAMUSCULAR',6.0,'ACTIVA');
INSERT INTO vacuna VALUES (4,'VAC-POLIO','Polio (VIP)','Sanofi',3,'INTRAMUSCULAR',6.0,'ACTIVA');
INSERT INTO vacuna VALUES (5,'VAC-ROTA','Rotavirus','GSK',2,'ORAL',6.0,'ACTIVA');
INSERT INTO vacuna VALUES (6,'VAC-NEUMO','Neumococo','Pfizer',3,'INTRAMUSCULAR',6.0,'ACTIVA');
INSERT INTO vacuna VALUES (7,'VAC-INFLU','Influenza','Sanofi',1,'INTRAMUSCULAR',6.0,'ACTIVA');
INSERT INTO vacuna VALUES (8,'VAC-SRP','Triple Viral (SRP)','Serum Institute',2,'SUBCUTANEA',6.0,'ACTIVA');
INSERT INTO vacuna VALUES (9,'VAC-FA','Fiebre Amarilla','Biosano',1,'SUBCUTANEA',6.0,'ACTIVA');
INSERT INTO vacuna VALUES (10,'VAC-VARI','Varicela','MSD',2,'SUBCUTANEA',6.0,'ACTIVA');
INSERT INTO vacuna VALUES (11,'VAC-VPH','VPH','MSD',2,'INTRAMUSCULAR',6.0,'ACTIVA');
INSERT INTO vacuna VALUES (12,'VAC-TD','Td (Tetanos-Difteria)','Biosano',1,'INTRAMUSCULAR',6.0,'ACTIVA');
INSERT INTO vacuna VALUES (13,'VAC-HEPA','Hepatitis A','GSK',2,'INTRAMUSCULAR',6.0,'ACTIVA');
INSERT INTO vacuna VALUES (14,'VAC-DPT','DPT refuerzo','Sanofi',1,'INTRAMUSCULAR',6.0,'ACTIVA');
INSERT INTO vacuna VALUES (15,'VAC-COVP','COVID-19 pediatrica','Pfizer',2,'INTRAMUSCULAR',-20.0,'INACTIVA'); 

-- inventario_lote (15 filas; un lote sin stock y uno vencido)
INSERT INTO inventario_lote VALUES (1,'L-2026-001',100,40,DATE '2027-01-15','ACTIVO');
INSERT INTO inventario_lote VALUES (2,'L-2026-002',120,80,DATE '2027-02-10','ACTIVO');
INSERT INTO inventario_lote VALUES (3,'L-2026-003',150,95,DATE '2027-03-20','ACTIVO');
INSERT INTO inventario_lote VALUES (4,'L-2026-004',100,60,DATE '2027-01-05','ACTIVO');
INSERT INTO inventario_lote VALUES (5,'L-2026-005',80,0,DATE '2026-12-01','INACTIVO'); 
INSERT INTO inventario_lote VALUES (6,'L-2026-006',90,70,DATE '2027-04-12','ACTIVO');
INSERT INTO inventario_lote VALUES (7,'L-2026-007',60,30,DATE '2027-02-28','ACTIVO');
INSERT INTO inventario_lote VALUES (8,'L-2026-008',100,55,DATE '2027-05-01','ACTIVO');
INSERT INTO inventario_lote VALUES (9,'L-2026-009',50,20,DATE '2026-09-15','INACTIVO');
INSERT INTO inventario_lote VALUES (10,'L-2026-010',70,45,DATE '2027-06-10','ACTIVO');
INSERT INTO inventario_lote VALUES (11,'L-2026-011',40,25,DATE '2027-07-01','ACTIVO');
INSERT INTO inventario_lote VALUES (12,'L-2026-012',110,90,DATE '2027-01-20','ACTIVO');
INSERT INTO inventario_lote VALUES (13,'L-2026-013',60,35,DATE '2027-03-15','ACTIVO');
INSERT INTO inventario_lote VALUES (14,'L-2026-014',75,50,DATE '2027-02-05','ACTIVO');
INSERT INTO inventario_lote VALUES (15,'L-2026-015',30,30,DATE '2026-11-30','INACTIVO');

-- esquema_vacunacion (15 filas)
INSERT INTO esquema_vacunacion VALUES (1,1,'UNICA',0,1,'MESES',NULL,'POR_EDAD','Al nacer');
INSERT INTO esquema_vacunacion VALUES (2,2,'UNICA',0,1,'MESES',NULL,'POR_EDAD','Al nacer');
INSERT INTO esquema_vacunacion VALUES (3,3,'PRIMERA',2,2,'MESES',NULL,'POR_EDAD',NULL);
INSERT INTO esquema_vacunacion VALUES (4,3,'SEGUNDA',4,4,'MESES',60,'POR_INTERVALO',NULL);
INSERT INTO esquema_vacunacion VALUES (5,3,'TERCERA',6,6,'MESES',60,'POR_INTERVALO',NULL);
INSERT INTO esquema_vacunacion VALUES (6,4,'PRIMERA',2,2,'MESES',NULL,'POR_EDAD',NULL);
INSERT INTO esquema_vacunacion VALUES (7,4,'SEGUNDA',4,4,'MESES',60,'POR_INTERVALO',NULL);
INSERT INTO esquema_vacunacion VALUES (8,4,'TERCERA',6,6,'MESES',60,'POR_INTERVALO',NULL);
INSERT INTO esquema_vacunacion VALUES (9,5,'PRIMERA',2,2,'MESES',NULL,'POR_EDAD',NULL);
INSERT INTO esquema_vacunacion VALUES (10,5,'SEGUNDA',4,4,'MESES',60,'POR_INTERVALO',NULL);
INSERT INTO esquema_vacunacion VALUES (11,6,'PRIMERA',2,2,'MESES',NULL,'POR_EDAD',NULL);
INSERT INTO esquema_vacunacion VALUES (12,8,'PRIMERA',12,12,'MESES',NULL,'POR_EDAD',NULL);
INSERT INTO esquema_vacunacion VALUES (13,8,'REFUERZO',18,18,'MESES',180,'POR_INTERVALO',NULL);
INSERT INTO esquema_vacunacion VALUES (14,9,'UNICA',12,12,'MESES',NULL,'POR_EDAD',NULL);
INSERT INTO esquema_vacunacion VALUES (15,10,'PRIMERA',12,12,'MESES',NULL,'POR_EDAD',NULL);

-- vacunacion (15 filas; una con reacciones_adversas = 'SI', caso limite)
INSERT INTO vacunacion VALUES (1,7,3,1,'L-2026-001',DATE '2026-02-10','UNICA',NULL,'NO');
INSERT INTO vacunacion VALUES (2,7,3,2,'L-2026-002',DATE '2026-02-10','UNICA',NULL,'NO');
INSERT INTO vacunacion VALUES (3,8,4,3,'L-2026-003',DATE '2026-08-15','PRIMERA',NULL,'NO');
INSERT INTO vacunacion VALUES (4,8,4,4,'L-2026-004',DATE '2026-08-15','PRIMERA',NULL,'NO');
INSERT INTO vacunacion VALUES (5,9,5,3,'L-2026-003',DATE '2026-05-05','PRIMERA',NULL,'NO');
INSERT INTO vacunacion VALUES (6,9,5,6,'L-2026-006',DATE '2026-05-05','PRIMERA',NULL,'NO');
INSERT INTO vacunacion VALUES (7,10,6,7,'L-2026-007',DATE '2026-09-20','UNICA',NULL,'NO');
INSERT INTO vacunacion VALUES (8,11,3,8,'L-2026-008',DATE '2026-04-01','PRIMERA','Fiebre leve 24h','SI');
INSERT INTO vacunacion VALUES (9,12,4,12,'L-2026-012',DATE '2026-06-10','PRIMERA',NULL,'NO');
INSERT INTO vacunacion VALUES (10,13,5,12,'L-2026-012',DATE '2026-06-18','PRIMERA',NULL,'NO');
INSERT INTO vacunacion VALUES (11,14,6,5,'L-2026-005',DATE '2026-03-12','SEGUNDA',NULL,'NO'); 
INSERT INTO vacunacion VALUES (12,15,3,10,'L-2026-010',DATE '2026-07-07','PRIMERA',NULL,'NO');
INSERT INTO vacunacion VALUES (13,7,4,13,'L-2026-013',DATE '2026-09-01','PRIMERA',NULL,'NO');
INSERT INTO vacunacion VALUES (14,8,5,14,'L-2026-014',DATE '2026-09-05','UNICA',NULL,'NO');
INSERT INTO vacunacion VALUES (15,9,6,11,'L-2026-011',DATE '2026-09-10','PRIMERA',NULL,'NO');

-- recordatorio (15 filas: 10 PENDIENTE, 3 ENVIADO, 2 FALLIDO)
INSERT INTO recordatorio VALUES (1,7,DATE '2026-11-10','Próxima dosis de Hepatitis B','PENDIENTE',NULL);
INSERT INTO recordatorio VALUES (2,8,DATE '2026-11-15','Segunda dosis de Pentavalente','PENDIENTE',NULL);
INSERT INTO recordatorio VALUES (3,9,DATE '2026-11-20','Segunda dosis de Polio','PENDIENTE',NULL);
INSERT INTO recordatorio VALUES (4,10,DATE '2026-11-25','Esquema de vacunación al día','PENDIENTE',NULL);
INSERT INTO recordatorio VALUES (5,11,DATE '2026-12-01','Dosis de Neumococo','PENDIENTE',NULL);
INSERT INTO recordatorio VALUES (6,12,DATE '2026-12-05','Refuerzo de Triple Viral','PENDIENTE',NULL);
INSERT INTO recordatorio VALUES (7,13,DATE '2026-12-10','Dosis de VPH','PENDIENTE',NULL);
INSERT INTO recordatorio VALUES (8,14,DATE '2026-12-15','Dosis de Hepatitis A','PENDIENTE',NULL);
INSERT INTO recordatorio VALUES (9,15,DATE '2026-12-20','Refuerzo de DPT','PENDIENTE',NULL);
INSERT INTO recordatorio VALUES (10,7,DATE '2026-12-25','Control de esquema anual','PENDIENTE',NULL);
INSERT INTO recordatorio VALUES (11,8,DATE '2026-10-01','Recordatorio BCG','ENVIADO',DATE '2026-10-01');
INSERT INTO recordatorio VALUES (12,9,DATE '2026-10-05','Recordatorio Rotavirus','ENVIADO',DATE '2026-10-05');
INSERT INTO recordatorio VALUES (13,10,DATE '2026-10-08','Recordatorio Pentavalente','ENVIADO',DATE '2026-10-08');
INSERT INTO recordatorio VALUES (14,11,DATE '2026-10-02','Recordatorio Hepatitis B','FALLIDO',DATE '2026-10-02');
INSERT INTO recordatorio VALUES (15,12,DATE '2026-10-06','Recordatorio Influenza','FALLIDO',DATE '2026-10-06');

-- auditoria (15 filas; no se registran consultas)
INSERT INTO auditoria VALUES (1, 1, 'CREAR', 'usuario', DATE '2026-01-05', NULL, 'usuario 7 creado');
INSERT INTO auditoria VALUES (2, 1, 'CREAR', 'usuario', DATE '2026-01-06', NULL, 'usuario 8 creado');
INSERT INTO auditoria VALUES (3, 2, 'CREAR', 'vacuna', DATE '2026-01-10', NULL, 'vacuna 1 creada');
INSERT INTO auditoria VALUES (4, 2, 'EDITAR', 'usuario', DATE '2026-02-01', 'estado=ACTIVO', 'estado=INACTIVO');
INSERT INTO auditoria VALUES (5, 3, 'CREAR', 'vacunacion', DATE '2026-02-10', NULL, 'vacunacion 1 creada');
INSERT INTO auditoria VALUES (6, 4, 'CREAR', 'vacunacion', DATE '2026-08-15', NULL, 'vacunacion 3 creada');
INSERT INTO auditoria VALUES (7, 1, 'EDITAR', 'vacuna', DATE '2026-03-01', 'estado=ACTIVA', 'estado=INACTIVA');
INSERT INTO auditoria VALUES (8, 3, 'EDITAR', 'inventario_lote', DATE '2026-04-10', 'stock_actual=20', 'stock_actual=15');
INSERT INTO auditoria VALUES (9, 5, 'CREAR', 'vacunacion', DATE '2026-05-05', NULL, 'vacunacion 6 creada');
INSERT INTO auditoria VALUES (10, 6, 'CREAR', 'vacunacion', DATE '2026-09-20', NULL, 'vacunacion 7 creada');
INSERT INTO auditoria VALUES (11, 1, 'EDITAR', 'inventario_lote', DATE '2026-03-12', 'stock_actual=30', 'stock_actual=0');
INSERT INTO auditoria VALUES (12, 2, 'CREAR', 'recordatorio', DATE '2026-10-01', NULL, 'recordatorio 11 enviado');
INSERT INTO auditoria VALUES (13, 1, 'EDITAR', 'recordatorio', DATE '2026-10-02', 'estado=PENDIENTE', 'estado=FALLIDO');
INSERT INTO auditoria VALUES (14, 4, 'CREAR', 'recordatorio', DATE '2026-10-10', NULL, 'recordatorio 12 creado');
INSERT INTO auditoria VALUES (15, 1, 'CREAR', 'auditoria', DATE '2026-10-15', NULL, 'registro de prueba');

COMMIT;