-- RM-04.05.01. Verificacion previa de complemento para elegibilidad y auditoria.
-- Solo lectura. Ejecutar despues de RM-04.05 y antes de 02.
USE `accionpo_pae`;
SELECT DATABASE() AS baseActual;

SELECT VERSION() AS versionMotor, DATABASE() AS baseActual, @@foreign_key_checks AS foreignKeyChecks;

-- RM-04.05 debe estar completa: no se reconstruye ni se modifica su estructura.
SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_DEFAULT,
       CHARACTER_SET_NAME, COLLATION_NAME
FROM `information_schema`.`COLUMNS`
WHERE TABLE_SCHEMA='accionpo_pae'
  AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos'
  AND COLUMN_NAME IN ('id','estado','vigente','cerradoAt','motivoCierre',
                      'grupoOrigenReactivacionId','createdBy','updatedBy','createdAt','updatedAt')
ORDER BY ORDINAL_POSITION;

SELECT INDEX_NAME, NON_UNIQUE, GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX) AS columnas
FROM `information_schema`.`STATISTICS`
WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos'
GROUP BY INDEX_NAME, NON_UNIQUE ORDER BY INDEX_NAME;

SELECT k.CONSTRAINT_NAME, k.COLUMN_NAME, k.REFERENCED_TABLE_NAME,
       k.REFERENCED_COLUMN_NAME, r.UPDATE_RULE, r.DELETE_RULE
FROM `information_schema`.`KEY_COLUMN_USAGE` k
LEFT JOIN `information_schema`.`REFERENTIAL_CONSTRAINTS` r
  ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME
WHERE k.CONSTRAINT_SCHEMA='accionpo_pae'
  AND k.TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos'
  AND k.REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY k.CONSTRAINT_NAME, k.ORDINAL_POSITION;

-- Evidencia de que createdBy/createdAt son la auditoria no mutable de la nueva asociacion.
-- updatedBy/updatedAt registran modificaciones posteriores; por ello no se agrega reactivadoBy ni fecha redundante.
SELECT COUNT(*) AS totalGrupos,
       SUM(createdBy IS NULL) AS sinCreatedBy,
       SUM(createdAt IS NULL) AS sinCreatedAt,
       SUM(updatedBy IS NULL) AS sinUpdatedBy,
       SUM(updatedAt IS NULL) AS sinUpdatedAt
FROM `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos`;

-- Prerrequisito de RM-04.05. Debe devolver 1 antes de continuar con RM-04.05.01.
-- No se consulta grupoOrigenReactivacionId directamente aquí: esta verificación también
-- debe poder ejecutarse de forma segura para informar si RM-04.05 aún no fue aplicada.
SELECT COUNT(*) AS columnaGrupoOrigenReactivacionDisponible
FROM `information_schema`.`COLUMNS`
WHERE TABLE_SCHEMA='accionpo_pae'
  AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos'
  AND COLUMN_NAME='grupoOrigenReactivacionId';

-- Revision humana de historicos; no clasifica ni actualiza registros existentes.
SELECT g.id AS grupoId,
       p.codigo AS programaCodigo, p.nombre AS programa,
       i.codigoDane AS institucionCodigoDane, i.nombre AS institucion,
       s.codigoDane AS sedeCodigoDane, s.nombre AS sede,
       j.codigo AS jornadaCodigo, j.nombre AS jornada,
       m.codigo AS modalidadCodigo, m.nombre AS modalidad,
       gb.codigo AS grupoCodigo, gb.nombre AS grupoBeneficiario,
       g.estado, g.vigente, g.cerradoAt, g.createdBy AS usuarioCreacion,
       g.updatedBy AS usuarioUltimaActualizacion, g.motivoCierre,
       c.id AS coberturaHistoricaId, c.cantidad AS coberturaHistoricaCantidad,
       c.version AS coberturaHistoricaVersion, c.cerradoAt AS coberturaHistoricaCerradoAt,
       c.createdBy AS coberturaHistoricaCreatedBy
FROM `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos` g
LEFT JOIN `accionpo_pae`.`PlaneacionProgramas` p ON p.id=g.programaId
LEFT JOIN `accionpo_pae`.`PlaneacionProgramaSedes` ps ON ps.id=g.programaSedeId
LEFT JOIN `accionpo_pae`.`PlaneacionInstitucionesEducativas` i ON i.id=ps.institucionId
LEFT JOIN `accionpo_pae`.`PlaneacionSedesEducativas` s ON s.id=g.sedeId
LEFT JOIN `accionpo_pae`.`PlaneacionJornadasAlimentarias` j ON j.id=g.jornadaId
LEFT JOIN `accionpo_pae`.`PlaneacionModalidadesAlimentarias` m ON m.id=g.modalidadId
LEFT JOIN `accionpo_pae`.`PlaneacionGruposBeneficiarios` gb ON gb.id=g.grupoBeneficiarioId
LEFT JOIN `accionpo_pae`.`PlaneacionCoberturas` c ON c.programaSedeJornadaModalidadGrupoId=g.id AND c.estado=0 AND c.vigente IS NULL
WHERE NOT (g.estado=1 AND g.vigente=1)
ORDER BY g.cerradoAt DESC, g.id DESC, c.id;
