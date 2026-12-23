-- RM-04.05. DDL para trazabilidad de reactivaciones. Realizar respaldo antes de ejecutar.
-- DDL produce commits implícitos; ejecutar 01 previamente y revisar que no tenga inconsistencias.
USE `accionpo_pae`;
SELECT DATABASE() AS baseActual;

DROP PROCEDURE IF EXISTS rm0405_aplicar_estructura;
DELIMITER $$
CREATE PROCEDURE rm0405_aplicar_estructura()
aplicar: BEGIN
  DECLARE totalTablas INT DEFAULT 0;
  DECLARE totalColumnas INT DEFAULT 0;
  DECLARE origenOriginal INT DEFAULT 0;
  DECLARE estructuraCompleta INT DEFAULT 0;
  SELECT COUNT(*) INTO totalTablas FROM `information_schema`.TABLES
  WHERE TABLE_SCHEMA='accionpo_pae' AND ENGINE='InnoDB'
    AND TABLE_NAME IN ('PlaneacionProgramaSedeJornadaModalidadGrupos','PlaneacionCoberturas','PlaneacionCoberturasHistorial');
  IF DATABASE()<>'accionpo_pae' OR totalTablas<>3 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05: base o tablas InnoDB requeridas no disponibles'; END IF;
  IF @@foreign_key_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05: foreign_key_checks debe permanecer activo'; END IF;
  -- Definición original aprobada; no se altera si no coincide exactamente.
  SELECT COUNT(*) INTO origenOriginal FROM `information_schema`.COLUMNS
  WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionCoberturasHistorial' AND COLUMN_NAME='origen'
    AND LOWER(COLUMN_TYPE)='enum(\'manual\',\'importacion\')' AND IS_NULLABLE='NO' AND COLUMN_DEFAULT IS NULL AND COLUMN_COMMENT='' AND CHARACTER_SET_NAME='utf8mb4' AND COLLATION_NAME='utf8mb4_unicode_ci';
  SELECT COUNT(*) INTO totalColumnas FROM `information_schema`.COLUMNS
  WHERE TABLE_SCHEMA='accionpo_pae' AND ((TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' AND COLUMN_NAME='grupoOrigenReactivacionId') OR (TABLE_NAME='PlaneacionCoberturas' AND COLUMN_NAME='coberturaOrigenReactivacionId'));
  IF totalColumnas=2 THEN
    SELECT COUNT(*) INTO estructuraCompleta FROM `information_schema`.COLUMNS c
    WHERE c.TABLE_SCHEMA='accionpo_pae' AND ((c.TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' AND c.COLUMN_NAME='grupoOrigenReactivacionId' AND LOWER(c.COLUMN_TYPE) RLIKE '^int(\\([0-9]+\\))? unsigned$' AND c.IS_NULLABLE='YES') OR (c.TABLE_NAME='PlaneacionCoberturas' AND c.COLUMN_NAME='coberturaOrigenReactivacionId' AND LOWER(c.COLUMN_TYPE) RLIKE '^int(\\([0-9]+\\))? unsigned$' AND c.IS_NULLABLE='YES'));
    IF estructuraCompleta=2 AND EXISTS(SELECT 1 FROM `information_schema`.COLUMNS WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionCoberturasHistorial' AND COLUMN_NAME='origen' AND LOWER(COLUMN_TYPE)='enum(\'manual\',\'importacion\',\'reactivacion\')' AND IS_NULLABLE='NO' AND COLUMN_DEFAULT IS NULL AND COLUMN_COMMENT='' AND CHARACTER_SET_NAME='utf8mb4' AND COLLATION_NAME='utf8mb4_unicode_ci')
      AND (SELECT COUNT(*) FROM `information_schema`.STATISTICS WHERE TABLE_SCHEMA='accionpo_pae' AND ((TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' AND INDEX_NAME='idx_PPSJMG_origen_reactivacion' AND COLUMN_NAME='grupoOrigenReactivacionId' AND SEQ_IN_INDEX=1) OR (TABLE_NAME='PlaneacionCoberturas' AND INDEX_NAME='idx_PC_origen_reactivacion' AND COLUMN_NAME='coberturaOrigenReactivacionId' AND SEQ_IN_INDEX=1)))=2
      AND (SELECT COUNT(*) FROM `information_schema`.REFERENTIAL_CONSTRAINTS WHERE CONSTRAINT_SCHEMA='accionpo_pae' AND ((TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' AND CONSTRAINT_NAME='fk_PPSJMG_origen_reactivacion' AND UPDATE_RULE='RESTRICT' AND DELETE_RULE='RESTRICT') OR (TABLE_NAME='PlaneacionCoberturas' AND CONSTRAINT_NAME='fk_PC_origen_reactivacion' AND UPDATE_RULE='RESTRICT' AND DELETE_RULE='RESTRICT')))=2 THEN
      SELECT 'RM-04.05 ya fue aplicada; no se realizaron cambios' AS resultado;
      LEAVE aplicar;
    END IF;
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05: migracion parcial detectada; no se aplicaron cambios';
  END IF;
  IF totalColumnas<>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05: migracion parcial detectada; no se aplicaron cambios'; END IF;
  IF origenOriginal<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05: origen no coincide con la estructura original aprobada'; END IF;
  IF (SELECT COUNT(*) FROM `information_schema`.COLUMNS WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN ('PlaneacionProgramaSedeJornadaModalidadGrupos','PlaneacionCoberturas') AND COLUMN_NAME='id' AND LOWER(COLUMN_TYPE) RLIKE '^int(\\([0-9]+\\))? unsigned$' AND IS_NULLABLE='NO' AND EXTRA LIKE '%auto_increment%')<>2 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05: PK no compatible con INT UNSIGNED AUTO_INCREMENT'; END IF;

  ALTER TABLE `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos`
    ADD COLUMN grupoOrigenReactivacionId INT(10) UNSIGNED NULL AFTER motivoCierre,
    ADD KEY idx_PPSJMG_origen_reactivacion (grupoOrigenReactivacionId),
    ADD CONSTRAINT fk_PPSJMG_origen_reactivacion FOREIGN KEY (grupoOrigenReactivacionId) REFERENCES `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos`(id) ON DELETE RESTRICT ON UPDATE RESTRICT;
  ALTER TABLE `accionpo_pae`.`PlaneacionCoberturas`
    ADD COLUMN coberturaOrigenReactivacionId INT(10) UNSIGNED NULL AFTER motivoCierre,
    ADD KEY idx_PC_origen_reactivacion (coberturaOrigenReactivacionId),
    ADD CONSTRAINT fk_PC_origen_reactivacion FOREIGN KEY (coberturaOrigenReactivacionId) REFERENCES `accionpo_pae`.`PlaneacionCoberturas`(id) ON DELETE RESTRICT ON UPDATE RESTRICT;
  ALTER TABLE `accionpo_pae`.`PlaneacionCoberturasHistorial`
    MODIFY COLUMN origen ENUM('MANUAL','IMPORTACION','REACTIVACION') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '';
END$$
DELIMITER ;
CALL rm0405_aplicar_estructura();
DROP PROCEDURE IF EXISTS rm0405_aplicar_estructura;

-- Recuperación ante interrupción DDL: no reejecute a ciegas. Ejecute 01 y compare
-- columnas, índices, FK y origen; si no están todos presentes, restaure el respaldo y
-- corrija manualmente el estado parcial antes de volver a ejecutar este archivo.
