-- Etapa 5.1 - Propuesta de estructura para grupos de beneficiarios.
-- Migración aditiva. No modifica tablas, datos, servicios ni interfaces existentes.
-- NO EJECUTAR hasta validar las decisiones de negocio documentadas al final.
--
-- Modelo:
-- 1. PlaneacionGruposBeneficiarios es el catálogo maestro reutilizable.
-- 2. PlaneacionProgramaModalidadGruposBeneficiarios es una configuración versionada
--    de un grupo en el ciclo exacto programa-modalidad.
-- 3. PlaneacionProgramaModalidadGrupoRangosEdad guarda uno o varios intervalos de
--    edad de esa configuración. Esto permite rangos no consecutivos sin alterar
--    configuraciones históricas.
--
-- Las vigencias efectivas se diferencian de createdAt/updatedAt: las primeras
-- describen desde cuándo aplica una clasificación; las segundas son auditoría.
-- El programa fuente es PlaneacionProgramas.fechaInicio/fechaFin. Las fechas de
-- esta configuración no pueden quedar fuera de dicho período.

CREATE TABLE IF NOT EXISTS `PlaneacionGruposBeneficiarios` (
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
  UNIQUE KEY `uq_PlaneacionGruposBeneficiarios_codigo` (`codigo`),
  KEY `idx_PlaneacionGruposBeneficiarios_estado_nombre` (`estado`, `nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Una fila es una versión de configuración, no solo una relación.
-- Al modificar rangos, retirar un grupo o volver a habilitarlo, se cierra el ciclo
-- actual (estado = 0, vigente = NULL) y se crea una nueva fila. Las futuras
-- coberturas, gramajes, minutas y programaciones deberán referenciar este id.
CREATE TABLE IF NOT EXISTS `PlaneacionProgramaModalidadGruposBeneficiarios` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `programaModalidadId` INT UNSIGNED NOT NULL,
  `programaId` INT UNSIGNED NOT NULL,
  `modalidadId` INT UNSIGNED NOT NULL,
  `grupoBeneficiarioId` INT UNSIGNED NOT NULL,
  -- Instantánea funcional: cambios posteriores del catálogo no reinterpretan historia.
  `grupoCodigo` VARCHAR(40) NOT NULL,
  `grupoNombre` VARCHAR(160) NOT NULL,
  -- Debe estar entre PlaneacionProgramas.fechaInicio y fechaFin, inclusive.
  `vigenciaDesde` DATE NOT NULL,
  `vigenciaHasta` DATE NULL DEFAULT NULL,
  -- Instantánea derivada de PlaneacionProgramas.fechaInicio; no es editable por grupo.
  `fechaReferenciaEdad` DATE NOT NULL,
  `estado` TINYINT(1) NOT NULL DEFAULT 1,
  -- 1 vigente hoy; 0 programada para futuro; NULL versión cerrada/histórica.
  `vigente` TINYINT(1) NULL DEFAULT 1,
  `configuradoAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `cerradoAt` DATETIME NULL DEFAULT NULL,
  `createdBy` INT NULL,
  `updatedBy` INT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionProgramaModalidadGrupos_activa`
    (`programaModalidadId`, `grupoBeneficiarioId`, `vigente`),
  UNIQUE KEY `uq_PlaneacionProgramaModalidadGrupos_id_contexto`
    (`id`, `programaModalidadId`, `programaId`, `modalidadId`),
  KEY `idx_PlaneacionProgramaModalidadGrupos_programa_modalidad_estado`
    (`programaId`, `modalidadId`, `estado`),
  -- Soporta la consulta idempotente de activación de versiones programadas.
  KEY `idx_PlaneacionProgramaModalidadGrupos_activacion`
    (`vigente`, `vigenciaDesde`),
  KEY `idx_PlaneacionProgramaModalidadGrupos_grupo_estado`
    (`grupoBeneficiarioId`, `estado`),
  CONSTRAINT `fk_PlaneacionProgramaModalidadGrupos_ciclo_modalidad`
    FOREIGN KEY (`programaModalidadId`, `programaId`, `modalidadId`)
    REFERENCES `PlaneacionProgramaModalidades` (`id`, `programaId`, `modalidadId`),
  CONSTRAINT `fk_PlaneacionProgramaModalidadGrupos_grupo`
    FOREIGN KEY (`grupoBeneficiarioId`)
    REFERENCES `PlaneacionGruposBeneficiarios` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Los rangos pertenecen a una versión concreta de la configuración. No se usa
-- una edad global en el catálogo maestro; cada fila permite un intervalo inclusivo.
-- La ausencia de filas queda permitida deliberadamente hasta definir si todos los
-- grupos deben tener rango etario obligatorio.
CREATE TABLE IF NOT EXISTS `PlaneacionProgramaModalidadGrupoRangosEdad` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `programaModalidadGrupoId` INT UNSIGNED NOT NULL,
  `edadMinima` SMALLINT UNSIGNED NOT NULL,
  `edadMaxima` SMALLINT UNSIGNED NOT NULL,
  `createdBy` INT NULL,
  `updatedBy` INT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionProgramaModalidadGrupoRangos_intervalo`
    (`programaModalidadGrupoId`, `edadMinima`, `edadMaxima`),
  KEY `idx_PlaneacionProgramaModalidadGrupoRangos_grupo`
    (`programaModalidadGrupoId`),
  CONSTRAINT `fk_PlaneacionProgramaModalidadGrupoRangos_configuracion`
    FOREIGN KEY (`programaModalidadGrupoId`)
    REFERENCES `PlaneacionProgramaModalidadGruposBeneficiarios` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Reglas para implementar posteriormente en servicios transaccionales:
-- 1) Crear configuración exige programa, modalidad maestra y ciclo
--    PlaneacionProgramaModalidades activos y vigentes, además de grupo maestro activo.
-- 2) Al crear una versión, vigenciaDesde y vigenciaHasta deben pertenecer al período
--    inclusivo PlaneacionProgramas.fechaInicio/fechaFin. fechaReferenciaEdad se
--    copia de PlaneacionProgramas.fechaInicio y no se recibe como valor libre.
-- 3) edadMinima y edadMaxima son inclusivas y debe cumplirse edadMinima <= edadMaxima.
--    No se usan CHECK como integridad crítica por compatibilidad con MySQL anterior
--    a 8.0.16; el backend debe validar tipo, límite técnico inicial 0..120 y orden
--    del intervalo. El límite se centralizará como configuración técnica del servicio
--    al implementarlo; cambiarlo no modifica ni reinterpreta registros históricos.
-- 4) Todo intervalo nuevo debe validarse dentro de transacción contra los rangos de
--    su mismo programaModalidadGrupoId: no se permiten rangos superpuestos en una
--    configuración, y toda configuración estado=1 deberá tener al menos un rango
--    antes de activarse. Un índice MySQL no puede imponer esas reglas entre filas.
-- 5) El modelo no identifica todavía una clasificación diferente de la edad. Por
--    tanto, mientras esta estructura sea la única clasificación, el servicio deberá
--    impedir superposiciones entre grupos distintos del mismo programaModalidadId
--    cuando sus períodos de vigencia efectiva coincidan. Si en el futuro existen
--    clasificaciones no etarias, se deberá incorporar un atributo explícito antes
--    de permitir coexistencias que hoy resultarían ambiguas.
-- 6) vigenciaDesde/vigenciaHasta son fechas funcionales; configuradoAt/cerradoAt
--    son auditoría. vigente=1 identifica una versión operativa actual; vigente=0
--    una sola versión programada por grupo para el futuro; vigente=NULL es historia.
--    El índice único permite una actual y una programada para cada grupo/modalidad,
--    pero no dos actuales ni dos programadas contradictorias.
-- 7) Para programar un cambio: insertar versión estado=1, vigente=0 y vigenciaDesde
--    futura dentro del programa. En la fecha efectiva, una transacción cierra la
--    actual (estado=0, vigente=NULL, cerradoAt) y activa la programada (vigente=1).
--    La vigenciaHasta de la anterior se fija al día anterior de la nueva, siempre
--    dentro del programa. No se actualizan rangos históricos.
--    Las combinaciones válidas son: (estado=1, vigente=1, cerradoAt=NULL) actual;
--    (estado=1, vigente=0, cerradoAt=NULL) programada; y
--    (estado=0, vigente=NULL, cerradoAt NOT NULL) histórica. El backend debe
--    rechazar cualquier combinación distinta y vigenciaHasta < vigenciaDesde.
-- 8) Una modificación de rango, grupo, vigencia o fecha de referencia no actualiza filas históricas:
--    cierra la configuración vigente y crea otra con sus rangos nuevos.
-- 9) Si una configuración tiene coberturas, gramajes, minutas o programaciones,
--    no se edita ni elimina: se versiona. Las tablas futuras referenciarán
--    programaModalidadGrupoId y podrán usar grupoCodigo/grupoNombre como instantánea
--    de lectura histórica. El catálogo maestro solo podrá renombrarse si no cambia
--    su significado funcional; de lo contrario se crea otro grupo maestro.
-- 10) Cerrar un ciclo programa-modalidad con configuraciones de grupos vigentes debe
--    bloquearse hasta cerrarlas de forma controlada. Si hay coberturas, gramajes o
--    programaciones dependientes, el cierre no elimina nada y requiere fecha de
--    vigenciaHasta compatible o una decisión administrativa explícita.
-- 11) La activación automática no pertenece a esta migración. Requiere un proceso
--    PHP programado por cron en cPanel, al menos diario, que busque versiones
--    vigente=0 con vigenciaDesde <= CURDATE(). Por cada una debe abrir transacción,
--    bloquear versión futura y actual con FOR UPDATE, revalidar programa/modalidad,
--    rangos y fechas, cerrar la actual, activar la futura y confirmar. Si el proceso
--    se repite, no debe alterar filas ya activadas; ante fallo hace rollback, registra
--    el error y permite reintento seguro. También deberá cerrar versiones actuales
--    cuya vigenciaHasta haya vencido sin una sustitución programada.
-- 12) PlaneacionProgramas.fechaInicio es la fuente de fechaReferenciaEdad. Cambiar
--    fechaInicio o fechaFin de un programa con configuraciones de grupos utilizadas
--    debe bloquearse, o gestionarse mediante un procedimiento controlado que conserve
--    las instantáneas y no invalide coberturas, gramajes, minutas ni programaciones.
