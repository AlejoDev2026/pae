-- RM-04.05.01. Complemento estructural; no reconstruye ni revierte RM-04.05.
USE `accionpo_pae`;
SELECT DATABASE() AS baseActual;

DROP PROCEDURE IF EXISTS rm040501_aplicar_estructura;
DELIMITER $$
CREATE PROCEDURE rm040501_aplicar_estructura()
aplicar: BEGIN
  DECLARE columnasNuevas INT DEFAULT 0;
  DECLARE estructuraCompleta INT DEFAULT 0;
  DECLARE rm0405Completa INT DEFAULT 0;

  IF DATABASE()<>'accionpo_pae' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05.01: base de datos no autorizada'; END IF;
  IF @@foreign_key_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05.01: foreign_key_checks debe permanecer activo'; END IF;
  IF NOT EXISTS(SELECT 1 FROM `information_schema`.TABLES WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' AND ENGINE='InnoDB') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05.01: tabla requerida no disponible en InnoDB'; END IF;

  SELECT COUNT(*) INTO rm0405Completa
  FROM `information_schema`.COLUMNS
  WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos'
    AND COLUMN_NAME='grupoOrigenReactivacionId'
    AND LOWER(COLUMN_TYPE) RLIKE '^int(\\([0-9]+\\))? unsigned$' AND IS_NULLABLE='YES';
  IF rm0405Completa<>1 OR NOT EXISTS(SELECT 1 FROM `information_schema`.REFERENTIAL_CONSTRAINTS WHERE CONSTRAINT_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' AND CONSTRAINT_NAME='fk_PPSJMG_origen_reactivacion' AND UPDATE_RULE='RESTRICT' AND DELETE_RULE='RESTRICT') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05.01: RM-04.05 no esta completa; aplicacion bloqueada'; END IF;

  SELECT COUNT(*) INTO columnasNuevas FROM `information_schema`.COLUMNS
  WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos'
    AND COLUMN_NAME IN ('tipoCierre','motivoReactivacion');
  IF columnasNuevas=2 THEN
    SELECT COUNT(*) INTO estructuraCompleta FROM `information_schema`.COLUMNS
    WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos'
      AND ((COLUMN_NAME='tipoCierre' AND LOWER(COLUMN_TYPE)="enum('inactivacion','versionamiento','cambio_configuracion','otro')" AND IS_NULLABLE='YES' AND COALESCE(COLUMN_DEFAULT,'NULL')='NULL' AND CHARACTER_SET_NAME='utf8mb4' AND COLLATION_NAME='utf8mb4_unicode_ci')
        OR (COLUMN_NAME='motivoReactivacion' AND LOWER(COLUMN_TYPE)='varchar(500)' AND IS_NULLABLE='YES' AND COALESCE(COLUMN_DEFAULT,'NULL')='NULL' AND CHARACTER_SET_NAME='utf8mb4' AND COLLATION_NAME='utf8mb4_unicode_ci'));
    IF estructuraCompleta=2 THEN SELECT 'RM-04.05.01 ya fue aplicada; no se realizaron cambios' AS resultado; LEAVE aplicar; END IF;
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05.01: estructura parcial o no aprobada; no se aplicaron cambios';
  END IF;
  IF columnasNuevas<>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05.01: estructura parcial detectada; no se aplicaron cambios'; END IF;
  IF NOT EXISTS(SELECT 1 FROM `information_schema`.COLUMNS WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaSedeJornadaModalidadGrupos' AND COLUMN_NAME='motivoCierre' AND LOWER(COLUMN_TYPE)='varchar(500)' AND CHARACTER_SET_NAME='utf8mb4' AND COLLATION_NAME='utf8mb4_unicode_ci') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04.05.01: motivoCierre no tiene la definicion esperada'; END IF;

  ALTER TABLE `accionpo_pae`.`PlaneacionProgramaSedeJornadaModalidadGrupos`
    ADD COLUMN tipoCierre ENUM('INACTIVACION','VERSIONAMIENTO','CAMBIO_CONFIGURACION','OTRO') NULL DEFAULT NULL AFTER motivoCierre,
    ADD COLUMN motivoReactivacion VARCHAR(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL AFTER tipoCierre;
END$$
DELIMITER ;
CALL rm040501_aplicar_estructura();
DROP PROCEDURE IF EXISTS rm040501_aplicar_estructura;
