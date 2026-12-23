-- Catálogo maestro independiente de instituciones educativas para Planeación Alimentaria.
-- Las instituciones son oficiales por definición funcional; no se requiere campo de sector.
-- No depende de programas ni de años escolares. Las futuras sedes se relacionarán en su propia tabla.
CREATE TABLE IF NOT EXISTS `PlaneacionInstitucionesEducativas` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `municipioId` INT UNSIGNED NOT NULL,
  `codigoDane` VARCHAR(50) NULL DEFAULT NULL,
  `nombre` VARCHAR(200) NOT NULL,
  `tipoZona` ENUM('RURAL', 'URBANO') NOT NULL,
  `direccion` VARCHAR(250) NULL,
  `telefono` VARCHAR(40) NULL,
  `correoInstitucional` VARCHAR(160) NULL,
  `observaciones` TEXT NULL,
  `estado` TINYINT(1) NOT NULL DEFAULT 1,
  `createdBy` INT NULL,
  `updatedBy` INT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_planeacion_instituciones_codigo_dane` (`codigoDane`),
  UNIQUE KEY `uq_planeacion_instituciones_municipio_nombre` (`municipioId`, `nombre`),
  KEY `idx_planeacion_instituciones_municipio` (`municipioId`),
  KEY `idx_planeacion_instituciones_zona_estado` (`tipoZona`, `estado`),
  CONSTRAINT `fk_planeacion_instituciones_municipio`
    FOREIGN KEY (`municipioId`) REFERENCES `PlaneacionMunicipios` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
