-- RM-04.04. Reversión estructural segura.
-- Solo puede ejecutarse si nunca se ha inactivado una cobertura ni se han creado combinaciones históricas repetidas.
USE `accionpo_pae`;

DROP PROCEDURE IF EXISTS rm0404_revertir_estructura;
DELIMITER $$
CREATE PROCEDURE rm0404_revertir_estructura()
BEGIN
  DECLARE versionMotor VARCHAR(255);
  SET versionMotor = VERSION();
  IF DATABASE() <> 'accionpo_pae' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.04 reversión: base de datos no autorizada';
  END IF;
  IF @@foreign_key_checks <> 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.04 reversión: foreign_key_checks debe permanecer activo';
  END IF;
  IF EXISTS (SELECT 1 FROM PlaneacionCoberturas WHERE estado<>1 OR vigente IS NULL OR cerradoAt IS NOT NULL OR cerradoBy IS NOT NULL OR motivoCierre IS NOT NULL) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.04 reversión detenida: existen coberturas históricas. Recupere desde respaldo o conserve la estructura RM-04.04.';
  END IF;
  IF EXISTS (
    SELECT 1 FROM (
      SELECT programaId,sedeId,jornadaId,modalidadId,grupoBeneficiarioId,COUNT(*) total
      FROM PlaneacionCoberturas
      GROUP BY programaId,sedeId,jornadaId,modalidadId,grupoBeneficiarioId
      HAVING COUNT(*)>1
    ) duplicadas
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.04 reversión detenida: hay combinaciones repetidas; no se puede restaurar la llave anterior sin pérdida.';
  END IF;
  IF EXISTS (SELECT 1 FROM PlaneacionProgramaSedeJornadaModalidadGrupos WHERE motivoCierre IS NOT NULL) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.04 reversión detenida: existen motivos de cierre de grupo; exporte o respalde esta auditoría antes de revertir.';
  END IF;

  -- MariaDB usa DROP CONSTRAINT para CHECK; MySQL 8 usa DROP CHECK.
  SET @rm0404_sql_drop_check = IF(
    versionMotor LIKE '%MariaDB%',
    'ALTER TABLE PlaneacionCoberturas DROP CONSTRAINT chk_PlaneacionCoberturas_vigencia',
    'ALTER TABLE PlaneacionCoberturas DROP CHECK chk_PlaneacionCoberturas_vigencia'
  );
  PREPARE rm0404_stmt_drop_check FROM @rm0404_sql_drop_check;
  EXECUTE rm0404_stmt_drop_check;
  DEALLOCATE PREPARE rm0404_stmt_drop_check;

  ALTER TABLE PlaneacionCoberturas
    DROP INDEX uq_PlaneacionCoberturas_contexto_vigente,
    DROP INDEX idx_PlaneacionCoberturas_operativa,
    DROP COLUMN motivoCierre,
    DROP COLUMN cerradoBy,
    DROP COLUMN cerradoAt,
    DROP COLUMN vigente,
    DROP COLUMN estado,
    ADD UNIQUE KEY uq_PlaneacionCoberturas_contexto_sede_jornada_grupo (programaId,sedeId,jornadaId,modalidadId,grupoBeneficiarioId);

  ALTER TABLE PlaneacionProgramaSedeJornadaModalidadGrupos
    DROP COLUMN motivoCierre;
END$$
DELIMITER ;
CALL rm0404_revertir_estructura();
DROP PROCEDURE IF EXISTS rm0404_revertir_estructura;
