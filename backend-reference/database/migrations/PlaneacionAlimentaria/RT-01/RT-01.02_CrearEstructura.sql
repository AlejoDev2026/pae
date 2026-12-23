-- RT-01.02 - DDL protegido. Cada operación es condicional y verificable.
USE `accionpo_pae`;

SET @rt_esquema := 'accionpo_pae';
SET @rt_precondiciones := (
  DATABASE() = @rt_esquema AND @@foreign_key_checks = 1 AND @@check_constraint_checks = 1
  AND (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=@rt_esquema AND TABLE_NAME IN ('PlaneacionRutasDistribucion','PlaneacionRutasDistribucionSedes')) = 0
  AND (SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=@rt_esquema AND TABLE_NAME='PlaneacionProgramaSedes' AND INDEX_NAME='uq_PlaneacionProgramaSedes_id_programa_sede') = 0
  AND (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@rt_esquema AND ((TABLE_NAME='PlaneacionProgramas' AND COLUMN_NAME='id' AND COLUMN_TYPE='int(10) unsigned') OR (TABLE_NAME='PlaneacionProgramaSedes' AND COLUMN_NAME IN ('id','programaId','sedeId') AND COLUMN_TYPE='int(10) unsigned'))) = 4
);

-- Paso 1: índice de soporte; con precondición falsa solo informa.
SET @rt_sql_1 := IF(@rt_precondiciones=1,
  'ALTER TABLE `accionpo_pae`.`PlaneacionProgramaSedes` ADD UNIQUE KEY `uq_PlaneacionProgramaSedes_id_programa_sede` (`id`,`programaId`,`sedeId`)',
  'SELECT ''RT-01 detenida: precondiciones no aprobadas; no se ejecutó ALTER.'' AS resultado');
PREPARE rt_stmt_1 FROM @rt_sql_1; EXECUTE rt_stmt_1; DEALLOCATE PREPARE rt_stmt_1;
SET @rt_paso_1 := (@rt_precondiciones=1 AND (SELECT COUNT(*)=3 AND MIN(NON_UNIQUE)=0 AND GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX SEPARATOR ',')='id,programaId,sedeId' FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=@rt_esquema AND TABLE_NAME='PlaneacionProgramaSedes' AND INDEX_NAME='uq_PlaneacionProgramaSedes_id_programa_sede'));

-- Paso 2: tabla padre de rutas; depende de paso 1 comprobado.
SET @rt_sql_2 := IF(@rt_paso_1=1,
  'CREATE TABLE `accionpo_pae`.`PlaneacionRutasDistribucion` (`id` INT UNSIGNED NOT NULL AUTO_INCREMENT,`programaId` INT UNSIGNED NOT NULL,`codigo` VARCHAR(40) NOT NULL,`nombre` VARCHAR(160) NOT NULL,`descripcion` TEXT NULL,`estado` TINYINT(1) NOT NULL DEFAULT 1,`createdBy` INT NULL,`updatedBy` INT NULL,`createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,`updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,PRIMARY KEY (`id`),UNIQUE KEY `uq_PRutasDistribucion_programa_codigo` (`programaId`,`codigo`),UNIQUE KEY `uq_PRutasDistribucion_id_programa` (`id`,`programaId`),KEY `idx_PRutasDistribucion_programa_estado` (`programaId`,`estado`),CONSTRAINT `fk_PRutasDistribucion_programa` FOREIGN KEY (`programaId`) REFERENCES `accionpo_pae`.`PlaneacionProgramas` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci',
  'SELECT ''RT-01 detenida: índice soporte no confirmado; no se creó la tabla de rutas.'' AS resultado');
PREPARE rt_stmt_2 FROM @rt_sql_2; EXECUTE rt_stmt_2; DEALLOCATE PREPARE rt_stmt_2;
SET @rt_paso_2 := (@rt_paso_1=1 AND (SELECT ENGINE='InnoDB' AND TABLE_COLLATION='utf8mb4_unicode_ci' FROM information_schema.TABLES WHERE TABLE_SCHEMA=@rt_esquema AND TABLE_NAME='PlaneacionRutasDistribucion') AND (SELECT COUNT(*)=10 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@rt_esquema AND TABLE_NAME='PlaneacionRutasDistribucion') AND (SELECT COUNT(*)=1 FROM information_schema.KEY_COLUMN_USAGE WHERE CONSTRAINT_SCHEMA=@rt_esquema AND TABLE_NAME='PlaneacionRutasDistribucion' AND CONSTRAINT_NAME='fk_PRutasDistribucion_programa' AND COLUMN_NAME='programaId' AND REFERENCED_TABLE_SCHEMA=@rt_esquema AND REFERENCED_TABLE_NAME='PlaneacionProgramas' AND REFERENCED_COLUMN_NAME='id'));

-- Paso 3: asociaciones; depende de tabla padre creada y verificada.
SET @rt_sql_3 := IF(@rt_paso_2=1,
  'CREATE TABLE `accionpo_pae`.`PlaneacionRutasDistribucionSedes` (`id` INT UNSIGNED NOT NULL AUTO_INCREMENT,`rutaId` INT UNSIGNED NOT NULL,`programaId` INT UNSIGNED NOT NULL,`programaSedeId` INT UNSIGNED NOT NULL,`sedeId` INT UNSIGNED NOT NULL,`estado` TINYINT(1) NOT NULL DEFAULT 1,`vigente` TINYINT(1) NULL DEFAULT 1,`asociadoAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,`retiradoAt` DATETIME NULL DEFAULT NULL,`createdBy` INT NULL,`updatedBy` INT NULL,`retiradoBy` INT NULL,`motivoRetiro` VARCHAR(500) NULL,`createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,`updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,PRIMARY KEY (`id`),UNIQUE KEY `uq_PRutasDistribucionSedes_activa` (`programaId`,`sedeId`,`vigente`),KEY `idx_PRutasDistribucionSedes_ruta_programa` (`rutaId`,`programaId`),KEY `idx_PRutasDistribucionSedes_ruta_estado` (`rutaId`,`estado`),KEY `idx_PRutasDistribucionSedes_programa_estado` (`programaId`,`estado`),CONSTRAINT `chk_PRutasDistribucionSedes_vigencia` CHECK ((`estado`=1 AND `vigente` IS NOT NULL AND `vigente`=1 AND `retiradoAt` IS NULL) OR (`estado`=0 AND `vigente` IS NULL AND `retiradoAt` IS NOT NULL)),CONSTRAINT `fk_PRutasDistribucionSedes_ruta_programa` FOREIGN KEY (`rutaId`,`programaId`) REFERENCES `accionpo_pae`.`PlaneacionRutasDistribucion` (`id`,`programaId`) ON DELETE RESTRICT ON UPDATE RESTRICT,CONSTRAINT `fk_PRutasDistribucionSedes_programa_sede` FOREIGN KEY (`programaSedeId`,`programaId`,`sedeId`) REFERENCES `accionpo_pae`.`PlaneacionProgramaSedes` (`id`,`programaId`,`sedeId`) ON DELETE RESTRICT ON UPDATE RESTRICT) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci',
  'SELECT ''RT-01 detenida: tabla de rutas no verificada; no se creó la tabla de asociaciones.'' AS resultado');
PREPARE rt_stmt_3 FROM @rt_sql_3; EXECUTE rt_stmt_3; DEALLOCATE PREPARE rt_stmt_3;
SET @rt_paso_3 := (@rt_paso_2=1 AND (SELECT COUNT(*)=15 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@rt_esquema AND TABLE_NAME='PlaneacionRutasDistribucionSedes') AND (SELECT COUNT(*)=2 FROM information_schema.REFERENTIAL_CONSTRAINTS WHERE CONSTRAINT_SCHEMA=@rt_esquema AND TABLE_NAME='PlaneacionRutasDistribucionSedes') AND (SELECT COUNT(*)=1 FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA=@rt_esquema AND TABLE_NAME='PlaneacionRutasDistribucionSedes' AND CONSTRAINT_NAME='chk_PRutasDistribucionSedes_vigencia' AND CONSTRAINT_TYPE='CHECK'));
SELECT @rt_precondiciones AS precondicionesAprobadas, @rt_paso_1 AS indiceSoporteConfirmado, @rt_paso_2 AS rutasConfirmada, @rt_paso_3 AS asociacionesConfirmada;

-- Recuperación parcial: no repetir este archivo. Detener escrituras, respaldar e inspeccionar;
-- RT-01.04 solo es aplicable con autorización y estructuras vacías.
