-- Etapa 8.3 - Unidad global de gramaje por producto y gramajes por programa.
-- Migración aditiva. Ejecutar manualmente después de las tablas de Programas,
-- Modalidades, Grupos de beneficiarios, Unidades y Preparaciones.
-- MariaDB 11.4 en producción aplica restricciones CHECK. Los servicios PHP
-- también validarán que la cantidad no sea negativa antes de persistir.

CREATE TABLE IF NOT EXISTS `PlaneacionProductosUnidadesGramaje` (
  `productoId` INT NOT NULL,
  `unidadMedidaId` INT UNSIGNED NOT NULL,
  `createdBy` INT NULL,
  `updatedBy` INT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`productoId`),
  KEY `idx_PlaneacionProductosUnidadesGramaje_unidad` (`unidadMedidaId`),
  CONSTRAINT `fk_PlaneacionProductosUnidadesGramaje_producto`
    FOREIGN KEY (`productoId`) REFERENCES `ProductosCatalogo` (`id`)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PlaneacionProductosUnidadesGramaje_unidad`
    FOREIGN KEY (`unidadMedidaId`) REFERENCES `PlaneacionUnidadesMedida` (`id`)
    ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `PlaneacionProgramaGramajes` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `programaId` INT UNSIGNED NOT NULL,
  `modalidadId` INT UNSIGNED NOT NULL,
  `grupoBeneficiarioId` INT UNSIGNED NOT NULL,
  `preparacionId` INT UNSIGNED NOT NULL,
  `productoId` INT NOT NULL,
  `cantidadBrutaPorBeneficiario` DECIMAL(20,9) NULL DEFAULT NULL,
  `createdBy` INT NULL,
  `updatedBy` INT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  CONSTRAINT `chk_PlaneacionProgramaGramajes_cantidad`
    CHECK (`cantidadBrutaPorBeneficiario` IS NULL OR `cantidadBrutaPorBeneficiario` >= 0),
  UNIQUE KEY `uq_PlaneacionProgramaGramajes_contexto`
    (`programaId`, `modalidadId`, `grupoBeneficiarioId`, `preparacionId`, `productoId`),
  KEY `idx_PlaneacionProgramaGramajes_modalidad` (`modalidadId`),
  KEY `idx_PlaneacionProgramaGramajes_grupo` (`grupoBeneficiarioId`),
  KEY `idx_PlaneacionProgramaGramajes_preparacion_producto` (`preparacionId`, `productoId`),
  KEY `idx_PlaneacionProgramaGramajes_producto` (`productoId`),
  CONSTRAINT `fk_PlaneacionProgramaGramajes_programa`
    FOREIGN KEY (`programaId`) REFERENCES `PlaneacionProgramas` (`id`)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PlaneacionProgramaGramajes_modalidad`
    FOREIGN KEY (`modalidadId`) REFERENCES `PlaneacionModalidadesAlimentarias` (`id`)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PlaneacionProgramaGramajes_grupo`
    FOREIGN KEY (`grupoBeneficiarioId`) REFERENCES `PlaneacionGruposBeneficiarios` (`id`)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PlaneacionProgramaGramajes_preparacion_producto`
    FOREIGN KEY (`preparacionId`, `productoId`)
    REFERENCES `PlaneacionPreparacionesProductos` (`preparacionId`, `productoId`)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PlaneacionProgramaGramajes_producto_unidad`
    FOREIGN KEY (`productoId`) REFERENCES `PlaneacionProductosUnidadesGramaje` (`productoId`)
    ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
