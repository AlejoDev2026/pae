-- CAL-01.02 - Estructura del Calendario Alimentario.
-- DDL no reversible mediante ROLLBACK convencional en MariaDB.
-- Ejecutar solo después de aprobar CAL-01.01_VerificacionesPrevias.sql.

USE `accionpo_pae`;

CREATE TABLE `PlaneacionProgramaCalendarioMenus` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `programaId` INT UNSIGNED NOT NULL,
  `programaModalidadId` INT UNSIGNED NOT NULL,
  `modalidadId` INT UNSIGNED NOT NULL,
  `fecha` DATE NOT NULL,
  `menuId` INT UNSIGNED NOT NULL,
  `menuModalidadId` INT UNSIGNED NOT NULL,
  `estado` TINYINT(1) NOT NULL DEFAULT 1,
  `vigente` TINYINT(1) NULL DEFAULT 1,
  `programacionOrigenId` INT UNSIGNED NULL,
  `programadoAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `retiradoAt` DATETIME NULL,
  `createdBy` INT NULL,
  `updatedBy` INT NULL,
  `retiradoBy` INT NULL,
  `motivoRetiro` VARCHAR(500) NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PPCalendarioMenu_vigente` (`programaId`, `modalidadId`, `fecha`, `vigente`),
  KEY `idx_PPCalendarioMenu_programa_modalidad_fecha_estado` (`programaId`, `programaModalidadId`, `fecha`, `estado`),
  KEY `idx_PPCalendarioMenu_menu_fecha_estado` (`menuId`, `fecha`, `estado`),
  KEY `idx_PPCalendarioMenu_origen` (`programacionOrigenId`),
  KEY `idx_PPCalendarioMenu_contexto_modalidad` (`programaModalidadId`, `programaId`, `modalidadId`),
  KEY `idx_PPCalendarioMenu_menu_modalidad_contexto` (`menuModalidadId`, `menuId`, `programaModalidadId`, `programaId`, `modalidadId`),
  CONSTRAINT `chk_PPCalendarioMenu_vigencia` CHECK (
    (`estado` = 1 AND `vigente` IS NOT NULL AND `vigente` = 1 AND `retiradoAt` IS NULL)
    OR
    (`estado` = 0 AND `vigente` IS NULL AND `retiradoAt` IS NOT NULL)
  ),
  CONSTRAINT `fk_PPCalendarioMenu_programa_modalidad`
    FOREIGN KEY (`programaModalidadId`, `programaId`, `modalidadId`)
    REFERENCES `PlaneacionProgramaModalidades` (`id`, `programaId`, `modalidadId`)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PPCalendarioMenu_menu_modalidad`
    FOREIGN KEY (`menuModalidadId`, `menuId`, `programaModalidadId`, `programaId`, `modalidadId`)
    REFERENCES `PlaneacionProgramaMenusModalidades` (`id`, `menuId`, `programaModalidadId`, `programaId`, `modalidadId`)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PPCalendarioMenu_origen`
    FOREIGN KEY (`programacionOrigenId`)
    REFERENCES `PlaneacionProgramaCalendarioMenus` (`id`)
    ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- No inserta datos, no altera tablas padre y no establece relaciones con Ciclos.
