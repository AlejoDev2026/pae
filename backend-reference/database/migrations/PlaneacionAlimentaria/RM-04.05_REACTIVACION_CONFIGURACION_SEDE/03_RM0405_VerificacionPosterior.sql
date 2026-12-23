-- RM-04.05. Verificación posterior. Solo lectura.
USE `accionpo_pae`;
SELECT DATABASE() AS baseActual;

SELECT TABLE_NAME,COLUMN_NAME,COLUMN_TYPE,IS_NULLABLE,COLUMN_DEFAULT
FROM `information_schema`.COLUMNS
WHERE TABLE_SCHEMA='accionpo_pae'
  AND ((TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' AND COLUMN_NAME='grupoOrigenReactivacionId')
    OR (TABLE_NAME='PlaneacionCoberturas' AND COLUMN_NAME='coberturaOrigenReactivacionId')
    OR (TABLE_NAME='PlaneacionCoberturasHistorial' AND COLUMN_NAME='origen'))
ORDER BY TABLE_NAME,COLUMN_NAME;

SELECT TABLE_NAME,INDEX_NAME,NON_UNIQUE,GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX) AS columnas
FROM `information_schema`.STATISTICS
WHERE TABLE_SCHEMA='accionpo_pae'
  AND ((TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' AND INDEX_NAME='idx_PPSJMG_origen_reactivacion')
    OR (TABLE_NAME='PlaneacionCoberturas' AND INDEX_NAME='idx_PC_origen_reactivacion'))
GROUP BY TABLE_NAME,INDEX_NAME,NON_UNIQUE;

SELECT TABLE_NAME,CONSTRAINT_NAME,CONSTRAINT_TYPE
FROM `information_schema`.TABLE_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA='accionpo_pae'
  AND CONSTRAINT_NAME IN ('fk_PPSJMG_origen_reactivacion','fk_PC_origen_reactivacion')
ORDER BY TABLE_NAME,CONSTRAINT_NAME;

SELECT TABLE_NAME,CONSTRAINT_NAME,COLUMN_NAME,REFERENCED_TABLE_NAME,REFERENCED_COLUMN_NAME
FROM `information_schema`.KEY_COLUMN_USAGE
WHERE CONSTRAINT_SCHEMA='accionpo_pae'
  AND CONSTRAINT_NAME IN ('fk_PPSJMG_origen_reactivacion','fk_PC_origen_reactivacion')
ORDER BY TABLE_NAME,CONSTRAINT_NAME;

SELECT r.TABLE_NAME,r.CONSTRAINT_NAME,r.UPDATE_RULE,r.DELETE_RULE
FROM `information_schema`.REFERENTIAL_CONSTRAINTS r
WHERE r.CONSTRAINT_SCHEMA='accionpo_pae' AND r.CONSTRAINT_NAME IN ('fk_PPSJMG_origen_reactivacion','fk_PC_origen_reactivacion');

-- Debe devolver cero: no se permiten autoreferencias ni orígenes inexistentes.
SELECT id,grupoOrigenReactivacionId FROM `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos` WHERE grupoOrigenReactivacionId=id
UNION ALL SELECT id,coberturaOrigenReactivacionId FROM `accionpo_pae`.`PlaneacionCoberturas` WHERE coberturaOrigenReactivacionId=id;

SELECT g.id,g.grupoOrigenReactivacionId FROM `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos` g LEFT JOIN `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos` o ON o.id=g.grupoOrigenReactivacionId WHERE g.grupoOrigenReactivacionId IS NOT NULL AND o.id IS NULL;
SELECT c.id,c.coberturaOrigenReactivacionId FROM `accionpo_pae`.`PlaneacionCoberturas` c LEFT JOIN `accionpo_pae`.`PlaneacionCoberturas` o ON o.id=c.coberturaOrigenReactivacionId WHERE c.coberturaOrigenReactivacionId IS NOT NULL AND o.id IS NULL;

SELECT TABLE_NAME,INDEX_NAME,NON_UNIQUE,GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX) columnas
FROM `information_schema`.STATISTICS WHERE TABLE_SCHEMA='accionpo_pae' AND ((TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' AND INDEX_NAME='uq_PPSJMG_grupo_vigente') OR (TABLE_NAME='PlaneacionCoberturas' AND INDEX_NAME='uq_PlaneacionCoberturas_contexto_vigente'))
GROUP BY TABLE_NAME,INDEX_NAME;

SELECT programaSedeJornadaModalidadId,grupoBeneficiarioId,COUNT(*) AS total
FROM `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos` WHERE estado=1 AND vigente=1
GROUP BY programaSedeJornadaModalidadId,grupoBeneficiarioId HAVING COUNT(*)>1;
SELECT programaId,sedeId,jornadaId,modalidadId,grupoBeneficiarioId,COUNT(*) AS total
FROM `accionpo_pae`.`PlaneacionCoberturas` WHERE estado=1 AND vigente=1
GROUP BY programaId,sedeId,jornadaId,modalidadId,grupoBeneficiarioId HAVING COUNT(*)>1;

SELECT 'grupos' entidad,COUNT(*) total,COALESCE(SUM(grupoOrigenReactivacionId IS NOT NULL),0) conOrigen FROM `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos`
UNION ALL SELECT 'coberturas',COUNT(*),COALESCE(SUM(coberturaOrigenReactivacionId IS NOT NULL),0) FROM `accionpo_pae`.`PlaneacionCoberturas`
UNION ALL SELECT 'historialCoberturas',COUNT(*),COALESCE(SUM(origen='REACTIVACION'),0) FROM `accionpo_pae`.`PlaneacionCoberturasHistorial`;

SELECT 'grupos' AS entidad,COUNT(*) AS total,COALESCE(SUM(estado=1 AND vigente=1),0) AS activos FROM `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos`
UNION ALL SELECT 'coberturas',COUNT(*),COALESCE(SUM(estado=1 AND vigente=1),0) FROM `accionpo_pae`.`PlaneacionCoberturas`
UNION ALL SELECT 'historialCoberturas',COUNT(*),NULL FROM `accionpo_pae`.`PlaneacionCoberturasHistorial`;
