-- Catálogos geográficos y habilitación territorial por programa.
-- Fuente de carga maestra: DIVIPOLA DANE, MGN 2025.
CREATE TABLE IF NOT EXISTS `PlaneacionDepartamentos` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `codigoDane` CHAR(2) NOT NULL,
  `nombre` VARCHAR(120) NOT NULL,
  `estado` TINYINT(1) NOT NULL DEFAULT 1,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionDepartamentos_codigoDane` (`codigoDane`),
  KEY `idx_PlaneacionDepartamentos_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `PlaneacionMunicipios` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `departamentoId` INT UNSIGNED NOT NULL,
  `codigoDane` CHAR(5) NOT NULL,
  `nombre` VARCHAR(120) NOT NULL,
  `estado` TINYINT(1) NOT NULL DEFAULT 1,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionMunicipios_codigoDane` (`codigoDane`),
  KEY `idx_PlaneacionMunicipios_departamento_nombre` (`departamentoId`, `nombre`),
  CONSTRAINT `fk_PlaneacionMunicipios_departamento` FOREIGN KEY (`departamentoId`) REFERENCES `PlaneacionDepartamentos` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `PlaneacionProgramaDepartamentos` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `programaId` INT UNSIGNED NOT NULL,
  `departamentoId` INT UNSIGNED NOT NULL,
  `estado` TINYINT(1) NOT NULL DEFAULT 1,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `createdBy` INT UNSIGNED NULL,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `updatedBy` INT UNSIGNED NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionProgramaDepartamentos_programa_departamento` (`programaId`, `departamentoId`),
  KEY `idx_PlaneacionProgramaDepartamentos_programa_estado` (`programaId`, `estado`),
  CONSTRAINT `fk_PlaneacionProgramaDepartamentos_programa` FOREIGN KEY (`programaId`) REFERENCES `PlaneacionProgramas` (`id`),
  CONSTRAINT `fk_PlaneacionProgramaDepartamentos_departamento` FOREIGN KEY (`departamentoId`) REFERENCES `PlaneacionDepartamentos` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `PlaneacionProgramaMunicipios` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `programaId` INT UNSIGNED NOT NULL,
  `municipioId` INT UNSIGNED NOT NULL,
  `estado` TINYINT(1) NOT NULL DEFAULT 1,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `createdBy` INT UNSIGNED NULL,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `updatedBy` INT UNSIGNED NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionProgramaMunicipios_programa_municipio` (`programaId`, `municipioId`),
  KEY `idx_PlaneacionProgramaMunicipios_programa_estado` (`programaId`, `estado`),
  CONSTRAINT `fk_PlaneacionProgramaMunicipios_programa` FOREIGN KEY (`programaId`) REFERENCES `PlaneacionProgramas` (`id`),
  CONSTRAINT `fk_PlaneacionProgramaMunicipios_municipio` FOREIGN KEY (`municipioId`) REFERENCES `PlaneacionMunicipios` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
