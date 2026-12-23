-- RM-04.05.01. Verificacion posterior; solo lectura.
USE `accionpo_pae`;
SELECT DATABASE() AS baseActual;

SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_DEFAULT, CHARACTER_SET_NAME, COLLATION_NAME
FROM `information_schema`.COLUMNS
WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos'
  AND COLUMN_NAME IN ('motivoCierre','tipoCierre','motivoReactivacion','grupoOrigenReactivacionId','createdBy','createdAt','updatedBy','updatedAt')
ORDER BY ORDINAL_POSITION;

-- Activas sin causa de cierre; los historicos existentes siguen sin clasificacion automatica.
SELECT COUNT(*) AS totalGrupos,
       SUM(estado=1 AND vigente=1 AND tipoCierre IS NOT NULL) AS activasConTipoCierre,
       SUM(NOT (estado=1 AND vigente=1) AND tipoCierre IS NULL) AS historicosSinClasificacion,
       SUM(NOT (estado=1 AND vigente=1) AND tipoCierre='INACTIVACION') AS historicosInactivacion,
       SUM(motivoReactivacion IS NOT NULL) AS conMotivoReactivacion
FROM `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos`;

-- Debe devolver cero: una asociacion activa no puede conservar una causa de cierre.
SELECT id, estado, vigente, tipoCierre, motivoReactivacion
FROM `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos`
WHERE estado=1 AND vigente=1 AND tipoCierre IS NOT NULL;

-- No existe reactivadoBy: createdBy/createdAt identifican la creacion inmutable de la nueva asociacion;
-- updatedBy/updatedAt quedan para cambios posteriores.
SELECT COUNT(*) AS asociacionesConOrigenReactivacion,
       SUM(createdBy IS NULL) AS sinUsuarioCreacion,
       SUM(createdAt IS NULL) AS sinFechaCreacion
FROM `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos`
WHERE grupoOrigenReactivacionId IS NOT NULL;

SELECT INDEX_NAME, NON_UNIQUE, GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX) AS columnas
FROM `information_schema`.STATISTICS
WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos'
GROUP BY INDEX_NAME, NON_UNIQUE ORDER BY INDEX_NAME;

SELECT g.id, g.tipoCierre, g.motivoCierre, g.motivoReactivacion, g.grupoOrigenReactivacionId,
       g.createdBy, g.createdAt, g.updatedBy, g.updatedAt
FROM `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos` g
WHERE g.tipoCierre IS NOT NULL OR g.motivoReactivacion IS NOT NULL OR g.grupoOrigenReactivacionId IS NOT NULL
ORDER BY g.id;
