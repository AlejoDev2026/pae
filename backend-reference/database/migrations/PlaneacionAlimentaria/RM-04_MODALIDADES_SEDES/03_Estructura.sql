-- RM-04.03 — DDL. Ejecutar solo después de 02 y de un respaldo validado.
USE `accionpo_pae`;

DELIMITER $$
CREATE PROCEDURE rm04_validar_estructura()
BEGIN
  IF DATABASE()<>'accionpo_pae' OR @@foreign_key_checks<>1 OR @@check_constraint_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04: controles o base inválidos'; END IF;
  IF EXISTS(SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN ('PlaneacionJornadasAlimentarias','PlaneacionProgramaSedesJornadasModalidades','PlaneacionProgramaSedeJornadaModalidadGrupos')) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04: la estructura destino ya existe; detener'; END IF;
  IF EXISTS(SELECT 1 FROM PlaneacionCoberturas) OR EXISTS(SELECT 1 FROM PlaneacionCoberturasHistorial) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04: Coberturas debe estar vacía antes de adaptar su llave'; END IF;
  IF (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN ('PlaneacionProgramaSedes','PlaneacionProgramaModalidades','PlaneacionProgramaModalidadGruposBeneficiarios','PlaneacionCoberturas','PlaneacionCoberturasHistorial'))<>5 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04: falta una tabla base requerida'; END IF;
  IF (SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaModalidadGruposBeneficiarios' AND INDEX_NAME='uq_PPModalidadGrupo_id_contexto_completo')<>5 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04: falta el índice soporte de grupos creado por RM-02'; END IF;
  IF NOT EXISTS(SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaModalidades' AND INDEX_NAME='uq_PlaneacionProgramaModalidades_id_programa_modalidad' AND NON_UNIQUE=0 GROUP BY TABLE_SCHEMA,TABLE_NAME,INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id,programaId,modalidadId') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04: falta o no coincide el índice padre de fk_PPSJM_modalidad'; END IF;
  IF (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN ('PlaneacionProgramaSedes','PlaneacionProgramaModalidades','PlaneacionProgramaModalidadGruposBeneficiarios','PlaneacionCoberturas','PlaneacionCoberturasHistorial') AND ENGINE<>'InnoDB')>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04: las tablas base del DDL deben usar InnoDB'; END IF;
  IF NOT EXISTS(SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionCoberturas' AND INDEX_NAME='uq_PlaneacionCoberturas_contexto' AND NON_UNIQUE=0 GROUP BY TABLE_SCHEMA,TABLE_NAME,INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='programaId,sedeId,modalidadId,grupoBeneficiarioId') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04: la llave actual de Coberturas no coincide'; END IF;
  IF (SELECT COUNT(*) FROM information_schema.KEY_COLUMN_USAGE WHERE CONSTRAINT_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionCoberturas' AND CONSTRAINT_NAME IN ('fk_PlaneacionCoberturas_programa','fk_PlaneacionCoberturas_sede','fk_PlaneacionCoberturas_modalidad','fk_PlaneacionCoberturas_grupo') AND REFERENCED_TABLE_NAME IS NOT NULL)<>4 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04: faltan FKs base de Coberturas'; END IF;
  IF (SELECT COUNT(*) FROM information_schema.KEY_COLUMN_USAGE WHERE CONSTRAINT_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionCoberturasHistorial' AND CONSTRAINT_NAME IN ('fk_PlaneacionCoberturasHistorial_cobertura','fk_PlaneacionCoberturasHistorial_programa','fk_PlaneacionCoberturasHistorial_sede','fk_PlaneacionCoberturasHistorial_modalidad','fk_PlaneacionCoberturasHistorial_grupo') AND REFERENCED_TABLE_NAME IS NOT NULL)<>5 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04: faltan FKs base de CoberturasHistorial'; END IF;
END$$
DELIMITER ;
CALL rm04_validar_estructura();
DROP PROCEDURE rm04_validar_estructura;

-- RT-01 no está desplegado localmente. RM-04 incorpora su propio índice de
-- soporte sin instalar rutas y sin duplicar una llave única equivalente.
SET @rm04_indice_pps_equivalente := EXISTS(
  SELECT 1 FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaSedes' AND NON_UNIQUE=0
  GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id,programaId,sedeId'
);
SET @rm04_sql_indice_pps := IF(@rm04_indice_pps_equivalente=1,
  'SELECT ''RM-04: índice equivalente de PlaneacionProgramaSedes ya existe.'' AS resultado',
  'ALTER TABLE `accionpo_pae`.`PlaneacionProgramaSedes` ADD UNIQUE KEY `uq_PlaneacionProgramaSedes_id_programa_sede` (`id`,`programaId`,`sedeId`)');
PREPARE rm04_stmt_indice_pps FROM @rm04_sql_indice_pps; EXECUTE rm04_stmt_indice_pps; DEALLOCATE PREPARE rm04_stmt_indice_pps;
SET @rm04_indice_pps_confirmado := EXISTS(
  SELECT 1 FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaSedes' AND NON_UNIQUE=0
  GROUP BY INDEX_NAME HAVING GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX)='id,programaId,sedeId'
);
SET @rm04_sql_indice_confirmado := IF(@rm04_indice_pps_confirmado=1,
  'SELECT ''RM-04: índice padre programa-sede confirmado.'' AS resultado',
  'SIGNAL SQLSTATE ''45000'' SET MESSAGE_TEXT=''RM-04: no fue posible confirmar el índice padre programa-sede''');
PREPARE rm04_stmt_indice_confirmado FROM @rm04_sql_indice_confirmado; EXECUTE rm04_stmt_indice_confirmado; DEALLOCATE PREPARE rm04_stmt_indice_confirmado;

CREATE TABLE `PlaneacionJornadasAlimentarias` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT, `codigo` VARCHAR(40) NOT NULL, `nombre` VARCHAR(160) NOT NULL,
  `descripcion` TEXT NULL, `estado` TINYINT(1) NOT NULL DEFAULT 1,
  `createdBy` INT NULL, `updatedBy` INT NULL, `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`), UNIQUE KEY `uq_PlaneacionJornadasAlimentarias_codigo` (`codigo`),
  KEY `idx_PlaneacionJornadasAlimentarias_estado_nombre` (`estado`,`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `PlaneacionProgramaSedesJornadasModalidades` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT, `programaSedeId` INT UNSIGNED NOT NULL,
  `programaId` INT UNSIGNED NOT NULL, `sedeId` INT UNSIGNED NOT NULL, `jornadaId` INT UNSIGNED NOT NULL,
  `programaModalidadId` INT UNSIGNED NOT NULL, `modalidadId` INT UNSIGNED NOT NULL,
  `vigenciaDesde` DATE NOT NULL, `vigenciaHasta` DATE NULL, `estado` TINYINT(1) NOT NULL DEFAULT 1,
  `vigente` TINYINT(1) NULL DEFAULT 1, `configuradoAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `cerradoAt` DATETIME NULL, `createdBy` INT NULL, `updatedBy` INT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PPSJM_jornada_activa` (`programaSedeId`,`jornadaId`,`vigente`),
  UNIQUE KEY `uq_PPSJM_id_contexto` (`id`,`programaSedeId`,`programaId`,`sedeId`,`jornadaId`,`programaModalidadId`,`modalidadId`),
  KEY `idx_PPSJM_programa_sede_estado` (`programaId`,`sedeId`,`estado`), KEY `idx_PPSJM_modalidad_estado` (`programaModalidadId`,`estado`),
  CONSTRAINT `chk_PPSJM_vigencia` CHECK ((`estado`=1 AND `vigente` IS NOT NULL AND `vigente`=1 AND `cerradoAt` IS NULL AND (`vigenciaHasta` IS NULL OR `vigenciaHasta`>=`vigenciaDesde`)) OR (`estado`=0 AND `vigente` IS NULL AND `cerradoAt` IS NOT NULL)),
  CONSTRAINT `fk_PPSJM_programa_sede` FOREIGN KEY (`programaSedeId`,`programaId`,`sedeId`) REFERENCES `PlaneacionProgramaSedes` (`id`,`programaId`,`sedeId`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PPSJM_jornada` FOREIGN KEY (`jornadaId`) REFERENCES `PlaneacionJornadasAlimentarias` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PPSJM_modalidad` FOREIGN KEY (`programaModalidadId`,`programaId`,`modalidadId`) REFERENCES `PlaneacionProgramaModalidades` (`id`,`programaId`,`modalidadId`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `PlaneacionProgramaSedeJornadaModalidadGrupos` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT, `programaSedeJornadaModalidadId` INT UNSIGNED NOT NULL,
  `programaSedeId` INT UNSIGNED NOT NULL, `programaModalidadGrupoId` INT UNSIGNED NOT NULL,
  `programaModalidadId` INT UNSIGNED NOT NULL, `programaId` INT UNSIGNED NOT NULL, `sedeId` INT UNSIGNED NOT NULL,
  `jornadaId` INT UNSIGNED NOT NULL, `modalidadId` INT UNSIGNED NOT NULL, `grupoBeneficiarioId` INT UNSIGNED NOT NULL,
  `vigenciaDesde` DATE NOT NULL, `vigenciaHasta` DATE NULL, `estado` TINYINT(1) NOT NULL DEFAULT 1,
  `vigente` TINYINT(1) NULL DEFAULT 1, `configuradoAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, `cerradoAt` DATETIME NULL,
  `createdBy` INT NULL, `updatedBy` INT NULL, `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  -- Impide duplicar el grupo lógico en un mismo contexto, aunque se intente
  -- apuntar a otra versión nutricional del mismo grupo.
  UNIQUE KEY `uq_PPSJMG_grupo_vigente` (`programaSedeJornadaModalidadId`,`grupoBeneficiarioId`,`vigente`),
  UNIQUE KEY `uq_PPSJMG_id_contexto` (`id`,`programaSedeJornadaModalidadId`,`programaSedeId`,`programaModalidadGrupoId`,`programaModalidadId`,`programaId`,`sedeId`,`jornadaId`,`modalidadId`,`grupoBeneficiarioId`),
  UNIQUE KEY `uq_PPSJMG_cobertura_contexto` (`id`,`programaSedeJornadaModalidadId`,`programaId`,`sedeId`,`jornadaId`,`modalidadId`,`grupoBeneficiarioId`),
  KEY `idx_PPSJMG_programa_sede_jornada` (`programaId`,`sedeId`,`jornadaId`,`estado`),
  CONSTRAINT `chk_PPSJMG_vigencia` CHECK ((`estado`=1 AND `vigente` IS NOT NULL AND `vigente`=1 AND `cerradoAt` IS NULL AND (`vigenciaHasta` IS NULL OR `vigenciaHasta`>=`vigenciaDesde`)) OR (`estado`=0 AND `vigente` IS NULL AND `cerradoAt` IS NOT NULL)),
  CONSTRAINT `fk_PPSJMG_contexto_sede` FOREIGN KEY (`programaSedeJornadaModalidadId`,`programaSedeId`,`programaId`,`sedeId`,`jornadaId`,`programaModalidadId`,`modalidadId`) REFERENCES `PlaneacionProgramaSedesJornadasModalidades` (`id`,`programaSedeId`,`programaId`,`sedeId`,`jornadaId`,`programaModalidadId`,`modalidadId`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PPSJMG_contexto_nutricional` FOREIGN KEY (`programaModalidadGrupoId`,`programaModalidadId`,`programaId`,`modalidadId`,`grupoBeneficiarioId`) REFERENCES `PlaneacionProgramaModalidadGruposBeneficiarios` (`id`,`programaModalidadId`,`programaId`,`modalidadId`,`grupoBeneficiarioId`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

ALTER TABLE `PlaneacionCoberturas`
  DROP INDEX `uq_PlaneacionCoberturas_contexto`,
  ADD COLUMN `programaSedeJornadaModalidadId` INT UNSIGNED NOT NULL AFTER `sedeId`,
  ADD COLUMN `programaSedeJornadaModalidadGrupoId` INT UNSIGNED NOT NULL AFTER `grupoBeneficiarioId`,
  ADD COLUMN `jornadaId` INT UNSIGNED NOT NULL AFTER `modalidadId`,
  ADD UNIQUE KEY `uq_PlaneacionCoberturas_contexto_sede_jornada_grupo` (`programaId`,`sedeId`,`jornadaId`,`modalidadId`,`grupoBeneficiarioId`),
  ADD KEY `idx_PlaneacionCoberturas_operacion` (`programaSedeJornadaModalidadGrupoId`),
  ADD CONSTRAINT `fk_PlaneacionCoberturas_operacion` FOREIGN KEY (`programaSedeJornadaModalidadGrupoId`,`programaSedeJornadaModalidadId`,`programaId`,`sedeId`,`jornadaId`,`modalidadId`,`grupoBeneficiarioId`) REFERENCES `PlaneacionProgramaSedeJornadaModalidadGrupos` (`id`,`programaSedeJornadaModalidadId`,`programaId`,`sedeId`,`jornadaId`,`modalidadId`,`grupoBeneficiarioId`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `PlaneacionCoberturasHistorial`
  ADD COLUMN `programaSedeJornadaModalidadId` INT UNSIGNED NOT NULL AFTER `sedeId`,
  ADD COLUMN `programaSedeJornadaModalidadGrupoId` INT UNSIGNED NOT NULL AFTER `grupoBeneficiarioId`,
  ADD COLUMN `jornadaId` INT UNSIGNED NOT NULL AFTER `modalidadId`,
  ADD KEY `idx_PlaneacionCoberturasHistorial_operacion_fecha` (`programaSedeJornadaModalidadGrupoId`,`createdAt`),
  ADD CONSTRAINT `fk_PlaneacionCoberturasHistorial_operacion` FOREIGN KEY (`programaSedeJornadaModalidadGrupoId`,`programaSedeJornadaModalidadId`,`programaId`,`sedeId`,`jornadaId`,`modalidadId`,`grupoBeneficiarioId`) REFERENCES `PlaneacionProgramaSedeJornadaModalidadGrupos` (`id`,`programaSedeJornadaModalidadId`,`programaId`,`sedeId`,`jornadaId`,`modalidadId`,`grupoBeneficiarioId`) ON DELETE RESTRICT ON UPDATE RESTRICT;
