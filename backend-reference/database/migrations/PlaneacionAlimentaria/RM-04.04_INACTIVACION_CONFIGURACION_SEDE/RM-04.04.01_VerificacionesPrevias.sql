-- RM-04.04. Validaciones previas. No modifica estructura ni datos.
USE `accionpo_pae`;

SELECT VERSION() AS versionMotor,
       CASE
         WHEN VERSION() LIKE '%MariaDB%' THEN 'MariaDB'
         WHEN VERSION() REGEXP '^8\\.' THEN 'MySQL 8+'
         ELSE 'Motor no compatible con CHECK exigible'
       END AS compatibilidadCheck;

SELECT COUNT(*) AS totalCoberturas,
       COALESCE(SUM(cantidad), 0) AS sumaCantidades,
       COALESCE(SUM(version), 0) AS sumaVersiones,
       MIN(id) AS coberturaIdMinimo,
       MAX(id) AS coberturaIdMaximo
FROM PlaneacionCoberturas;

SELECT COUNT(*) AS totalHistoricos,
       COALESCE(SUM(cantidadNueva), 0) AS sumaHistoricaNueva,
       MIN(id) AS historicoIdMinimo,
       MAX(id) AS historicoIdMaximo
FROM PlaneacionCoberturasHistorial;

-- Debe devolver cero. Se deja el detalle para diagnóstico antes de ejecutar 02.
SELECT pc.id, pc.programaId, pc.sedeId, pc.jornadaId, pc.modalidadId,
       pc.grupoBeneficiarioId, pc.programaSedeJornadaModalidadId,
       pc.programaSedeJornadaModalidadGrupoId
FROM PlaneacionCoberturas pc
LEFT JOIN PlaneacionProgramaSedeJornadaModalidadGrupos og
  ON og.id = pc.programaSedeJornadaModalidadGrupoId
WHERE og.id IS NULL;

-- Debe devolver cero: no se migran como activas coberturas ligadas a grupos inactivos.
SELECT pc.id, pc.programaSedeJornadaModalidadGrupoId, og.estado, og.vigente,
       og.cerradoAt
FROM PlaneacionCoberturas pc
INNER JOIN PlaneacionProgramaSedeJornadaModalidadGrupos og
  ON og.id = pc.programaSedeJornadaModalidadGrupoId
WHERE NOT (og.estado = 1 AND og.vigente IS NOT NULL AND og.vigente = 1);

-- Debe devolver cero: no se migran como activas coberturas ligadas a jornadas inactivas.
SELECT pc.id, pc.programaSedeJornadaModalidadId, jm.estado, jm.vigente,
       jm.cerradoAt
FROM PlaneacionCoberturas pc
INNER JOIN PlaneacionProgramaSedesJornadasModalidades jm
  ON jm.id = pc.programaSedeJornadaModalidadId
WHERE NOT (jm.estado = 1 AND jm.vigente IS NOT NULL AND jm.vigente = 1);

-- Debe devolver cero: comparación completa de la llave operativa almacenada.
SELECT pc.id,
       pc.programaId AS coberturaProgramaId, og.programaId AS grupoProgramaId,
       pc.sedeId AS coberturaSedeId, og.sedeId AS grupoSedeId,
       pc.jornadaId AS coberturaJornadaId, og.jornadaId AS grupoJornadaId,
       pc.modalidadId AS coberturaModalidadId, og.modalidadId AS grupoModalidadId,
       pc.grupoBeneficiarioId AS coberturaGrupoId, og.grupoBeneficiarioId AS grupoGrupoId,
       pc.programaSedeJornadaModalidadId AS coberturaJornadaModalidadId,
       og.programaSedeJornadaModalidadId AS grupoJornadaModalidadId
FROM PlaneacionCoberturas pc
INNER JOIN PlaneacionProgramaSedeJornadaModalidadGrupos og
  ON og.id = pc.programaSedeJornadaModalidadGrupoId
WHERE pc.programaId <> og.programaId
   OR pc.sedeId <> og.sedeId
   OR pc.jornadaId <> og.jornadaId
   OR pc.modalidadId <> og.modalidadId
   OR pc.grupoBeneficiarioId <> og.grupoBeneficiarioId
   OR pc.programaSedeJornadaModalidadId <> og.programaSedeJornadaModalidadId;

-- Debe devolver cero. La llave anterior debe seguir protegiendo estos duplicados.
SELECT programaId, sedeId, jornadaId, modalidadId, grupoBeneficiarioId,
       COUNT(*) AS total
FROM PlaneacionCoberturas
GROUP BY programaId, sedeId, jornadaId, modalidadId, grupoBeneficiarioId
HAVING COUNT(*) > 1;

SELECT TABLE_NAME, INDEX_NAME, NON_UNIQUE,
       GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX) AS columnas
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME IN ('PlaneacionCoberturas', 'PlaneacionProgramaSedeJornadaModalidadGrupos')
GROUP BY TABLE_NAME, INDEX_NAME, NON_UNIQUE
ORDER BY TABLE_NAME, INDEX_NAME;

-- Dependencias FK declaradas sobre PlaneacionCoberturas.
SELECT TABLE_NAME, CONSTRAINT_NAME, COLUMN_NAME,
       REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE REFERENCED_TABLE_SCHEMA = DATABASE()
  AND REFERENCED_TABLE_NAME = 'PlaneacionCoberturas'
ORDER BY TABLE_NAME, CONSTRAINT_NAME, ORDINAL_POSITION;

-- Tipos reales de auditoría: deben ser compatibles antes de crear cerradoBy.
SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND (
    (TABLE_NAME = 'PlaneacionCoberturas' AND COLUMN_NAME IN ('createdBy', 'updatedBy'))
    OR (TABLE_NAME = 'PlaneacionProgramaSedeJornadaModalidadGrupos' AND COLUMN_NAME IN ('createdBy', 'updatedBy'))
    OR (TABLE_NAME = 'usuarios' AND COLUMN_NAME = 'id')
  )
ORDER BY TABLE_NAME, COLUMN_NAME;

-- Auditoría existente de cierres de grupo: muestra por qué se requiere motivoCierre.
SELECT COUNT(*) AS gruposHistoricos,
       SUM(CASE WHEN cerradoAt IS NULL OR updatedBy IS NULL THEN 1 ELSE 0 END) AS historicosSinAuditoriaBasica
FROM PlaneacionProgramaSedeJornadaModalidadGrupos
WHERE NOT (estado = 1 AND vigente IS NOT NULL AND vigente = 1);
