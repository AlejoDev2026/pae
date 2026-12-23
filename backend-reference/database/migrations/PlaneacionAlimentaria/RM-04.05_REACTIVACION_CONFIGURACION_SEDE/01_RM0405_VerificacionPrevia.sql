-- RM-04.05. Verificación previa. Solo lectura; no modifica datos ni estructura.
USE `accionpo_pae`;
SELECT DATABASE() AS baseActual;

SELECT VERSION() AS versionMotor, DATABASE() AS baseActual;

SELECT TABLE_NAME, ENGINE, TABLE_COLLATION
FROM `information_schema`.TABLES
WHERE TABLE_SCHEMA='accionpo_pae'
  AND TABLE_NAME IN ('PlaneacionProgramaSedeJornadaModalidadGrupos','PlaneacionCoberturas','PlaneacionCoberturasHistorial');

-- PK exactas; las futuras columnas deben ser idénticas a estas definiciones.
SELECT TABLE_NAME,COLUMN_NAME,COLUMN_TYPE,IS_NULLABLE,COLUMN_DEFAULT,EXTRA,CHARACTER_SET_NAME,COLLATION_NAME
FROM `information_schema`.COLUMNS
WHERE TABLE_SCHEMA='accionpo_pae' AND COLUMN_NAME='id'
  AND TABLE_NAME IN ('PlaneacionProgramaSedeJornadaModalidadGrupos','PlaneacionCoberturas');

-- Incluye tipo, nulabilidad, default, charset y collation de origen.
SELECT TABLE_NAME,COLUMN_NAME,COLUMN_TYPE,IS_NULLABLE,COLUMN_DEFAULT,EXTRA,CHARACTER_SET_NAME,COLLATION_NAME
FROM `information_schema`.COLUMNS
WHERE TABLE_SCHEMA='accionpo_pae'
  AND ((TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' AND COLUMN_NAME IN ('id','estado','vigente','cerradoAt','motivoCierre','grupoOrigenReactivacionId'))
    OR (TABLE_NAME='PlaneacionCoberturas' AND COLUMN_NAME IN ('id','estado','vigente','cerradoAt','cerradoBy','motivoCierre','coberturaOrigenReactivacionId'))
    OR (TABLE_NAME='PlaneacionCoberturasHistorial' AND COLUMN_NAME='origen'))
ORDER BY TABLE_NAME,ORDINAL_POSITION;

SELECT TABLE_NAME,INDEX_NAME,NON_UNIQUE,GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX) AS columnas
FROM `information_schema`.STATISTICS
WHERE TABLE_SCHEMA='accionpo_pae'
  AND TABLE_NAME IN ('PlaneacionProgramaSedeJornadaModalidadGrupos','PlaneacionCoberturas','PlaneacionCoberturasHistorial')
GROUP BY TABLE_NAME,INDEX_NAME,NON_UNIQUE ORDER BY TABLE_NAME,INDEX_NAME;

SELECT TABLE_NAME,CONSTRAINT_NAME,CONSTRAINT_TYPE
FROM `information_schema`.TABLE_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA='accionpo_pae'
  AND TABLE_NAME IN ('PlaneacionProgramaSedeJornadaModalidadGrupos','PlaneacionCoberturas','PlaneacionCoberturasHistorial')
ORDER BY TABLE_NAME,CONSTRAINT_TYPE,CONSTRAINT_NAME;

SELECT TABLE_NAME,CONSTRAINT_NAME,COLUMN_NAME,REFERENCED_TABLE_NAME,REFERENCED_COLUMN_NAME
FROM `information_schema`.KEY_COLUMN_USAGE
WHERE CONSTRAINT_SCHEMA='accionpo_pae'
  AND TABLE_NAME IN ('PlaneacionProgramaSedeJornadaModalidadGrupos','PlaneacionCoberturas')
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME,CONSTRAINT_NAME,ORDINAL_POSITION;

-- Dependencias salientes y entrantes, con las reglas referenciales completas.
SELECT k.TABLE_NAME,k.CONSTRAINT_NAME,k.COLUMN_NAME,k.REFERENCED_TABLE_NAME,k.REFERENCED_COLUMN_NAME,
       r.UPDATE_RULE,r.DELETE_RULE,'saliente' AS direccion
FROM `information_schema`.KEY_COLUMN_USAGE k
LEFT JOIN `information_schema`.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME
WHERE k.CONSTRAINT_SCHEMA='accionpo_pae' AND k.TABLE_NAME IN ('PlaneacionProgramaSedeJornadaModalidadGrupos','PlaneacionCoberturas') AND k.REFERENCED_TABLE_NAME IS NOT NULL
UNION ALL
SELECT k.TABLE_NAME,k.CONSTRAINT_NAME,k.COLUMN_NAME,k.REFERENCED_TABLE_NAME,k.REFERENCED_COLUMN_NAME,
       r.UPDATE_RULE,r.DELETE_RULE,'entrante'
FROM `information_schema`.KEY_COLUMN_USAGE k
LEFT JOIN `information_schema`.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME
WHERE k.CONSTRAINT_SCHEMA='accionpo_pae' AND k.REFERENCED_TABLE_NAME IN ('PlaneacionProgramaSedeJornadaModalidadGrupos','PlaneacionCoberturas')
ORDER BY direccion,TABLE_NAME,CONSTRAINT_NAME;

-- Debe devolver cero: la unicidad operativa vigente no puede estar vulnerada.
SELECT programaSedeJornadaModalidadId,grupoBeneficiarioId,COUNT(*) AS total
FROM `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos`
WHERE estado=1 AND vigente=1
GROUP BY programaSedeJornadaModalidadId,grupoBeneficiarioId HAVING COUNT(*)>1;

SELECT programaId,sedeId,jornadaId,modalidadId,grupoBeneficiarioId,COUNT(*) AS total
FROM `accionpo_pae`.`PlaneacionCoberturas`
WHERE estado=1 AND vigente=1
GROUP BY programaId,sedeId,jornadaId,modalidadId,grupoBeneficiarioId HAVING COUNT(*)>1;

-- Debe devolver cero: toda cobertura conserva su contexto operativo referenciable.
SELECT pc.id
FROM `accionpo_pae`.`PlaneacionCoberturas` pc
LEFT JOIN `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos` og ON og.id=pc.programaSedeJornadaModalidadGrupoId
WHERE og.id IS NULL;

-- Deben devolver cero conforme a las reglas de vigencia actuales.
SELECT id,estado,vigente,cerradoAt FROM `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos`
WHERE NOT ((estado <=> 1 AND vigente <=> 1 AND cerradoAt IS NULL) OR (estado <=> 0 AND vigente IS NULL AND cerradoAt IS NOT NULL));
SELECT id,estado,vigente,cerradoAt,cerradoBy,motivoCierre FROM `accionpo_pae`.`PlaneacionCoberturas`
WHERE NOT ((estado <=> 1 AND vigente <=> 1 AND cerradoAt IS NULL AND cerradoBy IS NULL AND motivoCierre IS NULL) OR (estado <=> 0 AND vigente IS NULL AND cerradoAt IS NOT NULL AND cerradoBy IS NOT NULL AND motivoCierre IS NOT NULL AND CHAR_LENGTH(TRIM(motivoCierre))>0));

SELECT 'grupos' AS entidad,COUNT(*) AS total,COALESCE(SUM(estado=1 AND vigente=1),0) AS activos FROM `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos`
UNION ALL SELECT 'coberturas',COUNT(*),COALESCE(SUM(estado=1 AND vigente=1),0) FROM `accionpo_pae`.`PlaneacionCoberturas`
UNION ALL SELECT 'historialCoberturas',COUNT(*),NULL FROM `accionpo_pae`.`PlaneacionCoberturasHistorial`;
