-- Etapa 6.3 - Catálogos alimentarios generales de Planeación Alimentaria.
-- Migración aditiva. No modifica ProductosCatalogo, GruposProducto,
-- CategoriasProducto, EmbalajeCatalogo ni tablas de Inventarios/Despachos.
--
-- PREVIO A LA EJECUCIÓN MANUAL:
-- 1) Confirmar con SHOW CREATE TABLE que las cuatro tablas nuevas no existan o
--    que coincidan exactamente con esta migración. CREATE TABLE IF NOT EXISTS
--    no adapta estructuras incompatibles ya existentes.
-- 2) Confirmar que GruposProducto.id y ProductosCatalogo.id son INT con signo,
--    InnoDB y utf8mb4, como se verificó en producción.
-- 3) Ejecutar después de las migraciones base de Planeación Alimentaria.
--
-- Los CHECK no se usan como integridad crítica para conservar compatibilidad
-- con instalaciones MySQL/MariaDB que no los apliquen de forma uniforme.
-- Los servicios PHP futuros validarán factores positivos, fechas, unidades base,
-- no solapamiento de vigencias, cancelaciones y concurrencia transaccional.

CREATE TABLE IF NOT EXISTS `PlaneacionUnidadesMedida` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `codigo` VARCHAR(20) NOT NULL,
  `nombre` VARCHAR(100) NOT NULL,
  `simbolo` VARCHAR(20) NOT NULL,
  `dimension` ENUM('MASA', 'VOLUMEN', 'CANTIDAD') NOT NULL,
  -- Factor respecto a la unidad base de su dimensión: G, ML o UND.
  `factorBase` DECIMAL(20,9) NOT NULL,
  -- 1 identifica la única base por dimensión; NULL identifica las demás.
  -- NULL permite el índice único sin limitar la cantidad de unidades no base.
  `esUnidadBase` TINYINT(1) NULL DEFAULT NULL,
  `estado` TINYINT(1) NOT NULL DEFAULT 1,
  `createdBy` INT NULL,
  `updatedBy` INT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionUnidadesMedida_codigo` (`codigo`),
  UNIQUE KEY `uq_PlaneacionUnidadesMedida_dimension_base` (`dimension`, `esUnidadBase`),
  KEY `idx_PlaneacionUnidadesMedida_dimension_estado` (`dimension`, `estado`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `PlaneacionIngredientes` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `codigo` VARCHAR(40) NOT NULL,
  `nombre` VARCHAR(180) NOT NULL,
  -- Valor calculado por el servicio para detectar duplicados exactos sin impedir
  -- ingredientes semánticamente distintos con nombres parecidos.
  `nombreNormalizado` VARCHAR(180) NOT NULL,
  -- FK legacy: GruposProducto.id es INT con signo.
  `grupoProductoId` INT NOT NULL,
  `unidadBaseId` INT UNSIGNED NOT NULL,
  `descripcion` TEXT NULL,
  `estado` TINYINT(1) NOT NULL DEFAULT 1,
  `createdBy` INT NULL,
  `updatedBy` INT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionIngredientes_codigo` (`codigo`),
  UNIQUE KEY `uq_PlaneacionIngredientes_grupo_nombre_unidad` (`grupoProductoId`, `nombreNormalizado`, `unidadBaseId`),
  KEY `idx_PlaneacionIngredientes_grupo_estado` (`grupoProductoId`, `estado`),
  KEY `idx_PlaneacionIngredientes_unidad_estado` (`unidadBaseId`, `estado`),
  CONSTRAINT `fk_PlaneacionIngredientes_grupoProducto`
    FOREIGN KEY (`grupoProductoId`) REFERENCES `GruposProducto` (`id`),
  CONSTRAINT `fk_PlaneacionIngredientes_unidadBase`
    FOREIGN KEY (`unidadBaseId`) REFERENCES `PlaneacionUnidadesMedida` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `PlaneacionPresentaciones` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `codigo` VARCHAR(40) NOT NULL,
  `nombre` VARCHAR(160) NOT NULL,
  `nombreNormalizado` VARCHAR(160) NOT NULL,
  -- Contenido físico expresado en unidadMedidaId; no es uni/caja ni paca.
  `cantidadContenido` DECIMAL(20,9) NOT NULL,
  `unidadMedidaId` INT UNSIGNED NOT NULL,
  `estado` TINYINT(1) NOT NULL DEFAULT 1,
  `createdBy` INT NULL,
  `updatedBy` INT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionPresentaciones_codigo` (`codigo`),
  UNIQUE KEY `uq_PlaneacionPresentaciones_contenido_nombre` (`cantidadContenido`, `unidadMedidaId`, `nombreNormalizado`),
  KEY `idx_PlaneacionPresentaciones_unidad_estado` (`unidadMedidaId`, `estado`),
  CONSTRAINT `fk_PlaneacionPresentaciones_unidad`
    FOREIGN KEY (`unidadMedidaId`) REFERENCES `PlaneacionUnidadesMedida` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `PlaneacionIngredientesEquivalencias` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `ingredienteId` INT UNSIGNED NOT NULL,
  `presentacionId` INT UNSIGNED NOT NULL,
  -- FK legacy: ProductosCatalogo.id es INT con signo.
  `productoId` INT NOT NULL,
  `unidadSalidaId` INT UNSIGNED NOT NULL,
  `tipoCantidadSalida` ENUM('ENTERA', 'DECIMAL') NOT NULL,
  -- Unidades de salida comercial representadas por una presentación.
  `cantidadSalidaPorPresentacion` DECIMAL(20,9) NOT NULL DEFAULT 1.000000000,
  -- Solo para casos no derivables por unidades/contenido. Representa unidades
  -- base del ingrediente entregadas por UNA unidad de salida comercial.
  `factorEspecialBase` DECIMAL(20,9) NULL DEFAULT NULL,
  `justificacionFactor` VARCHAR(500) NULL DEFAULT NULL,
  -- Versiones preservadas para una misma combinación ingrediente-producto.
  `version` INT UNSIGNED NOT NULL DEFAULT 1,
  -- estado=1 conserva una versión funcional; cancelada diferencia la anulación
  -- de una versión futura de una versión histórica finalizada por fechas.
  `estado` TINYINT(1) NOT NULL DEFAULT 1,
  `cancelada` TINYINT(1) NOT NULL DEFAULT 0,
  `vigenciaDesde` DATE NOT NULL,
  `vigenciaHasta` DATE NULL DEFAULT NULL,
  `canceladaAt` DATETIME NULL DEFAULT NULL,
  `createdBy` INT NULL,
  `updatedBy` INT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  -- No se crea unicidad por vigenciaDesde: una versión cancelada puede ser
  -- reemplazada por otra con la misma fecha de inicio.
  UNIQUE KEY `uq_PlaneacionIngredientesEquivalencias_version` (`ingredienteId`, `productoId`, `version`),
  KEY `idx_PlaneacionIngredientesEquivalencias_vigencias` (`ingredienteId`, `productoId`, `cancelada`, `vigenciaDesde`, `vigenciaHasta`),
  KEY `idx_PlaneacionIngredientesEquivalencias_producto_estado` (`productoId`, `estado`, `cancelada`),
  KEY `idx_PlaneacionIngredientesEquivalencias_presentacion` (`presentacionId`),
  CONSTRAINT `fk_PlaneacionIngredientesEquivalencias_ingrediente`
    FOREIGN KEY (`ingredienteId`) REFERENCES `PlaneacionIngredientes` (`id`),
  CONSTRAINT `fk_PlaneacionIngredientesEquivalencias_presentacion`
    FOREIGN KEY (`presentacionId`) REFERENCES `PlaneacionPresentaciones` (`id`),
  CONSTRAINT `fk_PlaneacionIngredientesEquivalencias_producto`
    FOREIGN KEY (`productoId`) REFERENCES `ProductosCatalogo` (`id`),
  CONSTRAINT `fk_PlaneacionIngredientesEquivalencias_unidadSalida`
    FOREIGN KEY (`unidadSalidaId`) REFERENCES `PlaneacionUnidadesMedida` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Carga inicial idempotente: inserta únicamente códigos ausentes y nunca actualiza
-- una unidad existente. Si una unidad base incompatible ya existe, la restricción
-- única debe detener la ejecución para revisión, no corregir datos silenciosamente.
INSERT INTO `PlaneacionUnidadesMedida`
  (`codigo`, `nombre`, `simbolo`, `dimension`, `factorBase`, `esUnidadBase`, `estado`)
SELECT 'MG', 'Miligramo', 'mg', 'MASA', 0.001000000, NULL, 1
WHERE NOT EXISTS (SELECT 1 FROM `PlaneacionUnidadesMedida` WHERE `codigo` = 'MG');

INSERT INTO `PlaneacionUnidadesMedida`
  (`codigo`, `nombre`, `simbolo`, `dimension`, `factorBase`, `esUnidadBase`, `estado`)
SELECT 'G', 'Gramo', 'g', 'MASA', 1.000000000, 1, 1
WHERE NOT EXISTS (SELECT 1 FROM `PlaneacionUnidadesMedida` WHERE `codigo` = 'G');

INSERT INTO `PlaneacionUnidadesMedida`
  (`codigo`, `nombre`, `simbolo`, `dimension`, `factorBase`, `esUnidadBase`, `estado`)
SELECT 'KG', 'Kilogramo', 'kg', 'MASA', 1000.000000000, NULL, 1
WHERE NOT EXISTS (SELECT 1 FROM `PlaneacionUnidadesMedida` WHERE `codigo` = 'KG');

INSERT INTO `PlaneacionUnidadesMedida`
  (`codigo`, `nombre`, `simbolo`, `dimension`, `factorBase`, `esUnidadBase`, `estado`)
SELECT 'ML', 'Mililitro', 'ml', 'VOLUMEN', 1.000000000, 1, 1
WHERE NOT EXISTS (SELECT 1 FROM `PlaneacionUnidadesMedida` WHERE `codigo` = 'ML');

INSERT INTO `PlaneacionUnidadesMedida`
  (`codigo`, `nombre`, `simbolo`, `dimension`, `factorBase`, `esUnidadBase`, `estado`)
SELECT 'CC', 'Centímetro cúbico', 'cc', 'VOLUMEN', 1.000000000, NULL, 1
WHERE NOT EXISTS (SELECT 1 FROM `PlaneacionUnidadesMedida` WHERE `codigo` = 'CC');

INSERT INTO `PlaneacionUnidadesMedida`
  (`codigo`, `nombre`, `simbolo`, `dimension`, `factorBase`, `esUnidadBase`, `estado`)
SELECT 'L', 'Litro', 'L', 'VOLUMEN', 1000.000000000, NULL, 1
WHERE NOT EXISTS (SELECT 1 FROM `PlaneacionUnidadesMedida` WHERE `codigo` = 'L');

INSERT INTO `PlaneacionUnidadesMedida`
  (`codigo`, `nombre`, `simbolo`, `dimension`, `factorBase`, `esUnidadBase`, `estado`)
SELECT 'UND', 'Unidad', 'und', 'CANTIDAD', 1.000000000, 1, 1
WHERE NOT EXISTS (SELECT 1 FROM `PlaneacionUnidadesMedida` WHERE `codigo` = 'UND');

-- Reglas posteriores para servicios PHP, no implementadas en esta migración:
-- 1) factorBase, cantidadContenido y cantidadSalidaPorPresentacion deben ser > 0.
-- 2) Debe existir exactamente una unidad base por dimensión y esta debe tener factor 1.
-- 3) No se deben solapar períodos no cancelados del mismo ingrediente-producto.
-- 4) Las versiones futuras se resuelven por fecha; no se usa CRON ni campo vigente.
-- 5) Las operaciones de crear, versionar o cancelar equivalencias deben usar
--    transacción y SELECT ... FOR UPDATE con bloqueo determinista de ingrediente,
--    producto y equivalencias existentes.
-- 6) Una cancelación futura puede reutilizar su fecha de inicio en una nueva versión.
-- 7) No modificar campos cuantitativos usados; crear un registro o versión nueva.
-- 8) Validar unidadSalidaId y tipoCantidadSalida contra la configuración operativa
--    del producto comercial antes de consolidar para Inventarios o Despachos.
