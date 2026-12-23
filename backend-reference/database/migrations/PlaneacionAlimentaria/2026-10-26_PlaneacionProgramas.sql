CREATE TABLE IF NOT EXISTS `PlaneacionProgramas` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `codigo` VARCHAR(40) NOT NULL,
    `nombre` VARCHAR(160) NOT NULL,
    `anioEscolar` SMALLINT UNSIGNED NOT NULL,
    `fechaInicio` DATE NOT NULL,
    `fechaFin` DATE NOT NULL,
    `descripcion` TEXT NULL,
    `estado` TINYINT(1) NOT NULL DEFAULT 1,
    `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_PlaneacionProgramas_codigo` (`codigo`),
    UNIQUE KEY `uq_PlaneacionProgramas_nombre_anio` (`nombre`, `anioEscolar`),
    KEY `idx_PlaneacionProgramas_anio_estado` (`anioEscolar`, `estado`),
    KEY `idx_PlaneacionProgramas_nombre` (`nombre`),
    CONSTRAINT `chk_PlaneacionProgramas_fechas` CHECK (`fechaFin` >= `fechaInicio`),
    CONSTRAINT `chk_PlaneacionProgramas_estado` CHECK (`estado` IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
