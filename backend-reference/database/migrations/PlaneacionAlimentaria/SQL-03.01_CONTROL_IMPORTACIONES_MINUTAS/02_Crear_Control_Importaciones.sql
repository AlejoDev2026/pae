USE `accionpo_pae`;
SELECT DATABASE() AS baseActual;
DROP PROCEDURE IF EXISTS `accionpo_pae`.`sql0301_crear_control_importaciones`;
DELIMITER $$
CREATE PROCEDURE `accionpo_pae`.`sql0301_crear_control_importaciones`()
BEGIN
 IF DATABASE()<>'accionpo_pae' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='SQL-03.01: base no autorizada'; END IF;
 IF @@foreign_key_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='SQL-03.01: foreign_key_checks debe estar activo'; END IF;
 IF EXISTS(SELECT 1 FROM `information_schema`.TABLES WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaMinutasImportaciones') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='SQL-03.01: tabla existente; verifique estructura'; END IF;
 IF (SELECT COUNT(*) FROM `information_schema`.TABLES WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN ('PlaneacionProgramas','PlaneacionProgramaModalidades','usuarios') AND ENGINE='InnoDB')<>3 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='SQL-03.01: dependencias InnoDB no disponibles'; END IF;
 CREATE TABLE `accionpo_pae`.`PlaneacionProgramaMinutasImportaciones` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,`programaId` INT UNSIGNED NOT NULL,`programaModalidadId` INT UNSIGNED NOT NULL,`modalidadId` INT UNSIGNED NOT NULL,
  `claveIdempotencia` VARCHAR(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,`huellaArchivo` CHAR(64) CHARACTER SET ascii NOT NULL,`huellaComparacion` CHAR(64) CHARACTER SET ascii NOT NULL,
  `estado` ENUM('EN_PROCESO','COMPLETADA','FALLIDA') NOT NULL,`resultado` LONGTEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,`createdBy` INT NOT NULL,`createdAt` DATETIME NOT NULL,`finalizadaAt` DATETIME NULL,
  PRIMARY KEY (`id`),UNIQUE KEY `uq_PPMI_idempotencia` (`claveIdempotencia`),KEY `idx_PPMI_contexto_estado` (`programaModalidadId`,`estado`),KEY `idx_PPMI_programa_fecha` (`programaId`,`createdAt`),KEY `idx_PPMI_usuario_fecha` (`createdBy`,`createdAt`),
  CONSTRAINT `fk_PPMI_programa` FOREIGN KEY (`programaId`) REFERENCES `accionpo_pae`.`PlaneacionProgramas` (`id`) ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT `fk_PPMI_contexto` FOREIGN KEY (`programaModalidadId`,`programaId`,`modalidadId`) REFERENCES `accionpo_pae`.`PlaneacionProgramaModalidades` (`id`,`programaId`,`modalidadId`) ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT `fk_PPMI_usuario` FOREIGN KEY (`createdBy`) REFERENCES `accionpo_pae`.`usuarios` (`id`) ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT `chk_PPMI_huellas` CHECK (`huellaArchivo` REGEXP '^[a-f0-9]{64}$' AND `huellaComparacion` REGEXP '^[a-f0-9]{64}$')
 ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
END$$
DELIMITER ;
CALL `accionpo_pae`.`sql0301_crear_control_importaciones`();
DROP PROCEDURE IF EXISTS `accionpo_pae`.`sql0301_crear_control_importaciones`;
