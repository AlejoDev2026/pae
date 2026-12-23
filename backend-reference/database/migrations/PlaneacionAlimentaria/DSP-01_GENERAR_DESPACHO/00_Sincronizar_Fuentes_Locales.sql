-- DSP-01 | Sincronización local autorizada de fuentes faltantes.
-- Extraído de accionpo_pae (5)(1).sql; no importa datos ni altera tablas existentes.
USE `accionpo_pae`;
SELECT DATABASE() AS baseActual;

CREATE TABLE `accionpo_pae`.`PlaneacionRutasDistribucion` (
  `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `programaId` int(10) UNSIGNED NOT NULL,
  `codigo` varchar(40) NOT NULL,
  `nombre` varchar(160) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PRutasDistribucion_programa_codigo` (`programaId`,`codigo`),
  UNIQUE KEY `uq_PRutasDistribucion_id_programa` (`id`,`programaId`),
  KEY `idx_PRutasDistribucion_programa_estado` (`programaId`,`estado`),
  CONSTRAINT `fk_PRutasDistribucion_programa` FOREIGN KEY (`programaId`) REFERENCES `accionpo_pae`.`PlaneacionProgramas` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `accionpo_pae`.`PlaneacionRutasDistribucionSedes` (
  `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `rutaId` int(10) UNSIGNED NOT NULL,
  `programaId` int(10) UNSIGNED NOT NULL,
  `programaSedeId` int(10) UNSIGNED NOT NULL,
  `sedeId` int(10) UNSIGNED NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `vigente` tinyint(1) DEFAULT 1,
  `asociadoAt` datetime NOT NULL DEFAULT current_timestamp(),
  `retiradoAt` datetime DEFAULT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `retiradoBy` int(11) DEFAULT NULL,
  `motivoRetiro` varchar(500) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PRutasDistribucionSedes_activa` (`programaId`,`sedeId`,`vigente`),
  KEY `idx_PRutasDistribucionSedes_ruta_programa` (`rutaId`,`programaId`),
  KEY `idx_PRutasDistribucionSedes_ruta_estado` (`rutaId`,`estado`),
  KEY `idx_PRutasDistribucionSedes_programa_estado` (`programaId`,`estado`),
  KEY `fk_PRutasDistribucionSedes_programa_sede` (`programaSedeId`,`programaId`,`sedeId`),
  CONSTRAINT `fk_PRutasDistribucionSedes_programa_sede` FOREIGN KEY (`programaSedeId`,`programaId`,`sedeId`) REFERENCES `accionpo_pae`.`PlaneacionProgramaSedes` (`id`,`programaId`,`sedeId`),
  CONSTRAINT `fk_PRutasDistribucionSedes_ruta_programa` FOREIGN KEY (`rutaId`,`programaId`) REFERENCES `accionpo_pae`.`PlaneacionRutasDistribucion` (`id`,`programaId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `accionpo_pae`.`PlaneacionProgramaCalendarioMenus` (
  `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `programaId` int(10) UNSIGNED NOT NULL,
  `programaModalidadId` int(10) UNSIGNED NOT NULL,
  `modalidadId` int(10) UNSIGNED NOT NULL,
  `fecha` date NOT NULL,
  `menuId` int(10) UNSIGNED NOT NULL,
  `menuModalidadId` int(10) UNSIGNED NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `vigente` tinyint(1) DEFAULT 1,
  `programacionOrigenId` int(10) UNSIGNED DEFAULT NULL,
  `programadoAt` datetime NOT NULL DEFAULT current_timestamp(),
  `retiradoAt` datetime DEFAULT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `retiradoBy` int(11) DEFAULT NULL,
  `motivoRetiro` varchar(500) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PPCalendarioMenu_vigente_menu` (`programaId`,`modalidadId`,`fecha`,`menuId`,`vigente`),
  KEY `idx_PPCalendarioMenu_programa_modalidad_fecha_estado` (`programaId`,`programaModalidadId`,`fecha`,`estado`),
  KEY `idx_PPCalendarioMenu_menu_fecha_estado` (`menuId`,`fecha`,`estado`),
  KEY `idx_PPCalendarioMenu_origen` (`programacionOrigenId`),
  KEY `idx_PPCalendarioMenu_contexto_modalidad` (`programaModalidadId`,`programaId`,`modalidadId`),
  KEY `idx_PPCalendarioMenu_menu_modalidad_contexto` (`menuModalidadId`,`menuId`,`programaModalidadId`,`programaId`,`modalidadId`),
  CONSTRAINT `fk_PPCalendarioMenu_menu_modalidad` FOREIGN KEY (`menuModalidadId`,`menuId`,`programaModalidadId`,`programaId`,`modalidadId`) REFERENCES `accionpo_pae`.`PlaneacionProgramaMenusModalidades` (`id`,`menuId`,`programaModalidadId`,`programaId`,`modalidadId`),
  CONSTRAINT `fk_PPCalendarioMenu_origen` FOREIGN KEY (`programacionOrigenId`) REFERENCES `accionpo_pae`.`PlaneacionProgramaCalendarioMenus` (`id`),
  CONSTRAINT `fk_PPCalendarioMenu_programa_modalidad` FOREIGN KEY (`programaModalidadId`,`programaId`,`modalidadId`) REFERENCES `accionpo_pae`.`PlaneacionProgramaModalidades` (`id`,`programaId`,`modalidadId`)
);
