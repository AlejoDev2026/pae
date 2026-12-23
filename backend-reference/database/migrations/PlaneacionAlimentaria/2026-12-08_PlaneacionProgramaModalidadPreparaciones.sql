-- Etapa 8.6: preparaciones disponibles por ciclo programa-modalidad.
-- Migración aditiva. No modifica las tablas de gramajes ni las preparaciones maestras.

CREATE TABLE IF NOT EXISTS `PlaneacionProgramaModalidadPreparaciones` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `programaModalidadId` INT UNSIGNED NOT NULL,
  `programaId` INT UNSIGNED NOT NULL,
  `modalidadId` INT UNSIGNED NOT NULL,
  `preparacionId` INT UNSIGNED NOT NULL,
  `estado` TINYINT(1) NOT NULL DEFAULT 1,
  `vigente` TINYINT(1) NULL DEFAULT 1,
  `vinculadoAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `desvinculadoAt` DATETIME NULL DEFAULT NULL,
  `createdBy` INT NULL,
  `updatedBy` INT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionProgramaModalidadPreparaciones_activa` (`programaModalidadId`, `preparacionId`, `vigente`),
  KEY `idx_PMP_programa_modalidad_estado` (`programaId`, `modalidadId`, `estado`),
  KEY `idx_PlaneacionProgramaModalidadPreparaciones_preparacion_estado` (`preparacionId`, `estado`),
  UNIQUE KEY `uq_PlaneacionProgramaModalidadPreparaciones_id_contexto` (`id`, `programaModalidadId`, `programaId`, `modalidadId`),
  CONSTRAINT `fk_PlaneacionProgramaModalidadPreparaciones_ciclo`
    FOREIGN KEY (`programaModalidadId`, `programaId`, `modalidadId`)
    REFERENCES `PlaneacionProgramaModalidades` (`id`, `programaId`, `modalidadId`)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PlaneacionProgramaModalidadPreparaciones_preparacion`
    FOREIGN KEY (`preparacionId`) REFERENCES `PlaneacionPreparaciones` (`id`)
    ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- estado=1/vigente=1 representa el vínculo actual. Al desvincular, el servicio
-- establece estado=0, vigente=NULL y desvinculadoAt, conservando el historial.
