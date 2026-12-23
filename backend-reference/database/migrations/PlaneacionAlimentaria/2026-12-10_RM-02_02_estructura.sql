-- RM-02 DDL. Ejecutar únicamente después de que 01 no reporte inconsistencias.
-- No contiene DML y no elimina tablas, columnas ni registros.
USE `accionpo_pae`;

-- Baseline esperado: migración 2026-12-09_PlaneacionProgramaMenusCiclos.sql.
-- NO se eliminan FKs ni los índices históricos: Ciclos puede depender de
-- (id,programaModalidadId). Las FKs compuestas existentes aceptan el contexto
-- NULL de un registro nuevo y siguen protegiendo el contexto histórico completo.
ALTER TABLE PlaneacionProgramaMenus
  MODIFY programaModalidadId INT UNSIGNED NULL,
  MODIFY modalidadId INT UNSIGNED NULL,
  ADD UNIQUE KEY uq_PPMenu_nombre_programa (programaId,nombre),
  ADD UNIQUE KEY uq_PPMenu_id_programa (id,programaId),
  ADD KEY idx_PPMenu_programa_estado (programaId,estado),
  ADD CONSTRAINT chk_PPMenu_contexto_historico_completo CHECK (
    (programaModalidadId IS NULL AND modalidadId IS NULL) OR
    (programaModalidadId IS NOT NULL AND modalidadId IS NOT NULL)
  );

ALTER TABLE PlaneacionProgramaMenusPreparaciones
  MODIFY programaModalidadId INT UNSIGNED NULL,
  MODIFY programaModalidadPreparacionId INT UNSIGNED NULL,
  ADD UNIQUE KEY uq_PPMenuPreparacion_id_menu (id,menuId),
  ADD KEY idx_PPMenuPreparacion_menu_estado (menuId,estado),
  ADD CONSTRAINT chk_PPMenuPreparacion_contexto_historico_completo CHECK (
    (programaModalidadId IS NULL AND programaModalidadPreparacionId IS NULL) OR
    (programaModalidadId IS NOT NULL AND programaModalidadPreparacionId IS NOT NULL)
  );

-- La FK simple asegura la relación operativa nueva; las FKs compuestas originales
-- permanecen y verifican cualquier contexto histórico informado.
ALTER TABLE PlaneacionProgramaMenusPreparaciones
  ADD CONSTRAINT fk_PPMenuPreparacion_menu_directo
    FOREIGN KEY (menuId) REFERENCES PlaneacionProgramaMenus(id) ON DELETE RESTRICT ON UPDATE RESTRICT;

-- Amplía la llave histórica de grupos para que un gramaje pueda comprobar
-- también el grupo exacto de la versión, no solo su contexto de modalidad.
ALTER TABLE PlaneacionProgramaModalidadGruposBeneficiarios
  ADD UNIQUE KEY uq_PPModalidadGrupo_id_contexto_completo
    (id,programaModalidadId,programaId,modalidadId,grupoBeneficiarioId);

CREATE TABLE PlaneacionProgramaMenusModalidades (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  menuId INT UNSIGNED NOT NULL,
  programaModalidadId INT UNSIGNED NOT NULL,
  programaId INT UNSIGNED NOT NULL,
  modalidadId INT UNSIGNED NOT NULL,
  estado TINYINT(1) NOT NULL DEFAULT 1,
  vigente TINYINT(1) NULL DEFAULT 1,
  origenMigracion TINYINT(1) NOT NULL DEFAULT 0,
  asociadoAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  desvinculadoAt DATETIME NULL,
  createdBy INT NULL, updatedBy INT NULL,
  createdAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_PPMenuModalidad_vigente (menuId,programaModalidadId,vigente),
  UNIQUE KEY uq_PPMenuModalidad_id_contexto (id,menuId,programaModalidadId,programaId,modalidadId),
  KEY idx_PPMenuModalidad_programa_modalidad_estado (programaId,modalidadId,estado),
  CONSTRAINT chk_PPMenuModalidad_vigencia CHECK (
    (estado=1 AND vigente IS NOT NULL AND vigente=1 AND desvinculadoAt IS NULL) OR
    (estado=0 AND vigente IS NULL AND (desvinculadoAt IS NOT NULL OR origenMigracion=1))
  ),
  CONSTRAINT fk_PPMenuModalidad_menu_programa FOREIGN KEY (menuId,programaId)
    REFERENCES PlaneacionProgramaMenus(id,programaId) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_PPMenuModalidad_contexto FOREIGN KEY (programaModalidadId,programaId,modalidadId)
    REFERENCES PlaneacionProgramaModalidades(id,programaId,modalidadId) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE PlaneacionProgramaMenusPreparacionesProductos (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  menuPreparacionId INT UNSIGNED NOT NULL,
  menuId INT UNSIGNED NOT NULL,
  productoId INT NOT NULL,
  estado TINYINT(1) NOT NULL DEFAULT 1,
  vigente TINYINT(1) NULL DEFAULT 1,
  origenMigracion TINYINT(1) NOT NULL DEFAULT 0,
  agregadoAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  retiradoAt DATETIME NULL,
  createdBy INT NULL, updatedBy INT NULL,
  createdAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_PPMenuPrepProducto_vigente (menuPreparacionId,productoId,vigente),
  UNIQUE KEY uq_PPMenuPrepProducto_id_contexto (id,menuPreparacionId,menuId,productoId),
  KEY idx_PPMenuPrepProducto_menu_producto (menuId,productoId),
  CONSTRAINT chk_PPMenuPrepProducto_vigencia CHECK (
    (estado=1 AND vigente IS NOT NULL AND vigente=1 AND retiradoAt IS NULL) OR
    (estado=0 AND vigente IS NULL AND (retiradoAt IS NOT NULL OR origenMigracion=1))
  ),
  CONSTRAINT fk_PPMenuPrepProducto_preparacion_menu FOREIGN KEY (menuPreparacionId,menuId)
    REFERENCES PlaneacionProgramaMenusPreparaciones(id,menuId) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_PPMenuPrepProducto_producto FOREIGN KEY (productoId)
    REFERENCES ProductosCatalogo(id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE PlaneacionProgramaMenusPreparacionesGramajes (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  gramajeOrigenId INT UNSIGNED NULL,
  menuId INT UNSIGNED NOT NULL,
  menuPreparacionId INT UNSIGNED NOT NULL,
  menuPreparacionProductoId INT UNSIGNED NOT NULL,
  productoId INT NOT NULL,
  menuModalidadId INT UNSIGNED NOT NULL,
  programaModalidadId INT UNSIGNED NOT NULL,
  programaId INT UNSIGNED NOT NULL,
  modalidadId INT UNSIGNED NOT NULL,
  programaModalidadGrupoId INT UNSIGNED NOT NULL,
  grupoBeneficiarioId INT UNSIGNED NOT NULL,
  cantidadBrutaPorBeneficiario DECIMAL(20,9) NULL DEFAULT NULL,
  createdBy INT NULL, updatedBy INT NULL,
  createdAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_PPMenuPrepGramaje_contexto (menuPreparacionProductoId,menuModalidadId,programaModalidadGrupoId),
  UNIQUE KEY uq_PPMenuPrepGramaje_origen_menuPreparacion (gramajeOrigenId,menuPreparacionId),
  KEY idx_PPMenuPrepGramaje_menu_modalidad (menuId,modalidadId),
  KEY idx_PPMenuPrepGramaje_producto_grupo (productoId,grupoBeneficiarioId),
  CONSTRAINT chk_PPMenuPrepGramaje_cantidad CHECK (
    cantidadBrutaPorBeneficiario IS NULL OR cantidadBrutaPorBeneficiario >= 0
  ),
  CONSTRAINT fk_PPMenuPrepGramaje_producto_contexto FOREIGN KEY (menuPreparacionProductoId,menuPreparacionId,menuId,productoId)
    REFERENCES PlaneacionProgramaMenusPreparacionesProductos(id,menuPreparacionId,menuId,productoId) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_PPMenuPrepGramaje_modalidad_contexto FOREIGN KEY (menuModalidadId,menuId,programaModalidadId,programaId,modalidadId)
    REFERENCES PlaneacionProgramaMenusModalidades(id,menuId,programaModalidadId,programaId,modalidadId) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_PPMenuPrepGramaje_grupo_contexto FOREIGN KEY (programaModalidadGrupoId,programaModalidadId,programaId,modalidadId,grupoBeneficiarioId)
    REFERENCES PlaneacionProgramaModalidadGruposBeneficiarios(id,programaModalidadId,programaId,modalidadId,grupoBeneficiarioId) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_PPMenuPrepGramaje_unidad FOREIGN KEY (productoId)
    REFERENCES PlaneacionProductosUnidadesGramaje(productoId) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_PPMenuPrepGramaje_origen FOREIGN KEY (gramajeOrigenId)
    REFERENCES PlaneacionProgramaGramajes(id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE PlaneacionProgramaMenusPreparacionesConfirmaciones (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  menuId INT UNSIGNED NOT NULL,
  menuPreparacionId INT UNSIGNED NOT NULL,
  menuModalidadId INT UNSIGNED NOT NULL,
  programaModalidadId INT UNSIGNED NOT NULL,
  programaId INT UNSIGNED NOT NULL,
  modalidadId INT UNSIGNED NOT NULL,
  estado TINYINT(1) NOT NULL DEFAULT 1,
  vigente TINYINT(1) NULL DEFAULT 1,
  confirmadaAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  confirmadaBy INT NULL,
  observacion VARCHAR(500) NULL,
  anuladaAt DATETIME NULL, anuladaBy INT NULL,
  motivoAnulacion VARCHAR(500) NULL,
  configuracionHash CHAR(64) NOT NULL,
  -- Instantánea serializada de ingredientes, grupos efectivos y gramajes.
  -- LONGTEXT evita depender de la variante JSON del servidor MySQL/MariaDB.
  configuracionConfirmada LONGTEXT NOT NULL,
  createdAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_PPMenuPrepConfirmacion_vigente (menuPreparacionId,menuModalidadId,vigente),
  KEY idx_PPMenuPrepConfirmacion_menu (menuId,estado),
  CONSTRAINT chk_PPMenuPrepConfirmacion_vigencia CHECK (
    (estado=1 AND vigente IS NOT NULL AND vigente=1 AND anuladaAt IS NULL AND motivoAnulacion IS NULL) OR
    (estado=0 AND vigente IS NULL AND anuladaAt IS NOT NULL)
  ),
  CONSTRAINT fk_PPMenuPrepConfirmacion_preparacion FOREIGN KEY (menuPreparacionId,menuId)
    REFERENCES PlaneacionProgramaMenusPreparaciones(id,menuId) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_PPMenuPrepConfirmacion_modalidad FOREIGN KEY (menuModalidadId,menuId,programaModalidadId,programaId,modalidadId)
    REFERENCES PlaneacionProgramaMenusModalidades(id,menuId,programaModalidadId,programaId,modalidadId) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
