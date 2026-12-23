-- Etapa 4.1 - Catálogo maestro de modalidades alimentarias y sus ciclos por programa.
-- Migración aditiva: no modifica catálogos, vínculos territoriales, instituciones, sedes
-- ni estructuras históricas de Despachos.
-- No modela jornadas, grupos de beneficiarios, coberturas, cupos ni gramajes.

-- Catálogo maestro reutilizable entre programas y vigencias escolares.
CREATE TABLE IF NOT EXISTS `PlaneacionModalidadesAlimentarias` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `codigo` VARCHAR(40) NOT NULL,
  `nombre` VARCHAR(160) NOT NULL,
  `descripcion` TEXT NULL,
  `estado` TINYINT(1) NOT NULL DEFAULT 1,
  `createdBy` INT NULL,
  `updatedBy` INT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionModalidadesAlimentarias_codigo` (`codigo`),
  KEY `idx_PlaneacionModalidadesAlimentarias_estado_nombre` (`estado`, `nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Cada fila representa un ciclo de disponibilidad de una modalidad dentro de un
-- programa. Al desvincularla se cierra el ciclo; al vincularla de nuevo se crea una
-- fila nueva. Así las futuras configuraciones pueden referenciar programaModalidadId
-- sin reutilizar configuraciones históricas.
CREATE TABLE IF NOT EXISTS `PlaneacionProgramaModalidades` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `programaId` INT UNSIGNED NOT NULL,
  `modalidadId` INT UNSIGNED NOT NULL,
  `estado` TINYINT(1) NOT NULL DEFAULT 1,
  -- 1 para el ciclo activo; NULL al cerrar. Permite historial sin duplicar activos.
  `vigente` TINYINT(1) NULL DEFAULT 1,
  `vinculadoAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `desvinculadoAt` DATETIME NULL DEFAULT NULL,
  `createdBy` INT NULL,
  `updatedBy` INT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionProgramaModalidades_activa` (`programaId`, `modalidadId`, `vigente`),
  -- Prepara una FK compuesta desde futuras configuraciones de grupos/coberturas.
  UNIQUE KEY `uq_PlaneacionProgramaModalidades_id_programa_modalidad` (`id`, `programaId`, `modalidadId`),
  KEY `idx_PlaneacionProgramaModalidades_programa_estado` (`programaId`, `estado`),
  KEY `idx_PlaneacionProgramaModalidades_modalidad_estado` (`modalidadId`, `estado`),
  CONSTRAINT `fk_PlaneacionProgramaModalidades_programa`
    FOREIGN KEY (`programaId`) REFERENCES `PlaneacionProgramas` (`id`),
  CONSTRAINT `fk_PlaneacionProgramaModalidades_modalidad`
    FOREIGN KEY (`modalidadId`) REFERENCES `PlaneacionModalidadesAlimentarias` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Reglas para la futura capa de servicios, dentro de transacciones:
-- 1) Activar un ciclo exige modalidad maestra con estado = 1 y ningún ciclo vigente
--    para la misma combinación programa/modalidad.
-- 2) Cerrar un ciclo actualiza estado = 0, vigente = NULL, desvinculadoAt y updatedBy;
--    no se eliminan registros ni configuraciones dependientes.
-- 3) Reactivar una modalidad previamente usada crea un ciclo nuevo, nunca reactiva
--    una fila histórica; grupos y coberturas nuevos deberán referenciar ese nuevo id.
-- 4) Inactivar una modalidad maestra impide nuevos ciclos. Si tiene ciclos vigentes o
--    configuraciones futuras, el servicio deberá exigir su cierre o una decisión
--    explícita de negocio antes de inactivarla.
-- 5) Jornadas escolares y grupos de beneficiarios siguen siendo entidades separadas.
--    Una futura sede podrá asociar varios grupos al mismo ciclo programa-modalidad.
-- CHECK no se usa como integridad crítica por compatibilidad con MySQL anterior a 8.0.16.
