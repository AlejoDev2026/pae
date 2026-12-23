-- RM-04.05.01. Reversion segura; no toca la estructura ni los datos de RM-04.05.
USE `accionpo_pae`;
SELECT DATABASE() AS baseActual;

DROP PROCEDURE IF EXISTS rm040501_revertir_estructura;
DELIMITER $$
CREATE PROCEDURE rm040501_revertir_estructura()
revertir: BEGIN
  DECLARE columnasNuevas INT DEFAULT 0;
  DECLARE estructuraCompleta INT DEFAULT 0;
  IF DATABASE()<>'accionpo_pae' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05.01: base de datos no autorizada'; END IF;
  IF @@foreign_key_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05.01: foreign_key_checks debe permanecer activo'; END IF;
  SELECT COUNT(*) INTO columnasNuevas FROM `information_schema`.COLUMNS WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' AND COLUMN_NAME IN ('tipoCierre','motivoReactivacion');
  IF columnasNuevas=0 THEN SELECT 'RM-04.05.01 ya esta revertida; no se realizaron cambios' AS resultado; LEAVE revertir; END IF;
  IF columnasNuevas<>2 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05.01: estructura parcial; reversion bloqueada'; END IF;
  SELECT COUNT(*) INTO estructuraCompleta FROM `information_schema`.COLUMNS WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' AND ((COLUMN_NAME='tipoCierre' AND LOWER(COLUMN_TYPE)="enum('inactivacion','versionamiento','cambio_configuracion','otro')" AND IS_NULLABLE='YES' AND COALESCE(COLUMN_DEFAULT,'NULL')='NULL') OR (COLUMN_NAME='motivoReactivacion' AND LOWER(COLUMN_TYPE)='varchar(500)' AND IS_NULLABLE='YES' AND COALESCE(COLUMN_DEFAULT,'NULL')='NULL' AND CHARACTER_SET_NAME='utf8mb4' AND COLLATION_NAME='utf8mb4_unicode_ci'));
  IF estructuraCompleta<>2 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05.01: estructura no aprobada; reversion bloqueada'; END IF;
  IF EXISTS(SELECT 1 FROM `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos` WHERE tipoCierre IS NOT NULL OR motivoReactivacion IS NOT NULL) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05.01: existen clasificaciones o motivos de reactivacion; reversion bloqueada para preservar auditoria'; END IF;
  ALTER TABLE `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos` DROP COLUMN motivoReactivacion, DROP COLUMN tipoCierre;
END$$
DELIMITER ;
CALL rm040501_revertir_estructura();
DROP PROCEDURE IF EXISTS rm040501_revertir_estructura;
