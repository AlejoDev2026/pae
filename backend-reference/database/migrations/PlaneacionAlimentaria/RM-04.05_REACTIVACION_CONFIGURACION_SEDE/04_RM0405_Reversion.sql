-- RM-04.05. Reversión segura. No elimina trazabilidad utilizada.
USE `accionpo_pae`;
SELECT DATABASE() AS baseActual;

DROP PROCEDURE IF EXISTS rm0405_revertir_estructura;
DELIMITER $$
CREATE PROCEDURE rm0405_revertir_estructura()
revertir: BEGIN
  DECLARE completa INT DEFAULT 0;
  IF DATABASE()<>'accionpo_pae' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05: base no autorizada'; END IF;
  IF @@foreign_key_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05: foreign_key_checks debe permanecer activo'; END IF;
  IF NOT EXISTS(SELECT 1 FROM `information_schema`.COLUMNS WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' AND COLUMN_NAME='grupoOrigenReactivacionId')
     AND NOT EXISTS(SELECT 1 FROM `information_schema`.COLUMNS WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionCoberturas' AND COLUMN_NAME='coberturaOrigenReactivacionId') THEN
    IF EXISTS(SELECT 1 FROM `information_schema`.COLUMNS WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionCoberturasHistorial' AND COLUMN_NAME='origen' AND COLUMN_TYPE LIKE '%REACTIVACION%') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05: estado parcial; origen conserva REACTIVACION'; END IF;
    SELECT 'RM-04.05 ya está revertida; no se realizaron cambios' resultado; LEAVE revertir;
  END IF;
  IF NOT EXISTS(SELECT 1 FROM `information_schema`.COLUMNS WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' AND COLUMN_NAME='grupoOrigenReactivacionId')
     OR NOT EXISTS(SELECT 1 FROM `information_schema`.COLUMNS WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionCoberturas' AND COLUMN_NAME='coberturaOrigenReactivacionId') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05: estructura parcial; reversión bloqueada'; END IF;
  SELECT COUNT(*) INTO completa FROM `information_schema`.REFERENTIAL_CONSTRAINTS WHERE CONSTRAINT_SCHEMA='accionpo_pae' AND ((TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' AND CONSTRAINT_NAME='fk_PPSJMG_origen_reactivacion' AND UPDATE_RULE='RESTRICT' AND DELETE_RULE='RESTRICT') OR (TABLE_NAME='PlaneacionCoberturas' AND CONSTRAINT_NAME='fk_PC_origen_reactivacion' AND UPDATE_RULE='RESTRICT' AND DELETE_RULE='RESTRICT'));
  IF completa<>2 OR NOT EXISTS(SELECT 1 FROM `information_schema`.COLUMNS WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionCoberturasHistorial' AND COLUMN_NAME='origen' AND COLUMN_TYPE="enum('MANUAL','IMPORTACION','REACTIVACION')" AND IS_NULLABLE='NO' AND COLUMN_DEFAULT IS NULL) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05: estructura aplicada incompleta o no aprobada; reversión bloqueada'; END IF;
  IF EXISTS(SELECT 1 FROM `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos` WHERE grupoOrigenReactivacionId IS NOT NULL)
     OR EXISTS(SELECT 1 FROM `accionpo_pae`.`PlaneacionCoberturas` WHERE coberturaOrigenReactivacionId IS NOT NULL)
     OR EXISTS(SELECT 1 FROM `accionpo_pae`.`PlaneacionCoberturasHistorial` WHERE origen='REACTIVACION') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05: existen reactivaciones registradas; reversión bloqueada para preservar trazabilidad'; END IF;
  ALTER TABLE `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos` DROP FOREIGN KEY fk_PPSJMG_origen_reactivacion, DROP INDEX idx_PPSJMG_origen_reactivacion, DROP COLUMN grupoOrigenReactivacionId;
  ALTER TABLE `accionpo_pae`.`PlaneacionCoberturas` DROP FOREIGN KEY fk_PC_origen_reactivacion, DROP INDEX idx_PC_origen_reactivacion, DROP COLUMN coberturaOrigenReactivacionId;
  ALTER TABLE `accionpo_pae`.`PlaneacionCoberturasHistorial` MODIFY COLUMN origen ENUM('MANUAL','IMPORTACION') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '';
END$$
DELIMITER ;
CALL rm0405_revertir_estructura();
DROP PROCEDURE IF EXISTS rm0405_revertir_estructura;

-- Ejecutar sin servicios concurrentes: una reactivación creada entre las validaciones
-- y los ALTER debe impedir la reversión. Ante estructura parcial, restaure respaldo y
-- complete/corrija manualmente la estructura; no elimine referencias de trazabilidad.
