-- RM-04.01. Solo lectura.
USE `accionpo_pae`;

SELECT DATABASE() baseActual,VERSION() versionMotor,@@version_comment comentarioMotor,@@check_constraint_checks validacionCheckActiva;
SELECT TABLE_NAME,ENGINE FROM information_schema.TABLES
WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME IN ('PlaneacionProgramaSedes','PlaneacionProgramaSedesJornadasModalidades','PlaneacionProgramaSedeJornadaModalidadGrupos','PlaneacionProgramaModalidades','PlaneacionProgramaModalidadGruposBeneficiarios','PlaneacionProgramaModalidadGrupoRangosEdad','PlaneacionCoberturas') ORDER BY TABLE_NAME;
SELECT TABLE_NAME,COLUMN_NAME,COLUMN_TYPE,IS_NULLABLE,COLUMN_DEFAULT FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' ORDER BY ORDINAL_POSITION;
SELECT CONSTRAINT_NAME,CHECK_CLAUSE FROM information_schema.CHECK_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA=DATABASE() AND CONSTRAINT_NAME='chk_PPSJMG_grados_operativos';

SELECT COUNT(*) totalAsociacionesOperativas,
  COALESCE(SUM(og.estado=1 AND og.vigente=1),0) totalAsociacionesActivas,
  COALESCE(SUM(NOT (og.estado=1 AND og.vigente=1)),0) totalAsociacionesHistoricas
FROM PlaneacionProgramaSedeJornadaModalidadGrupos og;
SELECT COUNT(*) totalRegistrosCoberturas FROM PlaneacionCoberturas;

-- Se cuenta cada asociación en la subconsulta antes de clasificarla.
SELECT clasificacion,COUNT(*) asociaciones
FROM (
  SELECT CASE WHEN totalRangos=0 THEN 'SIN_RANGO'
              WHEN totalRangos=1 THEN 'UN_RANGO_DE_EDAD_REQUIERE_VALIDACION_FUNCIONAL'
              ELSE 'RANGOS_MULTIPLES_NO_MIGRABLES' END clasificacion
  FROM (
    SELECT og.id,COUNT(r.id) totalRangos
    FROM PlaneacionProgramaSedeJornadaModalidadGrupos og
    LEFT JOIN PlaneacionProgramaModalidadGrupoRangosEdad r ON r.programaModalidadGrupoId=og.programaModalidadGrupoId
    GROUP BY og.id
  ) rangosPorAsociacion
) clasificacionPorAsociacion
GROUP BY clasificacion ORDER BY clasificacion;

SELECT og.id,og.programaId,og.sedeId,og.jornadaId,og.modalidadId,og.grupoBeneficiarioId,og.programaModalidadGrupoId,
  COUNT(r.id) totalRangos,MIN(r.edadMinima) edadMinima,MAX(r.edadMaxima) edadMaxima
FROM PlaneacionProgramaSedeJornadaModalidadGrupos og
LEFT JOIN PlaneacionProgramaModalidadGrupoRangosEdad r ON r.programaModalidadGrupoId=og.programaModalidadGrupoId
GROUP BY og.id,og.programaId,og.sedeId,og.jornadaId,og.modalidadId,og.grupoBeneficiarioId,og.programaModalidadGrupoId
HAVING COUNT(r.id)<>1 ORDER BY og.programaId,og.sedeId,og.jornadaId,og.id;
