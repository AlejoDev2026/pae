-- CAL-01.01 - Verificaciones previas del Calendario Alimentario.
-- Solo lectura. No ejecutar la creación si alguna verificación estructural falla.

USE `accionpo_pae`;

SELECT 'Motor y base de datos' AS verificacion, DATABASE() AS baseSeleccionada,
       VERSION() AS versionMotor, @@version_comment AS comentarioMotor;
SHOW VARIABLES LIKE 'foreign_key_checks';
SHOW VARIABLES LIKE 'check_constraint_checks';

SELECT 'Tabla destino' AS verificacion, TABLE_SCHEMA, TABLE_NAME, ENGINE, TABLE_COLLATION
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'accionpo_pae'
  AND TABLE_NAME = 'PlaneacionProgramaCalendarioMenus';

SELECT 'Tablas padre requeridas' AS verificacion, TABLE_NAME, ENGINE, TABLE_COLLATION
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'accionpo_pae'
  AND TABLE_NAME IN ('PlaneacionProgramaModalidades', 'PlaneacionProgramaMenusModalidades')
ORDER BY TABLE_NAME;

SELECT 'Columnas padre para FK' AS verificacion, TABLE_NAME, COLUMN_NAME,
       COLUMN_TYPE, IS_NULLABLE, COLUMN_KEY, CHARACTER_SET_NAME, COLLATION_NAME
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'accionpo_pae'
  AND (
    (TABLE_NAME = 'PlaneacionProgramaModalidades'
      AND COLUMN_NAME IN ('id', 'programaId', 'modalidadId'))
    OR
    (TABLE_NAME = 'PlaneacionProgramaMenusModalidades'
      AND COLUMN_NAME IN ('id', 'menuId', 'programaModalidadId', 'programaId', 'modalidadId'))
  )
ORDER BY TABLE_NAME, ORDINAL_POSITION;

SELECT 'Índices únicos padre requeridos' AS verificacion, TABLE_NAME, INDEX_NAME,
       NON_UNIQUE, GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX SEPARATOR ', ') AS columnas
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'accionpo_pae'
  AND TABLE_NAME IN ('PlaneacionProgramaModalidades', 'PlaneacionProgramaMenusModalidades')
GROUP BY TABLE_NAME, INDEX_NAME, NON_UNIQUE
HAVING (TABLE_NAME = 'PlaneacionProgramaModalidades'
        AND NON_UNIQUE = 0
        AND GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX SEPARATOR ',') = 'id,programaId,modalidadId')
    OR (TABLE_NAME = 'PlaneacionProgramaMenusModalidades'
        AND NON_UNIQUE = 0
        AND GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX SEPARATOR ',') = 'id,menuId,programaModalidadId,programaId,modalidadId');

SELECT 'FK existentes de tablas padre' AS verificacion, TABLE_NAME, CONSTRAINT_NAME,
       REFERENCED_TABLE_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'accionpo_pae'
  AND TABLE_NAME IN ('PlaneacionProgramaModalidades', 'PlaneacionProgramaMenusModalidades')
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, CONSTRAINT_NAME, ORDINAL_POSITION;

SELECT 'Restricciones CHECK disponibles' AS verificacion, tc.TABLE_NAME, tc.CONSTRAINT_NAME,
       cc.CHECK_CLAUSE
FROM information_schema.CHECK_CONSTRAINTS cc
INNER JOIN information_schema.TABLE_CONSTRAINTS tc
  ON tc.CONSTRAINT_SCHEMA = cc.CONSTRAINT_SCHEMA
 AND tc.CONSTRAINT_NAME = cc.CONSTRAINT_NAME
WHERE tc.CONSTRAINT_SCHEMA = 'accionpo_pae'
  AND cc.CONSTRAINT_SCHEMA = 'accionpo_pae'
  AND tc.TABLE_NAME IN ('PlaneacionProgramaModalidades', 'PlaneacionProgramaMenusModalidades')
ORDER BY tc.TABLE_NAME, tc.CONSTRAINT_NAME;

SELECT 'Conteos de referencias existentes' AS verificacion,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionProgramas) AS programas,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionProgramaModalidades) AS programaModalidades,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionProgramaMenus) AS menus,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionProgramaMenusModalidades) AS menuModalidades;

-- Condiciones para continuar:
-- 1. DATABASE() debe ser accionpo_pae.
-- 2. La tabla destino no debe existir.
-- 3. Deben existir ambas tablas padre en InnoDB.
-- 4. Las consultas de índices deben devolver las dos llaves únicas compuestas.
-- 5. foreign_key_checks debe estar habilitado.
-- 6. check_constraint_checks debe estar habilitado cuando la variable exista en el motor.
