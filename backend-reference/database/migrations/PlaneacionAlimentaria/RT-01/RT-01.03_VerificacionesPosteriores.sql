-- RT-01.03 - Verificaciones posteriores de Rutas de distribución por programa.
-- Solo lectura; ejecutar inmediatamente después de RT-01.02_CrearEstructura.sql.

USE `accionpo_pae`;

SELECT 'Tablas creadas' AS verificacion, TABLE_NAME, ENGINE, TABLE_COLLATION, TABLE_ROWS
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'accionpo_pae'
  AND TABLE_NAME IN ('PlaneacionRutasDistribucion', 'PlaneacionRutasDistribucionSedes')
ORDER BY TABLE_NAME;

SELECT 'Columnas de rutas' AS verificacion, TABLE_NAME, ORDINAL_POSITION, COLUMN_NAME,
       COLUMN_TYPE, IS_NULLABLE, COLUMN_DEFAULT, EXTRA
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'accionpo_pae'
  AND TABLE_NAME IN ('PlaneacionRutasDistribucion', 'PlaneacionRutasDistribucionSedes')
ORDER BY TABLE_NAME, ORDINAL_POSITION;

SELECT 'Índices creados y soporte compuesto' AS verificacion, TABLE_NAME, INDEX_NAME, NON_UNIQUE,
       GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX SEPARATOR ', ') AS columnas
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'accionpo_pae'
  AND TABLE_NAME IN ('PlaneacionProgramaSedes', 'PlaneacionRutasDistribucion', 'PlaneacionRutasDistribucionSedes')
GROUP BY TABLE_NAME, INDEX_NAME, NON_UNIQUE
ORDER BY TABLE_NAME, INDEX_NAME;

SELECT 'Claves foráneas de rutas' AS verificacion, kcu.TABLE_NAME, kcu.CONSTRAINT_NAME,
       GROUP_CONCAT(kcu.COLUMN_NAME ORDER BY kcu.ORDINAL_POSITION SEPARATOR ', ') AS columnas,
       kcu.REFERENCED_TABLE_NAME,
       GROUP_CONCAT(kcu.REFERENCED_COLUMN_NAME ORDER BY kcu.ORDINAL_POSITION SEPARATOR ', ') AS columnasReferenciadas,
       rc.UPDATE_RULE, rc.DELETE_RULE
FROM information_schema.KEY_COLUMN_USAGE kcu
INNER JOIN information_schema.REFERENTIAL_CONSTRAINTS rc
  ON rc.CONSTRAINT_SCHEMA = kcu.CONSTRAINT_SCHEMA
 AND rc.CONSTRAINT_NAME = kcu.CONSTRAINT_NAME
WHERE kcu.CONSTRAINT_SCHEMA = 'accionpo_pae'
  AND kcu.TABLE_NAME IN ('PlaneacionRutasDistribucion', 'PlaneacionRutasDistribucionSedes')
  AND kcu.REFERENCED_TABLE_NAME IS NOT NULL
GROUP BY kcu.TABLE_NAME, kcu.CONSTRAINT_NAME, kcu.REFERENCED_TABLE_NAME, rc.UPDATE_RULE, rc.DELETE_RULE
ORDER BY kcu.TABLE_NAME, kcu.CONSTRAINT_NAME;

SELECT 'Restricción CHECK de asociaciones' AS verificacion, tc.CONSTRAINT_NAME, cc.CHECK_CLAUSE
FROM information_schema.TABLE_CONSTRAINTS tc
INNER JOIN information_schema.CHECK_CONSTRAINTS cc
  ON cc.CONSTRAINT_SCHEMA = tc.CONSTRAINT_SCHEMA
 AND cc.CONSTRAINT_NAME = tc.CONSTRAINT_NAME
WHERE tc.CONSTRAINT_SCHEMA = 'accionpo_pae'
  AND tc.TABLE_NAME = 'PlaneacionRutasDistribucionSedes'
  AND tc.CONSTRAINT_TYPE = 'CHECK';

SELECT 'Conteos posteriores' AS verificacion,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionRutasDistribucion) AS rutas,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionRutasDistribucionSedes) AS asociacionesRutaSede,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionProgramas) AS programas,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionProgramaInstituciones WHERE estado = 1 AND vigente = 1) AS institucionesProgramaActivas,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionProgramaSedes WHERE estado = 1 AND vigente = 1) AS sedesProgramaActivas;

-- Esperado: rutas = 0 y asociacionesRutaSede = 0; los tres conteos de referencia
-- deben conservar los valores obtenidos en RT-01.01. Dos tablas InnoDB utf8mb4_unicode_ci;
-- soporte único (id, programaId, sedeId) en PlaneacionProgramaSedes; una FK de ruta a
-- programa y dos FKs compuestas que impiden mezclar programas en una asociación.
-- RT-01.03 - Verificaciones posteriores de Rutas de distribución por programa.
-- Solo lectura; ejecutar inmediatamente después de RT-01.02_CrearEstructura.sql.

USE `accionpo_pae`;

SELECT 'Tablas creadas' AS verificacion, TABLE_NAME, ENGINE, TABLE_COLLATION, TABLE_ROWS
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'accionpo_pae'
  AND TABLE_NAME IN ('PlaneacionRutasDistribucion', 'PlaneacionRutasDistribucionSedes')
ORDER BY TABLE_NAME;

SELECT 'Columnas de rutas' AS verificacion, TABLE_NAME, ORDINAL_POSITION, COLUMN_NAME,
       COLUMN_TYPE, IS_NULLABLE, COLUMN_DEFAULT, EXTRA
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'accionpo_pae'
  AND TABLE_NAME IN ('PlaneacionRutasDistribucion', 'PlaneacionRutasDistribucionSedes')
ORDER BY TABLE_NAME, ORDINAL_POSITION;

SELECT 'Índices creados y soporte compuesto' AS verificacion, TABLE_NAME, INDEX_NAME, NON_UNIQUE,
       GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX SEPARATOR ', ') AS columnas
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'accionpo_pae'
  AND TABLE_NAME IN ('PlaneacionProgramaSedes', 'PlaneacionRutasDistribucion', 'PlaneacionRutasDistribucionSedes')
GROUP BY TABLE_NAME, INDEX_NAME, NON_UNIQUE
ORDER BY TABLE_NAME, INDEX_NAME;

SELECT 'Claves foráneas de rutas' AS verificacion, kcu.TABLE_NAME, kcu.CONSTRAINT_NAME,
       GROUP_CONCAT(kcu.COLUMN_NAME ORDER BY kcu.ORDINAL_POSITION SEPARATOR ', ') AS columnas,
       kcu.REFERENCED_TABLE_NAME,
       GROUP_CONCAT(kcu.REFERENCED_COLUMN_NAME ORDER BY kcu.ORDINAL_POSITION SEPARATOR ', ') AS columnasReferenciadas,
       rc.UPDATE_RULE, rc.DELETE_RULE
FROM information_schema.KEY_COLUMN_USAGE kcu
INNER JOIN information_schema.REFERENTIAL_CONSTRAINTS rc
  ON rc.CONSTRAINT_SCHEMA = kcu.CONSTRAINT_SCHEMA
 AND rc.CONSTRAINT_NAME = kcu.CONSTRAINT_NAME
WHERE kcu.CONSTRAINT_SCHEMA = 'accionpo_pae'
  AND kcu.TABLE_NAME IN ('PlaneacionRutasDistribucion', 'PlaneacionRutasDistribucionSedes')
  AND kcu.REFERENCED_TABLE_NAME IS NOT NULL
GROUP BY kcu.TABLE_NAME, kcu.CONSTRAINT_NAME, kcu.REFERENCED_TABLE_NAME, rc.UPDATE_RULE, rc.DELETE_RULE
ORDER BY kcu.TABLE_NAME, kcu.CONSTRAINT_NAME;

SELECT 'Restricción CHECK de asociaciones' AS verificacion, tc.CONSTRAINT_NAME, cc.CHECK_CLAUSE
FROM information_schema.TABLE_CONSTRAINTS tc
INNER JOIN information_schema.CHECK_CONSTRAINTS cc
  ON cc.CONSTRAINT_SCHEMA = tc.CONSTRAINT_SCHEMA
 AND cc.CONSTRAINT_NAME = tc.CONSTRAINT_NAME
WHERE tc.CONSTRAINT_SCHEMA = 'accionpo_pae'
  AND tc.TABLE_NAME = 'PlaneacionRutasDistribucionSedes'
  AND tc.CONSTRAINT_TYPE = 'CHECK';

SELECT 'Conteos posteriores' AS verificacion,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionRutasDistribucion) AS rutas,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionRutasDistribucionSedes) AS asociacionesRutaSede,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionProgramas) AS programas,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionProgramaInstituciones WHERE estado = 1 AND vigente = 1) AS institucionesProgramaActivas,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionProgramaSedes WHERE estado = 1 AND vigente = 1) AS sedesProgramaActivas;

-- Esperado: rutas = 0 y asociacionesRutaSede = 0; los tres conteos de referencia
-- deben conservar los valores obtenidos en RT-01.01. Dos tablas InnoDB utf8mb4_unicode_ci;
-- soporte único (id, programaId, sedeId) en PlaneacionProgramaSedes; una FK de ruta a
-- programa y dos FKs compuestas que impiden mezclar programas en una asociación.
