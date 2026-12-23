-- Actualización no destructiva de códigos para Planeación Alimentaria.
-- Ejecutar una sola vez en cada base de datos, después de las migraciones base.
-- Compatible con MariaDB: cada operación verifica su existencia previamente.

SET @schema_name = DATABASE();

-- Instituciones: restaura el código DANE institucional y su índice único.
SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `PlaneacionInstitucionesEducativas` ADD COLUMN `codigoDane` CHAR(12) NULL DEFAULT NULL AFTER `municipioId`',
    'SELECT 1'
) INTO @sql
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = @schema_name
  AND TABLE_NAME = 'PlaneacionInstitucionesEducativas'
  AND COLUMN_NAME = 'codigoDane';
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `PlaneacionInstitucionesEducativas` ADD UNIQUE KEY `uq_planeacion_instituciones_codigo_dane` (`codigoDane`)',
    'SELECT 1'
) INTO @sql
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = @schema_name
  AND TABLE_NAME = 'PlaneacionInstitucionesEducativas'
  AND INDEX_NAME = 'uq_planeacion_instituciones_codigo_dane';
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- Sedes: ambos códigos son opcionales, textuales y no tienen unicidad.
SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `PlaneacionSedesEducativas` ADD COLUMN `codigoDane` VARCHAR(50) NULL DEFAULT NULL AFTER `municipioId`',
    'SELECT 1'
) INTO @sql
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = @schema_name
  AND TABLE_NAME = 'PlaneacionSedesEducativas'
  AND COLUMN_NAME = 'codigoDane';
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `PlaneacionSedesEducativas` ADD COLUMN `codigoInterface` VARCHAR(50) NULL DEFAULT NULL AFTER `codigoDane`',
    'SELECT 1'
) INTO @sql
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = @schema_name
  AND TABLE_NAME = 'PlaneacionSedesEducativas'
  AND COLUMN_NAME = 'codigoInterface';
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
