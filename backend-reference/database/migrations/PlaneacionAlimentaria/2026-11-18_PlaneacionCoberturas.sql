-- Coberturas: migración aditiva. NO EJECUTAR sin aprobación.
-- La cobertura no almacena institución, vigencias, programaModalidadId ni una versión temporal de grupo.

-- Ejecutar después de las migraciones de Programas, Sedes, Modalidades y Grupos.
-- Verificación previa manual: las cuatro tablas referenciadas deben existir con
-- InnoDB, id INT UNSIGNED y utf8mb4_unicode_ci.
-- CREATE TABLE IF NOT EXISTS no valida una tabla ya existente: antes de ejecutar,
-- comprobar que PlaneacionCoberturas y PlaneacionCoberturasHistorial no existan o
-- que SHOW CREATE TABLE de ambas coincida con esta migración. Si hay diferencias,
-- detener la ejecución y preparar una migración correctiva explícita; no confiar en
-- que IF NOT EXISTS adapte una estructura incompatible.
CREATE TABLE IF NOT EXISTS `PlaneacionCoberturas` (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  programaId INT UNSIGNED NOT NULL,
  sedeId INT UNSIGNED NOT NULL,
  modalidadId INT UNSIGNED NOT NULL,
  grupoBeneficiarioId INT UNSIGNED NOT NULL,
  cantidad INT UNSIGNED NOT NULL,
  version INT UNSIGNED NOT NULL DEFAULT 1,
  createdBy INT NULL,
  updatedBy INT NULL,
  createdAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_PlaneacionCoberturas_contexto (programaId, sedeId, modalidadId, grupoBeneficiarioId),
  KEY idx_PlaneacionCoberturas_programa_modalidad (programaId, modalidadId),
  KEY idx_PlaneacionCoberturas_sede (sedeId),
  KEY idx_PlaneacionCoberturas_grupo (grupoBeneficiarioId),
  CONSTRAINT `fk_PlaneacionCoberturas_programa` FOREIGN KEY (`programaId`) REFERENCES `PlaneacionProgramas` (`id`),
  CONSTRAINT `fk_PlaneacionCoberturas_sede` FOREIGN KEY (`sedeId`) REFERENCES `PlaneacionSedesEducativas` (`id`),
  CONSTRAINT `fk_PlaneacionCoberturas_modalidad` FOREIGN KEY (`modalidadId`) REFERENCES `PlaneacionModalidadesAlimentarias` (`id`),
  CONSTRAINT `fk_PlaneacionCoberturas_grupo` FOREIGN KEY (`grupoBeneficiarioId`) REFERENCES `PlaneacionGruposBeneficiarios` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Historial inmutable: no hay ON DELETE CASCADE para preservar trazabilidad.
-- Los servicios solo insertan eventos: no actualizan ni eliminan filas históricas.
-- importacionLoteId no se incorpora hasta que exista un diseño aprobado para sus lotes.
CREATE TABLE IF NOT EXISTS `PlaneacionCoberturasHistorial` (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  coberturaId INT UNSIGNED NOT NULL,
  programaId INT UNSIGNED NOT NULL,
  sedeId INT UNSIGNED NOT NULL,
  modalidadId INT UNSIGNED NOT NULL,
  grupoBeneficiarioId INT UNSIGNED NOT NULL,
  cantidadAnterior INT UNSIGNED NULL,
  cantidadNueva INT UNSIGNED NOT NULL,
  versionAnterior INT UNSIGNED NULL,
  versionNueva INT UNSIGNED NOT NULL,
  accion ENUM('CREACION', 'ACTUALIZACION') NOT NULL,
  origen ENUM('MANUAL', 'IMPORTACION') NOT NULL,
  motivo VARCHAR(500) NOT NULL,
  usuarioId INT NULL,
  createdAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_PlaneacionCoberturasHistorial_cobertura_fecha (coberturaId, createdAt),
  KEY idx_PlaneacionCoberturasHistorial_contexto_fecha (programaId, sedeId, modalidadId, grupoBeneficiarioId, createdAt),
  KEY idx_PlaneacionCoberturasHistorial_usuario_fecha (usuarioId, createdAt),
  CONSTRAINT `fk_PlaneacionCoberturasHistorial_cobertura` FOREIGN KEY (`coberturaId`) REFERENCES `PlaneacionCoberturas` (`id`),
  CONSTRAINT `fk_PlaneacionCoberturasHistorial_programa` FOREIGN KEY (`programaId`) REFERENCES `PlaneacionProgramas` (`id`),
  CONSTRAINT `fk_PlaneacionCoberturasHistorial_sede` FOREIGN KEY (`sedeId`) REFERENCES `PlaneacionSedesEducativas` (`id`),
  CONSTRAINT `fk_PlaneacionCoberturasHistorial_modalidad` FOREIGN KEY (`modalidadId`) REFERENCES `PlaneacionModalidadesAlimentarias` (`id`),
  CONSTRAINT `fk_PlaneacionCoberturasHistorial_grupo` FOREIGN KEY (`grupoBeneficiarioId`) REFERENCES `PlaneacionGruposBeneficiarios` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Servicios futuros: validar asociaciones vigentes, grupo ACTUAL/FUTURO no cancelado,
-- concurrencia con version, y registrar historial dentro de la misma transacción.
-- Importaciones: validar todo el archivo, bloquear filas con FOR UPDATE y guardar atómicamente.
-- Traslados: la cobertura permanece por sedeId; totales institucionales se resuelven por fecha.
--
-- Reglas para la futura capa de servicios PHP (no implementadas por esta migración):
-- 1) Validar programa-sede, programa-modalidad y programa-modalidad-grupo vigentes;
--    Coberturas permite configurar grupos ACTUALES y FUTUROS siempre que sus
--    asociaciones sean válidas, no estén canceladas y sean configurables. Un grupo
--    FUTURO no debe exigirse como aplicable en la fecha actual.
-- 2) Actualizar con versión optimista (UPDATE ... WHERE id = ? AND version = ?),
--    incrementar version y escribir el historial en la misma transacción.
-- 3) Rechazar duplicados y conflictos concurrentes. La cantidad 0 es una cobertura
--    explícita y válida; su ausencia no equivale a cero.
-- 4) Registrar motivo para toda alteración de cantidad. El servicio debe rechazar
--    motivo nulo, vacío o compuesto únicamente por espacios. Las importaciones
--    deben validar el archivo completo, bloquear con FOR UPDATE y confirmar
--    atómicamente.
-- 5) Si cambian ciclos de modalidad o configuraciones/rangos de edad, proteger las
--    coberturas existentes y no reinterpretarlas ni trasladarlas automáticamente.
-- 6) Un traslado institucional no modifica esta cobertura: permanece por sedeId.
--    Una etapa posterior resolverá totales institucionales por fecha de alimentación
--    y sincronizará el contexto con PlaneacionSedesInstituciones,
--    PlaneacionProgramaSedes y PlaneacionProgramaInstituciones, sin duplicar ni
--    mover físicamente cantidades. Esta migración no altera esas estructuras ni
--    PlaneacionSedesCambiarInstitucion.php.
--
-- Comprobación posterior sugerida:
--   SHOW CREATE TABLE PlaneacionCoberturas;
--   SHOW CREATE TABLE PlaneacionCoberturasHistorial;
-- Confirmar FK, índices, unicidad y ausencia de ON DELETE CASCADE en historial.
