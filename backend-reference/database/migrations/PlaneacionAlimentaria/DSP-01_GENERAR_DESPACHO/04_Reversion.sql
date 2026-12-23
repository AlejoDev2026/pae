-- DSP-01 | Generacion de despachos de Planeacion Alimentaria.
-- Base autorizada: accionpo_pae. Identificadores de tabla totalmente calificados.
-- No ejecutar en produccion sin respaldo y autorizacion.
USE `accionpo_pae`;

-- Solo para instalaciones vacias. Respaldo previo; nunca borrar despachos.
-- Si hay tablas parcialmente creadas, esta reversion tambien las admite si son reconocidas.
DELIMITER $$
CREATE PROCEDURE `accionpo_pae`.`dsp01_revertir_v1`()
BEGIN
 DECLARE n BIGINT UNSIGNED DEFAULT 0;
 IF @@foreign_key_checks <> 1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='DSP-01: activar foreign_key_checks'; END IF;
 IF EXISTS (SELECT 1 FROM `information_schema`.`TABLES` WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN ('PlaneacionDespachosGenerados', 'PlaneacionDespachosGeneradosRutas', 'PlaneacionDespachosGeneradosSedes', 'PlaneacionDespachosGeneradosConsumos', 'PlaneacionDespachosGeneradosConsumoPreparaciones', 'PlaneacionDespachosGeneradosDetallesNutricionales', 'PlaneacionDespachosGeneradosSedeProductosComerciales', 'PlaneacionDespachosGeneradosSedeProductos', 'PlaneacionDespachosGeneradosHistorial') AND (TABLE_TYPE<>'BASE TABLE' OR ENGINE<>'InnoDB' OR TABLE_COMMENT<>'PAE DSP-01 v1')) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='DSP-01: objetos no reconocidos; detener reversion'; END IF;
 IF EXISTS (SELECT 1 FROM `information_schema`.`KEY_COLUMN_USAGE` WHERE REFERENCED_TABLE_SCHEMA='accionpo_pae' AND REFERENCED_TABLE_NAME IN ('PlaneacionDespachosGenerados', 'PlaneacionDespachosGeneradosRutas', 'PlaneacionDespachosGeneradosSedes', 'PlaneacionDespachosGeneradosConsumos', 'PlaneacionDespachosGeneradosConsumoPreparaciones', 'PlaneacionDespachosGeneradosDetallesNutricionales', 'PlaneacionDespachosGeneradosSedeProductosComerciales', 'PlaneacionDespachosGeneradosSedeProductos', 'PlaneacionDespachosGeneradosHistorial') AND (TABLE_SCHEMA<>'accionpo_pae' OR TABLE_NAME NOT IN ('PlaneacionDespachosGenerados', 'PlaneacionDespachosGeneradosRutas', 'PlaneacionDespachosGeneradosSedes', 'PlaneacionDespachosGeneradosConsumos', 'PlaneacionDespachosGeneradosConsumoPreparaciones', 'PlaneacionDespachosGeneradosDetallesNutricionales', 'PlaneacionDespachosGeneradosSedeProductosComerciales', 'PlaneacionDespachosGeneradosSedeProductos', 'PlaneacionDespachosGeneradosHistorial'))) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='DSP-01: dependencias externas; detener reversion'; END IF;
 IF EXISTS (SELECT 1 FROM `information_schema`.`TABLES` WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionDespachosGenerados') THEN
   SELECT COUNT(*) INTO n FROM `accionpo_pae`.`PlaneacionDespachosGenerados`;
   IF n<>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='DSP-01: existen registros; reversion bloqueada'; END IF;
 END IF;
 IF EXISTS (SELECT 1 FROM `information_schema`.`TABLES` WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionDespachosGeneradosRutas') THEN
   SELECT COUNT(*) INTO n FROM `accionpo_pae`.`PlaneacionDespachosGeneradosRutas`;
   IF n<>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='DSP-01: existen registros; reversion bloqueada'; END IF;
 END IF;
 IF EXISTS (SELECT 1 FROM `information_schema`.`TABLES` WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionDespachosGeneradosSedes') THEN
   SELECT COUNT(*) INTO n FROM `accionpo_pae`.`PlaneacionDespachosGeneradosSedes`;
   IF n<>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='DSP-01: existen registros; reversion bloqueada'; END IF;
 END IF;
 IF EXISTS (SELECT 1 FROM `information_schema`.`TABLES` WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionDespachosGeneradosConsumos') THEN
   SELECT COUNT(*) INTO n FROM `accionpo_pae`.`PlaneacionDespachosGeneradosConsumos`;
   IF n<>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='DSP-01: existen registros; reversion bloqueada'; END IF;
 END IF;
 IF EXISTS (SELECT 1 FROM `information_schema`.`TABLES` WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionDespachosGeneradosConsumoPreparaciones') THEN
   SELECT COUNT(*) INTO n FROM `accionpo_pae`.`PlaneacionDespachosGeneradosConsumoPreparaciones`;
   IF n<>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='DSP-01: existen registros; reversion bloqueada'; END IF;
 END IF;
 IF EXISTS (SELECT 1 FROM `information_schema`.`TABLES` WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionDespachosGeneradosDetallesNutricionales') THEN
   SELECT COUNT(*) INTO n FROM `accionpo_pae`.`PlaneacionDespachosGeneradosDetallesNutricionales`;
   IF n<>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='DSP-01: existen registros; reversion bloqueada'; END IF;
 END IF;
 IF EXISTS (SELECT 1 FROM `information_schema`.`TABLES` WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionDespachosGeneradosSedeProductosComerciales') THEN
   SELECT COUNT(*) INTO n FROM `accionpo_pae`.`PlaneacionDespachosGeneradosSedeProductosComerciales`;
   IF n<>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='DSP-01: existen registros; reversion bloqueada'; END IF;
 END IF;
 IF EXISTS (SELECT 1 FROM `information_schema`.`TABLES` WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionDespachosGeneradosSedeProductos') THEN
   SELECT COUNT(*) INTO n FROM `accionpo_pae`.`PlaneacionDespachosGeneradosSedeProductos`;
   IF n<>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='DSP-01: existen registros; reversion bloqueada'; END IF;
 END IF;
 IF EXISTS (SELECT 1 FROM `information_schema`.`TABLES` WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionDespachosGeneradosHistorial') THEN
   SELECT COUNT(*) INTO n FROM `accionpo_pae`.`PlaneacionDespachosGeneradosHistorial`;
   IF n<>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='DSP-01: existen registros; reversion bloqueada'; END IF;
 END IF;
 DROP TABLE IF EXISTS `accionpo_pae`.`PlaneacionDespachosGeneradosHistorial`;
 DROP TABLE IF EXISTS `accionpo_pae`.`PlaneacionDespachosGeneradosSedeProductos`;
 DROP TABLE IF EXISTS `accionpo_pae`.`PlaneacionDespachosGeneradosSedeProductosComerciales`;
 DROP TABLE IF EXISTS `accionpo_pae`.`PlaneacionDespachosGeneradosDetallesNutricionales`;
 DROP TABLE IF EXISTS `accionpo_pae`.`PlaneacionDespachosGeneradosConsumoPreparaciones`;
 DROP TABLE IF EXISTS `accionpo_pae`.`PlaneacionDespachosGeneradosConsumos`;
 DROP TABLE IF EXISTS `accionpo_pae`.`PlaneacionDespachosGeneradosSedes`;
 DROP TABLE IF EXISTS `accionpo_pae`.`PlaneacionDespachosGeneradosRutas`;
 DROP TABLE IF EXISTS `accionpo_pae`.`PlaneacionDespachosGenerados`;
 SELECT 'DSP-01: reversion de estructuras vacias finalizada' AS resultado;
END$$
DELIMITER ;
CALL `accionpo_pae`.`dsp01_revertir_v1`();
DROP PROCEDURE `accionpo_pae`.`dsp01_revertir_v1`;
