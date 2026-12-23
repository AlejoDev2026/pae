-- RM-04.01. DDL aditivo; no ejecutar sin respaldo y resultado aprobado de 01.
USE `accionpo_pae`;

-- Si una ejecución anterior falló, se elimina el procedimiento temporal antes
-- de recrearlo. El ALTER está dentro del procedimiento y no se alcanza sin
-- superar todas las validaciones.
DROP PROCEDURE IF EXISTS rm0401_aplicar_estructura;
DELIMITER $$
CREATE PROCEDURE rm0401_aplicar_estructura()
BEGIN
  IF DATABASE()<>'accionpo_pae' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.01: base no autorizada'; END IF;
  IF @@check_constraint_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.01: CHECK deshabilitado'; END IF;
  IF (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' AND ENGINE='InnoDB')<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.01: falta tabla operativa InnoDB'; END IF;
  IF EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' AND COLUMN_NAME IN ('gradoMinimo','gradoMaximo')) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.01: columnas ya existentes'; END IF;
  IF EXISTS(SELECT 1 FROM information_schema.CHECK_CONSTRAINTS WHERE CONSTRAINT_SCHEMA=DATABASE() AND CONSTRAINT_NAME='chk_PPSJMG_grados_operativos') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.01: restriccion ya existente'; END IF;
  ALTER TABLE `PlaneacionProgramaSedeJornadaModalidadGrupos`
    ADD COLUMN `gradoMinimo` SMALLINT UNSIGNED NULL AFTER `grupoBeneficiarioId`,
    ADD COLUMN `gradoMaximo` SMALLINT UNSIGNED NULL AFTER `gradoMinimo`,
    ADD CONSTRAINT `chk_PPSJMG_grados_operativos`
      CHECK ((`gradoMinimo` IS NULL AND `gradoMaximo` IS NULL) OR (`gradoMinimo` IS NOT NULL AND `gradoMaximo` IS NOT NULL AND `gradoMinimo`<=`gradoMaximo`));
END$$
DELIMITER ;
CALL rm0401_aplicar_estructura();
DROP PROCEDURE IF EXISTS rm0401_aplicar_estructura;
