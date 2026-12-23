-- Catalogo maestro independiente. Las sedes no almacenan codigo DANE.
CREATE TABLE IF NOT EXISTS `PlaneacionSedesEducativas` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(200) NOT NULL,
  `municipioId` INT UNSIGNED NOT NULL,
  `codigoDane` VARCHAR(50) NULL DEFAULT NULL,
  `codigoInterface` VARCHAR(50) NULL DEFAULT NULL,
  `tipoZona` ENUM('RURAL','URBANO') NOT NULL,
  `direccion` VARCHAR(250) NULL,
  `telefono` VARCHAR(40) NULL,
  `contacto` VARCHAR(160) NULL,
  `observaciones` TEXT NULL,
  `estado` TINYINT(1) NOT NULL DEFAULT 1,
  `createdBy` INT NULL,
  `updatedBy` INT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_planeacion_sedes_municipio` (`municipioId`),
  KEY `idx_planeacion_sedes_nombre_municipio` (`nombre`,`municipioId`),
  KEY `idx_planeacion_sedes_zona_estado` (`tipoZona`,`estado`),
  CONSTRAINT `fk_planeacion_sedes_municipio` FOREIGN KEY (`municipioId`) REFERENCES `PlaneacionMunicipios` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `PlaneacionSedesInstituciones` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `sedeId` INT UNSIGNED NOT NULL,
  `institucionId` INT UNSIGNED NOT NULL,
  `fechaInicio` DATE NOT NULL,
  `fechaFin` DATE NULL,
  `motivoCambio` VARCHAR(500) NULL,
  `createdBy` INT NULL,
  `updatedBy` INT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_planeacion_sedes_instituciones_vigente` (`sedeId`,`fechaFin`),
  KEY `idx_planeacion_sedes_instituciones_institucion` (`institucionId`),
  CONSTRAINT `chk_planeacion_sede_institucion_fechas` CHECK (`fechaFin` IS NULL OR `fechaFin` >= `fechaInicio`),
  CONSTRAINT `fk_planeacion_sede_institucion_sede` FOREIGN KEY (`sedeId`) REFERENCES `PlaneacionSedesEducativas` (`id`),
  CONSTRAINT `fk_planeacion_sede_institucion_institucion` FOREIGN KEY (`institucionId`) REFERENCES `PlaneacionInstitucionesEducativas` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
