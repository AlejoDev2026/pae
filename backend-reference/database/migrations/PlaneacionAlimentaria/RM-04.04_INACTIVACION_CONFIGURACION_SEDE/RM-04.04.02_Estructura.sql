-- RM-04.04. Estructura para inactivación histórica.
-- Ejecutar solo después de 01, con respaldo validado y sin inconsistencias.
USE `accionpo_pae`;

DROP PROCEDURE IF EXISTS rm0404_aplicar_estructura;
DELIMITER $$
CREATE PROCEDURE rm0404_aplicar_estructura()
BEGIN
  DECLARE versionMotor VARCHAR(255);
  DECLARE versionMayor INT;
  DECLARE versionMenor INT;
  DECLARE versionParche INT;
  SET versionMotor = VERSION();
  SET versionMayor = CAST(SUBSTRING_INDEX(versionMotor, '.', 1) AS UNSIGNED);
  SET versionMenor = CAST(SUBSTRING_INDEX(SUBSTRING_INDEX(versionMotor, '.', 2), '.', -1) AS UNSIGNED);
  SET versionParche = CAST(SUBSTRING_INDEX(SUBSTRING_INDEX(versionMotor, '.', 3), '.', -1) AS UNSIGNED);

  IF DATABASE() <> 'accionpo_pae' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RM-04.04: base de datos no autorizada';
  END IF;
  IF @@foreign_key_checks <> 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RM-04.04: foreign_key_checks debe permanecer activo';
  END IF;
  -- MariaDB 10.2.1+ y MySQL 8.0.16+ aplican CHECK. No se usa @@check_constraint_checks.
  IF NOT (
    versionMotor LIKE '%MariaDB%'
    OR versionMayor > 8
    OR (versionMayor = 8 AND versionMenor > 0)
    OR (versionMayor = 8 AND versionMenor = 0 AND versionParche >= 16)
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RM-04.04: motor sin CHECK exigible; requiere MariaDB 10.2.1+ o MySQL 8.0.16+';
  END IF;
  IF (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='PlaneacionCoberturas' AND ENGINE='InnoDB') <> 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RM-04.04: PlaneacionCoberturas debe existir en InnoDB';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='PlaneacionCoberturas'
      AND INDEX_NAME='uq_PlaneacionCoberturas_contexto_sede_jornada_grupo' AND NON_UNIQUE=0
    GROUP BY TABLE_SCHEMA, TABLE_NAME, INDEX_NAME
    HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='programaId,sedeId,jornadaId,modalidadId,grupoBeneficiarioId'
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RM-04.04: llave única actual de coberturas no coincide';
  END IF;
  IF EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='PlaneacionCoberturas'
      AND COLUMN_NAME IN ('estado','vigente','cerradoAt','cerradoBy','motivoCierre')
  ) OR EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos'
      AND COLUMN_NAME='motivoCierre'
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RM-04.04: estructura de inactivación ya existe o está incompleta';
  END IF;
  IF (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='PlaneacionCoberturas' AND COLUMN_NAME IN ('createdBy','updatedBy') AND DATA_TYPE='int') <> 2 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RM-04.04: tipos de auditoría de cobertura no compatibles';
  END IF;
  IF (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' AND COLUMN_NAME='updatedBy' AND DATA_TYPE='int') <> 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RM-04.04: tipo de auditoría de grupo no compatible';
  END IF;
  IF EXISTS (
    SELECT 1 FROM PlaneacionCoberturas pc
    LEFT JOIN PlaneacionProgramaSedeJornadaModalidadGrupos og ON og.id=pc.programaSedeJornadaModalidadGrupoId
    LEFT JOIN PlaneacionProgramaSedesJornadasModalidades jm ON jm.id=pc.programaSedeJornadaModalidadId
    WHERE og.id IS NULL OR jm.id IS NULL
       OR NOT (og.estado=1 AND og.vigente IS NOT NULL AND og.vigente=1)
       OR NOT (jm.estado=1 AND jm.vigente IS NOT NULL AND jm.vigente=1)
       OR pc.programaId<>og.programaId OR pc.sedeId<>og.sedeId
       OR pc.jornadaId<>og.jornadaId OR pc.modalidadId<>og.modalidadId
       OR pc.grupoBeneficiarioId<>og.grupoBeneficiarioId
       OR pc.programaSedeJornadaModalidadId<>og.programaSedeJornadaModalidadId
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RM-04.04: existen coberturas inconsistentes o asociadas a contextos inactivos; revisar 01';
  END IF;
  IF EXISTS (
    SELECT 1 FROM information_schema.KEY_COLUMN_USAGE
    WHERE REFERENCED_TABLE_SCHEMA=DATABASE() AND REFERENCED_TABLE_NAME='PlaneacionCoberturas'
      AND REFERENCED_COLUMN_NAME IN ('programaId','sedeId','jornadaId','modalidadId','grupoBeneficiarioId')
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RM-04.04: existe una FK dependiente de la llave operativa de coberturas; revisar 01';
  END IF;

  ALTER TABLE PlaneacionCoberturas
    DROP INDEX uq_PlaneacionCoberturas_contexto_sede_jornada_grupo,
    ADD COLUMN estado TINYINT(1) NOT NULL DEFAULT 1 AFTER version,
    ADD COLUMN vigente TINYINT(1) NULL DEFAULT 1 AFTER estado,
    ADD COLUMN cerradoAt DATETIME NULL AFTER vigente,
    ADD COLUMN cerradoBy INT NULL AFTER cerradoAt,
    ADD COLUMN motivoCierre VARCHAR(500) NULL AFTER cerradoBy,
    ADD UNIQUE KEY uq_PlaneacionCoberturas_contexto_vigente (programaId,sedeId,jornadaId,modalidadId,grupoBeneficiarioId,vigente),
    ADD KEY idx_PlaneacionCoberturas_operativa (programaId,sedeId,estado,vigente),
    ADD CONSTRAINT chk_PlaneacionCoberturas_vigencia CHECK (
      (estado=1 AND vigente IS NOT NULL AND vigente=1 AND cerradoAt IS NULL AND cerradoBy IS NULL AND motivoCierre IS NULL)
      OR
      (estado=0 AND vigente IS NULL AND cerradoAt IS NOT NULL AND cerradoBy IS NOT NULL AND motivoCierre IS NOT NULL AND CHAR_LENGTH(TRIM(motivoCierre))>0)
    );

  -- El grupo ya cuenta con estado, vigente, cerradoAt y updatedBy; se añade únicamente el motivo.
  ALTER TABLE PlaneacionProgramaSedeJornadaModalidadGrupos
    ADD COLUMN motivoCierre VARCHAR(500) NULL AFTER cerradoAt;
END$$
DELIMITER ;
CALL rm0404_aplicar_estructura();
DROP PROCEDURE IF EXISTS rm0404_aplicar_estructura;
