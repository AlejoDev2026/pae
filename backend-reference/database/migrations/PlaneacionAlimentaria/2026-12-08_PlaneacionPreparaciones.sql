-- Etapa 7.2 - Catálogo global de preparaciones alimentarias.
-- Migración aditiva. Debe ejecutarse manualmente después de la estructura base
-- que contiene ProductosCatalogo. No crea datos iniciales ni modifica tablas existentes.
-- ProductosCatalogo.id es INT con signo; productoId conserva exactamente ese tipo.

CREATE TABLE IF NOT EXISTS `PlaneacionPreparaciones` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(180) NOT NULL,
  `nombreNormalizado` VARCHAR(180) NOT NULL,
  `descripcion` TEXT NULL,
  `estado` TINYINT(1) NOT NULL DEFAULT 1,
  `createdBy` INT NULL,
  `updatedBy` INT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionPreparaciones_nombreNormalizado` (`nombreNormalizado`),
  KEY `idx_PlaneacionPreparaciones_estado` (`estado`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `PlaneacionPreparacionesProductos` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `preparacionId` INT UNSIGNED NOT NULL,
  `productoId` INT NOT NULL,
  `createdBy` INT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionPreparacionesProductos_preparacion_producto` (`preparacionId`, `productoId`),
  KEY `idx_PlaneacionPreparacionesProductos_producto` (`productoId`),
  CONSTRAINT `fk_PlaneacionPreparacionesProductos_preparacion`
    FOREIGN KEY (`preparacionId`) REFERENCES `PlaneacionPreparaciones` (`id`)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PlaneacionPreparacionesProductos_producto`
    FOREIGN KEY (`productoId`) REFERENCES `ProductosCatalogo` (`id`)
    ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
