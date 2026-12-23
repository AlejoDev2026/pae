-- RM-04.01. Reversión estructural protegida. No ejecutar por defecto.
USE `accionpo_pae`;
SET @rm0401_autorizar_reversion := 0;

SET @rm0401_puede_revertir := @rm0401_autorizar_reversion=1
  AND DATABASE()='accionpo_pae'
  AND (SELECT COUNT(*) FROM PlaneacionProgramaSedeJornadaModalidadGrupos WHERE gradoMinimo IS NOT NULL OR gradoMaximo IS NOT NULL)=0;

SELECT @rm0401_puede_revertir AS reversionAutorizada;
SET @rm0401_sql := IF(@rm0401_puede_revertir,
  'ALTER TABLE `PlaneacionProgramaSedeJornadaModalidadGrupos` DROP CONSTRAINT `chk_PPSJMG_grados_operativos`, DROP COLUMN `gradoMaximo`, DROP COLUMN `gradoMinimo`',
  'SELECT ''RM-04.01: reversión detenida; faltan autorización o campos vacíos.'' AS resultado');
PREPARE rm0401_stmt FROM @rm0401_sql; EXECUTE rm0401_stmt; DEALLOCATE PREPARE rm0401_stmt;
