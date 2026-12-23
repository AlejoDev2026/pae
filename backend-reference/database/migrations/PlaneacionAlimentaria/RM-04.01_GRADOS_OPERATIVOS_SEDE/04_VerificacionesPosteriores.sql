-- RM-04.01. Solo lectura.
USE `accionpo_pae`;

SELECT COLUMN_NAME,COLUMN_TYPE,IS_NULLABLE FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos'
  AND COLUMN_NAME IN ('gradoMinimo','gradoMaximo') ORDER BY ORDINAL_POSITION;
SELECT CONSTRAINT_NAME,CHECK_CLAUSE FROM information_schema.CHECK_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA=DATABASE() AND CONSTRAINT_NAME='chk_PPSJMG_grados_operativos';

SELECT COUNT(*) totalAsociacionesOperativas,
  COALESCE(SUM(og.estado=1 AND og.vigente=1),0) totalAsociacionesActivas,
  COALESCE(SUM(NOT (og.estado=1 AND og.vigente=1)),0) totalAsociacionesHistoricas
FROM PlaneacionProgramaSedeJornadaModalidadGrupos og;
SELECT COUNT(*) totalRegistrosCoberturas FROM PlaneacionCoberturas;
SELECT COALESCE(SUM(gradoMinimo IS NULL AND gradoMaximo IS NULL),0) sinGrados,
  COALESCE(SUM(gradoMinimo IS NOT NULL AND gradoMaximo IS NOT NULL),0) conGrados,
  COALESCE(SUM((gradoMinimo IS NULL)<>(gradoMaximo IS NULL)),0) parciales,
  COALESCE(SUM(gradoMinimo>gradoMaximo),0) inversos
FROM PlaneacionProgramaSedeJornadaModalidadGrupos;
