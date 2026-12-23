-- RM-04.04. Verificaciones posteriores. No modifica datos.
USE `accionpo_pae`;

SELECT VERSION() AS versionMotor;

SELECT COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_DEFAULT
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA=DATABASE() AND (
  (TABLE_NAME='PlaneacionCoberturas' AND COLUMN_NAME IN ('estado','vigente','cerradoAt','cerradoBy','motivoCierre'))
  OR (TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' AND COLUMN_NAME='motivoCierre')
)
ORDER BY TABLE_NAME, ORDINAL_POSITION;

SELECT INDEX_NAME, NON_UNIQUE, GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX) AS columnas
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='PlaneacionCoberturas'
GROUP BY INDEX_NAME, NON_UNIQUE
ORDER BY INDEX_NAME;

SELECT CONSTRAINT_NAME, CHECK_CLAUSE
FROM information_schema.CHECK_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA=DATABASE()
  AND CONSTRAINT_NAME='chk_PlaneacionCoberturas_vigencia';

SELECT COUNT(*) AS totalCoberturas,
       COALESCE(SUM(cantidad),0) AS sumaCantidades,
       COALESCE(SUM(version),0) AS sumaVersiones,
       SUM(CASE WHEN estado=1 AND vigente=1 THEN 1 ELSE 0 END) AS activas,
       SUM(CASE WHEN estado=0 AND vigente IS NULL THEN 1 ELSE 0 END) AS historicas
FROM PlaneacionCoberturas;

-- Debe devolver cero: no pueden coexistir dos coberturas activas de la misma combinación.
SELECT programaId,sedeId,jornadaId,modalidadId,grupoBeneficiarioId,COUNT(*) AS totalActivas
FROM PlaneacionCoberturas
WHERE estado=1 AND vigente=1
GROUP BY programaId,sedeId,jornadaId,modalidadId,grupoBeneficiarioId
HAVING COUNT(*)>1;

-- Debe devolver cero: ningún estado inconsistente debe superar el CHECK.
SELECT id,estado,vigente,cerradoAt,cerradoBy,motivoCierre
FROM PlaneacionCoberturas
WHERE NOT (
  (estado=1 AND vigente IS NOT NULL AND vigente=1 AND cerradoAt IS NULL AND cerradoBy IS NULL AND motivoCierre IS NULL)
  OR
  (estado=0 AND vigente IS NULL AND cerradoAt IS NOT NULL AND cerradoBy IS NOT NULL AND motivoCierre IS NOT NULL AND CHAR_LENGTH(TRIM(motivoCierre))>0)
);

SELECT COUNT(*) AS totalHistoricos,
       COALESCE(SUM(cantidadNueva),0) AS sumaHistoricaNueva,
       MIN(id) AS historicoIdMinimo,
       MAX(id) AS historicoIdMaximo
FROM PlaneacionCoberturasHistorial;
