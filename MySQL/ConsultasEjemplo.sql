-- ======================================================
-- B2B CONNECT - DATOS DE PRUEBA Y CONSULTAS DE NEGOCIO
-- Este script permite poblar la base de datos y demostrar
-- la funcionalidad del diseño relacional.
-- ======================================================

USE proveedoresb2b;

-- -----------------------------------------------------
-- 1. INSERCIÓN DE DATOS DE PRUEBA (SEEDING)
-- -----------------------------------------------------

-- Datos geográficos básicos
INSERT INTO provincia (nombre) VALUES ('Madrid'), ('Barcelona'), ('Valencia');
INSERT INTO localidad (nombre, idProvincia) VALUES ('Madrid', 1), ('Getafe', 1), ('Sabadell', 2);
INSERT INTO direccion (calle, codigoPostal, idLocalidad) VALUES 
('Paseo de la Castellana 250', '28046', 1),
('Calle del Mar 10', '08201', 3),
('Avenida de la Industria 5', '28901', 2);

-- Sectores y CNAE
INSERT INTO sector (nombreSector) VALUES ('Tecnología'), ('Energía'), ('Logística');
INSERT INTO cnae (descripcion) VALUES ('Actividades de programación informática'), ('Comercio de energía eléctrica');

-- Cuotas
INSERT INTO cuota (precio, tipo, periodicidad) VALUES 
(0.00, 'Basica', 'Mensual'),
(99.99, 'Premium', 'Mensual'),
(950.00, 'PremiumPlus', 'Anual');

-- Estados de factura
INSERT INTO estadoFactura (estado, descripcion, fechaCambio) VALUES 
('Pagada', 'Factura abonada correctamente', NOW()),
('Pendiente', 'Esperando confirmación de pago', NOW());

-- Empresas (El corazón del sistema)
INSERT INTO empresa (cif, razonSocial, nombre, email, telefono, descripcion, ranking, urlWeb, urlArchivosMultimedia, idSector, idCnae, idDireccion) VALUES 
('A12345678', 'Tech Solutions S.L.', 'TechSolutions', 'info@tech.com', '912345678', 'Consultoría IT y desarrollo de software', 5, 'www.tech.com', 'cloud.tech.com/media', 1, 1, 1),
('B87654321', 'Energy Global S.A.', 'EnergyGlobal', 'contact@energy.com', '934567890', 'Proveedores de energía renovable', 4, 'www.energy.com', 'cloud.energy.com/assets', 2, 2, 2),
('C11223344', 'Logística Express', 'LogiExpress', 'envios@logi.com', '961234567', 'Transporte internacional de mercancías', 3, 'www.logi.com', 'cloud.logi.com/docs', 3, 1, 3);

-- Usuarios de empresa
INSERT INTO usuario (contraseña, idEmpresa) VALUES ('hash_password_1', 1), ('hash_password_2', 2), ('hash_password_3', 3);

-- -----------------------------------------------------
-- 2. DEMOSTRACIÓN DE LÓGICA DE NEGOCIO (QUERIES)
-- -----------------------------------------------------

-- A. FLUJO DE INTERACCIÓN: Registrar un Like
-- TechSolutions (1) le da like a EnergyGlobal (2)
INSERT INTO likes (fechaLike, idEmpresa1, idEmpresa2) VALUES (NOW(), 1, 2);
-- EnergyGlobal (2) le da like a TechSolutions (1) -> DEBE GENERAR MATCH
INSERT INTO likes (fechaLike, idEmpresa1, idEmpresa2) VALUES (NOW(), 2, 1);

-- B. REGISTRO DE MATCH (Simulamos la detección de coincidencia)
INSERT INTO matches (fechaMatch, idEmpresa1, idEmpresa2) VALUES (NOW(), 1, 2);

-- C. CONSULTA DE MATCHES: ¿Qué empresas tienen un interés mutuo con "TechSolutions"?
SELECT e.nombre AS Empresa_Match, m.fechaMatch
FROM matches m
JOIN empresa e ON (m.idEmpresa2 = e.idEmpresa)
WHERE m.idEmpresa1 = 1;

-- D. CONSULTA DE COLABORACIONES: Ver proyectos activos entre empresas
INSERT INTO colaboracion (fechaInicio, descripcion, idMatch) 
VALUES (NOW(), 'Desarrollo de software de gestión energética', 1);

SELECT e1.nombre AS Socio_1, e2.nombre AS Socio_2, c.descripcion, c.fechaInicio
FROM colaboracion c
JOIN matches m ON c.idMatch = m.idMatch
JOIN empresa e1 ON m.idEmpresa1 = e1.idEmpresa
JOIN empresa e2 ON m.idEmpresa2 = e2.idEmpresa;

-- E. REPORTE DE FACTURACIÓN: Listado de facturas pendientes por empresa
INSERT INTO factura (fecha, precio, idEmpresa, idCuota, idEstadoFactura) VALUES (NOW(), 99.99, 1, 2, 2);

SELECT e.nombre, f.precio, f.fecha, ef.estado
FROM factura f
JOIN empresa e ON f.idEmpresa = e.idEmpresa
JOIN estadoFactura ef ON f.idEstadoFactura = ef.idEstadoFactura
WHERE ef.estado = 'Pendiente';

-- F. TEST DE RESTRICCIONES (Esta consulta debería dar ERROR si se ejecuta)
-- Intento de autolike: TechSolutions (1) no puede darse like a sí mismo
-- INSERT INTO likes (fechaLike, idEmpresa1, idEmpresa2) VALUES (NOW(), 1, 1);