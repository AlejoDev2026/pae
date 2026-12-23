-- Bloque 1, entrega técnica 1: menús y ciclos por ciclo vigente programa-modalidad.
ALTER TABLE PlaneacionProgramaModalidadPreparaciones ADD UNIQUE KEY uq_PPMP_id_programaModalidad_preparacion (id,programaModalidadId,preparacionId);
CREATE TABLE IF NOT EXISTS PlaneacionProgramaMenus (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT, programaModalidadId INT UNSIGNED NOT NULL, programaId INT UNSIGNED NOT NULL, modalidadId INT UNSIGNED NOT NULL,
  codigo VARCHAR(50) NOT NULL, nombre VARCHAR(160) NOT NULL, descripcion TEXT NULL, estado TINYINT(1) NOT NULL DEFAULT 1,
  createdBy INT NULL, updatedBy INT NULL, createdAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY(id), UNIQUE KEY uq_PPMenu_codigo(codigo), UNIQUE KEY uq_PPMenu_nombre_contexto(programaModalidadId,nombre), UNIQUE KEY uq_PPMenu_id_contexto(id,programaModalidadId), KEY idx_PPMenu_contexto(programaId,modalidadId,estado),
  CONSTRAINT fk_PPMenu_contexto FOREIGN KEY(programaModalidadId,programaId,modalidadId) REFERENCES PlaneacionProgramaModalidades(id,programaId,modalidadId) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS PlaneacionProgramaMenusPreparaciones (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT, menuId INT UNSIGNED NOT NULL, programaModalidadId INT UNSIGNED NOT NULL, programaModalidadPreparacionId INT UNSIGNED NOT NULL, preparacionId INT UNSIGNED NOT NULL, estado TINYINT(1) NOT NULL DEFAULT 1, vigente TINYINT(1) NULL DEFAULT 1,
  createdBy INT NULL, updatedBy INT NULL, createdAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, desvinculadoAt DATETIME NULL,
  PRIMARY KEY(id), UNIQUE KEY uq_PPMenuPreparacion_vigente(menuId,preparacionId,vigente), KEY idx_PPMenuPreparacion_preparacion(preparacionId),
  CONSTRAINT fk_PPMenuPreparacion_menu FOREIGN KEY(menuId,programaModalidadId) REFERENCES PlaneacionProgramaMenus(id,programaModalidadId) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_PPMenuPreparacion_vinculo FOREIGN KEY(programaModalidadPreparacionId,programaModalidadId,preparacionId) REFERENCES PlaneacionProgramaModalidadPreparaciones(id,programaModalidadId,preparacionId) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_PPMenuPreparacion_preparacion FOREIGN KEY(preparacionId) REFERENCES PlaneacionPreparaciones(id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS PlaneacionProgramaCiclos (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT, programaModalidadId INT UNSIGNED NOT NULL, programaId INT UNSIGNED NOT NULL, modalidadId INT UNSIGNED NOT NULL,
  codigo VARCHAR(50) NOT NULL, nombre VARCHAR(160) NOT NULL, descripcion TEXT NULL, duracion INT UNSIGNED NOT NULL, tipo ENUM('GENERAL','ALTERNATIVO') NOT NULL DEFAULT 'ALTERNATIVO', estado TINYINT(1) NOT NULL DEFAULT 1, generalActivoContexto INT UNSIGNED GENERATED ALWAYS AS (CASE WHEN estado=1 AND tipo='GENERAL' THEN programaModalidadId ELSE NULL END) STORED,
  createdBy INT NULL, updatedBy INT NULL, createdAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY(id), UNIQUE KEY uq_PPCiclo_codigo(codigo), UNIQUE KEY uq_PPCiclo_nombre_contexto(programaModalidadId,nombre), UNIQUE KEY uq_PPCiclo_general_activo(generalActivoContexto), UNIQUE KEY uq_PPCiclo_id_contexto(id,programaModalidadId), KEY idx_PPCiclo_contexto(programaId,modalidadId,estado),
  CONSTRAINT fk_PPCiclo_contexto FOREIGN KEY(programaModalidadId,programaId,modalidadId) REFERENCES PlaneacionProgramaModalidades(id,programaId,modalidadId) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS PlaneacionProgramaCiclosMenus (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT, cicloId INT UNSIGNED NOT NULL, programaModalidadId INT UNSIGNED NOT NULL, posicion INT UNSIGNED NOT NULL, menuId INT UNSIGNED NOT NULL, estado TINYINT(1) NOT NULL DEFAULT 1, vigente TINYINT(1) NULL DEFAULT 1,
  createdBy INT NULL, updatedBy INT NULL, createdAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, updatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, retiradoAt DATETIME NULL,
  PRIMARY KEY(id), UNIQUE KEY uq_PPCiclo_posicion_vigente(cicloId,posicion,vigente), KEY idx_PPCicloMenu_menu(menuId),
  CONSTRAINT fk_PPCicloMenu_ciclo FOREIGN KEY(cicloId,programaModalidadId) REFERENCES PlaneacionProgramaCiclos(id,programaModalidadId) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_PPCicloMenu_menu FOREIGN KEY(menuId,programaModalidadId) REFERENCES PlaneacionProgramaMenus(id,programaModalidadId) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
-- Un ciclo GENERAL activo por contexto. MySQL no admite índice parcial: el servicio bloquea el contexto y valida concurrencia transaccional.
