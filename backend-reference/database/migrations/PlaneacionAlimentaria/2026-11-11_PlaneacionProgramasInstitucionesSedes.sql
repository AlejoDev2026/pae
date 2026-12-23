-- Vinculaciones de Planeación Alimentaria.
-- Migración aditiva y no destructiva: no modifica catálogos ni relaciones territoriales.
-- La integridad "sede pertenece a institución vinculada" requiere validación transaccional
-- en backend; una FK estándar no puede expresar esa dependencia entre dos filas.

CREATE TABLE IF NOT EXISTS `PlaneacionProgramaInstituciones` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `programaId` INT UNSIGNED NOT NULL,
  `institucionId` INT UNSIGNED NOT NULL,
  `estado` TINYINT(1) NOT NULL DEFAULT 1,
  -- 1 para la relación activa; NULL al desvincular. Permite historial sin duplicar activos.
  `vigente` TINYINT(1) NULL DEFAULT 1,
  `vinculadoAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `desvinculadoAt` DATETIME NULL DEFAULT NULL,
  `createdBy` INT NULL,
  `updatedBy` INT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionProgramaInstituciones_activa` (`programaId`, `institucionId`, `vigente`),
  -- Respalda la FK compuesta desde ProgramaSedes hacia el ciclo exacto del vínculo.
  UNIQUE KEY `uq_PlaneacionProgramaInstituciones_id_programa_institucion` (`id`, `programaId`, `institucionId`),
  KEY `idx_PlaneacionProgramaInstituciones_programa_estado` (`programaId`, `estado`),
  KEY `idx_PlaneacionProgramaInstituciones_institucion_estado` (`institucionId`, `estado`),
  CONSTRAINT `fk_PlaneacionProgramaInstituciones_programa`
    FOREIGN KEY (`programaId`) REFERENCES `PlaneacionProgramas` (`id`),
  CONSTRAINT `fk_PlaneacionProgramaInstituciones_institucion`
    FOREIGN KEY (`institucionId`) REFERENCES `PlaneacionInstitucionesEducativas` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `PlaneacionProgramaSedes` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `programaInstitucionId` INT UNSIGNED NOT NULL,
  `programaId` INT UNSIGNED NOT NULL,
  `institucionId` INT UNSIGNED NOT NULL,
  `sedeId` INT UNSIGNED NOT NULL,
  `estado` TINYINT(1) NOT NULL DEFAULT 1,
  -- 1 para la relación activa; NULL al desvincular. Conserva cada ciclo histórico.
  `vigente` TINYINT(1) NULL DEFAULT 1,
  `vinculadoAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `desvinculadoAt` DATETIME NULL DEFAULT NULL,
  `createdBy` INT NULL,
  `updatedBy` INT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionProgramaSedes_activa` (`programaId`, `sedeId`, `vigente`),
  KEY `idx_PlaneacionProgramaSedes_programaInstitucion` (`programaInstitucionId`),
  KEY `idx_PlaneacionProgramaSedes_programa_institucion_estado` (`programaId`, `institucionId`, `estado`),
  KEY `idx_PlaneacionProgramaSedes_institucion_sede` (`institucionId`, `sedeId`),
  CONSTRAINT `fk_PlaneacionProgramaSedes_vinculo_padre`
    FOREIGN KEY (`programaInstitucionId`, `programaId`, `institucionId`)
    REFERENCES `PlaneacionProgramaInstituciones` (`id`, `programaId`, `institucionId`),
  CONSTRAINT `fk_PlaneacionProgramaSedes_programa`
    FOREIGN KEY (`programaId`) REFERENCES `PlaneacionProgramas` (`id`),
  CONSTRAINT `fk_PlaneacionProgramaSedes_institucion`
    FOREIGN KEY (`institucionId`) REFERENCES `PlaneacionInstitucionesEducativas` (`id`),
  CONSTRAINT `fk_PlaneacionProgramaSedes_sede`
    FOREIGN KEY (`sedeId`) REFERENCES `PlaneacionSedesEducativas` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Reglas que debe validar la siguiente etapa dentro de una transacción:
-- CHECK no se usa como integridad crítica: MySQL anterior a 8.0.16 puede aceptarlo
-- sin aplicarlo. El backend debe exigir: estado=1/vigente=1 => desvinculadoAt NULL;
-- estado=0/vigente=NULL => desvinculadoAt >= vinculadoAt.
-- 1) institución.municipioId debe existir activa en PlaneacionProgramaMunicipios
--    para programaId (y, si corresponde, su departamento en ProgramaDepartamentos).
-- 2) sedeId debe tener una relación vigente en PlaneacionSedesInstituciones con institucionId.
-- 3) antes de activar una sede, debe existir el ciclo padre identificado por
--    programaInstitucionId, activo (estado=1, vigente=1) y territorialmente válido.
-- 4) desvincular una institución debe inactivar y fechar sus ProgramaSedes del programa.
