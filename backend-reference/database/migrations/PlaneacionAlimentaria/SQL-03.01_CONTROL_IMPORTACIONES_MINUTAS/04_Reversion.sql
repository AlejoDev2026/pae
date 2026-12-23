USE `accionpo_pae`;
SELECT DATABASE() AS baseActual;
DROP PROCEDURE IF EXISTS `accionpo_pae`.`sql0301_revertir_control_importaciones`;
DELIMITER $$
CREATE PROCEDURE `accionpo_pae`.`sql0301_revertir_control_importaciones`()
BEGIN
 IF DATABASE()<>'accionpo_pae' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='SQL-03.01: base no autorizada'; END IF;
 IF NOT EXISTS(SELECT 1 FROM `information_schema`.TABLES WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaMinutasImportaciones') THEN SELECT 'SQL-03.01 ya esta revertida' resultado;
 ELSEIF EXISTS(SELECT 1 FROM `accionpo_pae`.`PlaneacionProgramaMinutasImportaciones`) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='SQL-03.01: existen importaciones; reversion bloqueada para preservar historial';
 ELSE DROP TABLE `accionpo_pae`.`PlaneacionProgramaMinutasImportaciones;
 END IF;
END$$
DELIMITER ;
CALL `accionpo_pae`.`sql0301_revertir_control_importaciones`();
DROP PROCEDURE IF EXISTS `accionpo_pae`.`sql0301_revertir_control_importaciones`;
