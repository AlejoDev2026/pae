-- RT-01.01 - Verificaciones previas de Rutas de distribución por programa.
-- Solo lectura. No ejecutar la creación si falla alguna condición indicada al final.

USE `accionpo_pae`;

SELECT 'Motor y base de datos' AS verificacion, DATABASE() AS baseSeleccionada,
       VERSION() AS versionMotor, @@version_comment AS comentarioMotor;
SHOW VARIABLES LIKE 'foreign_key_checks';
SHOW VARIABLES LIKE 'check_constraint_checks';

SELECT 'Tablas destino' AS verificacion, TABLE_NAME, ENGINE, TABLE_COLLATION
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'accionpo_pae'
  AND TABLE_NAME IN ('PlaneacionRutasDistribucion', 'PlaneacionRutasDistribucionSedes')
ORDER BY TABLE_NAME;

SELECT 'Tablas padre requeridas' AS verificacion, TABLE_NAME, ENGINE, TABLE_COLLATION
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'accionpo_pae'
  AND TABLE_NAME IN (
    'PlaneacionProgramas', 'PlaneacionProgramaSedes', 'PlaneacionInstitucionesEducativas',
    'PlaneacionSedesEducativas', 'PlaneacionMunicipios'
  )
ORDER BY TABLE_NAME;

SELECT 'Columnas para relaciones' AS verificacion, TABLE_NAME, COLUMN_NAME,
       COLUMN_TYPE, IS_NULLABLE, COLUMN_KEY, CHARACTER_SET_NAME, COLLATION_NAME
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'accionpo_pae'
  AND (
    (TABLE_NAME = 'PlaneacionProgramas' AND COLUMN_NAME = 'id')
    OR (TABLE_NAME = 'PlaneacionProgramaSedes'
        AND COLUMN_NAME IN ('id', 'programaId', 'institucionId', 'sedeId', 'estado', 'vigente'))
    OR (TABLE_NAME = 'PlaneacionInstitucionesEducativas'
        AND COLUMN_NAME IN ('id', 'nombre', 'codigoDane', 'estado'))
    OR (TABLE_NAME = 'PlaneacionSedesEducativas'
        AND COLUMN_NAME IN ('id', 'nombre', 'codigoDane', 'municipioId', 'tipoZona', 'estado'))
    OR (TABLE_NAME = 'PlaneacionMunicipios' AND COLUMN_NAME IN ('id', 'nombre', 'estado'))
  )
ORDER BY TABLE_NAME, ORDINAL_POSITION;

SELECT 'Índices actuales requeridos' AS verificacion, TABLE_NAME, INDEX_NAME, NON_UNIQUE,
       GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX SEPARATOR ', ') AS columnas
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'accionpo_pae'
  AND TABLE_NAME IN ('PlaneacionProgramas', 'PlaneacionProgramaSedes')
GROUP BY TABLE_NAME, INDEX_NAME, NON_UNIQUE
ORDER BY TABLE_NAME, INDEX_NAME;

SELECT 'Claves foráneas existentes de ProgramaSedes' AS verificacion, kcu.CONSTRAINT_NAME,
       GROUP_CONCAT(kcu.COLUMN_NAME ORDER BY kcu.ORDINAL_POSITION SEPARATOR ', ') AS columnas,
       kcu.REFERENCED_TABLE_NAME,
       GROUP_CONCAT(kcu.REFERENCED_COLUMN_NAME ORDER BY kcu.ORDINAL_POSITION SEPARATOR ', ') AS columnasReferenciadas
FROM information_schema.KEY_COLUMN_USAGE kcu
WHERE kcu.CONSTRAINT_SCHEMA = 'accionpo_pae'
  AND kcu.TABLE_NAME = 'PlaneacionProgramaSedes'
  AND kcu.REFERENCED_TABLE_NAME IS NOT NULL
GROUP BY kcu.CONSTRAINT_NAME, kcu.REFERENCED_TABLE_NAME
ORDER BY kcu.CONSTRAINT_NAME;

SELECT 'Vínculos activos de sedes por programa' AS verificacion,
       programaId, sedeId, COUNT(*) AS cantidad
FROM accionpo_pae.PlaneacionProgramaSedes
WHERE estado = 1 AND vigente = 1
GROUP BY programaId, sedeId
HAVING COUNT(*) > 1;

SELECT 'Conteos de referencia' AS verificacion,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionProgramas) AS programas,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionProgramaInstituciones WHERE estado = 1 AND vigente = 1) AS institucionesProgramaActivas,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionProgramaSedes WHERE estado = 1 AND vigente = 1) AS sedesProgramaActivas;

-- Condiciones para continuar:
-- 1. DATABASE() debe ser accionpo_pae y FOREIGN_KEY_CHECKS debe estar habilitado.
-- 2. Las dos tablas destino no deben existir.
-- 3. Todas las tablas padre deben existir en InnoDB.
-- 4. PlaneacionProgramaSedes debe tener PK id y la llave única activa
--    (programaId, sedeId, vigente); no debe devolver duplicados activos.
-- 5. Si check_constraint_checks existe en el motor, debe estar habilitado.
