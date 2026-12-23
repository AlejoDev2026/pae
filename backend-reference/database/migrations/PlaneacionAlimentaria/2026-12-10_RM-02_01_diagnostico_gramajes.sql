-- RM-02.01 diagnóstico consolidado, SOLO LECTURA.
-- phpMyAdmin: ejecutar únicamente sobre la base indicada en cada identificador.
-- Para una copia aislada, sustituir TODAS las apariciones de `accionpo_pae` por
-- el nombre exacto de la base de pruebas antes de ejecutar. No usa USE.
START TRANSACTION READ ONLY;

WITH base AS (
  SELECT g.id gramajeOrigenId,g.programaId,g.modalidadId,g.preparacionId,g.productoId,g.grupoBeneficiarioId,
         g.cantidadBrutaPorBeneficiario,g.createdAt gramajeCreatedAt,
         m.id menuId,m.codigo menuCodigo,m.nombre menuNombre,m.programaModalidadId,m.estado menuEstado,
         mp.id menuPreparacionId,mp.estado menuPreparacionEstado,mp.vigente menuPreparacionVigente,
         pp.id preparacionProductoId,p.fechaInicio programaFechaInicio,p.fechaFin programaFechaFin
  FROM `accionpo_pae`.PlaneacionProgramaGramajes g
  LEFT JOIN `accionpo_pae`.PlaneacionProgramaMenus m
    ON m.programaId=g.programaId AND m.modalidadId=g.modalidadId AND m.programaModalidadId IS NOT NULL
  LEFT JOIN `accionpo_pae`.PlaneacionProgramaMenusPreparaciones mp
    ON mp.menuId=m.id AND mp.preparacionId=g.preparacionId
  LEFT JOIN `accionpo_pae`.PlaneacionPreparacionesProductos pp
    ON pp.preparacionId=g.preparacionId AND pp.productoId=g.productoId
  LEFT JOIN `accionpo_pae`.PlaneacionProgramas p ON p.id=m.programaId
), grupos AS (
  SELECT b.gramajeOrigenId,b.menuId,b.menuPreparacionId,
         COUNT(pg.id) totalVersionesGrupo,
         MIN(pg.id) programaModalidadGrupoId,
         GROUP_CONCAT(pg.id ORDER BY pg.vigenciaDesde,pg.id) versionesGrupoIds,
         MAX(pg.vigente=0) tieneConfiguracionFutura
  FROM base b
  LEFT JOIN `accionpo_pae`.PlaneacionProgramaModalidadGruposBeneficiarios pg
    ON pg.programaModalidadId=b.programaModalidadId
   AND pg.programaId=b.programaId AND pg.modalidadId=b.modalidadId
   AND pg.grupoBeneficiarioId=b.grupoBeneficiarioId
   AND pg.estado=1 AND pg.cancelada=0 AND pg.cerradoAt IS NULL
   -- El intervalo se decide contra el período funcional del programa; no contra
   -- auditoría, fecha actual ni la versión más reciente.
   AND b.programaFechaInicio IS NOT NULL AND b.programaFechaFin IS NOT NULL
   AND pg.vigenciaDesde <= b.programaFechaFin
   AND (pg.vigenciaHasta IS NULL OR pg.vigenciaHasta >= b.programaFechaInicio)
  GROUP BY b.gramajeOrigenId,b.menuId,b.menuPreparacionId
), diagnostico AS (
  SELECT b.*,g.totalVersionesGrupo,g.programaModalidadGrupoId,g.versionesGrupoIds,g.tieneConfiguracionFutura,
    CASE
      WHEN b.menuId IS NULL THEN 'HISTORICO_SIN_MENU_CONTEXTO'
      WHEN b.menuPreparacionId IS NULL THEN 'HISTORICO_SIN_PREPARACION_MENU'
      WHEN b.preparacionProductoId IS NULL THEN 'HISTORICO_PRODUCTO_FUERA_PLANTILLA'
      WHEN g.totalVersionesGrupo=0 THEN 'SIN_GRUPO_APLICABLE'
      WHEN g.totalVersionesGrupo>1 THEN 'GRUPO_AMBIGUO'
      WHEN b.menuEstado=1 AND b.menuPreparacionEstado=1 AND b.menuPreparacionVigente=1 THEN 'MIGRABLE_ACTIVO'
      ELSE 'MIGRABLE_HISTORICO'
    END clasificacion
  FROM base b LEFT JOIN grupos g ON g.gramajeOrigenId=b.gramajeOrigenId AND g.menuId <=> b.menuId AND g.menuPreparacionId <=> b.menuPreparacionId
)
SELECT * FROM diagnostico ORDER BY gramajeOrigenId,menuId,menuPreparacionId;

-- Resumen requerido para autorización. Los ocho casos 26..33 deben aparecer
-- aquí con una clasificación explícita; no se crean asociaciones artificiales.
WITH base AS (
  SELECT g.id gramajeOrigenId,g.programaId,g.modalidadId,g.preparacionId,g.productoId,g.grupoBeneficiarioId,
         m.id menuId,m.programaModalidadId,mp.id menuPreparacionId,pp.id preparacionProductoId,
         m.estado menuEstado,mp.estado menuPreparacionEstado,mp.vigente menuPreparacionVigente,
         p.fechaInicio,p.fechaFin
  FROM `accionpo_pae`.PlaneacionProgramaGramajes g
  LEFT JOIN `accionpo_pae`.PlaneacionProgramaMenus m ON m.programaId=g.programaId AND m.modalidadId=g.modalidadId AND m.programaModalidadId IS NOT NULL
  LEFT JOIN `accionpo_pae`.PlaneacionProgramaMenusPreparaciones mp ON mp.menuId=m.id AND mp.preparacionId=g.preparacionId
  LEFT JOIN `accionpo_pae`.PlaneacionPreparacionesProductos pp ON pp.preparacionId=g.preparacionId AND pp.productoId=g.productoId
  LEFT JOIN `accionpo_pae`.PlaneacionProgramas p ON p.id=m.programaId
), grupos AS (
  SELECT b.gramajeOrigenId,b.menuId,b.menuPreparacionId,COUNT(pg.id) total
  FROM base b LEFT JOIN `accionpo_pae`.PlaneacionProgramaModalidadGruposBeneficiarios pg
    ON pg.programaModalidadId=b.programaModalidadId AND pg.programaId=b.programaId AND pg.modalidadId=b.modalidadId
   AND pg.grupoBeneficiarioId=b.grupoBeneficiarioId AND pg.estado=1 AND pg.cancelada=0 AND pg.cerradoAt IS NULL
   AND b.fechaInicio IS NOT NULL AND b.fechaFin IS NOT NULL AND pg.vigenciaDesde<=b.fechaFin AND (pg.vigenciaHasta IS NULL OR pg.vigenciaHasta>=b.fechaInicio)
  GROUP BY b.gramajeOrigenId,b.menuId,b.menuPreparacionId
), d AS (
  SELECT CASE WHEN b.menuId IS NULL THEN 'HISTORICO_SIN_MENU_CONTEXTO'
              WHEN b.menuPreparacionId IS NULL THEN 'HISTORICO_SIN_PREPARACION_MENU'
              WHEN b.preparacionProductoId IS NULL THEN 'HISTORICO_PRODUCTO_FUERA_PLANTILLA'
              WHEN g.total=0 THEN 'SIN_GRUPO_APLICABLE'
              WHEN g.total>1 THEN 'GRUPO_AMBIGUO'
              WHEN b.menuEstado=1 AND b.menuPreparacionEstado=1 AND b.menuPreparacionVigente=1 THEN 'MIGRABLE_ACTIVO'
              ELSE 'MIGRABLE_HISTORICO' END clasificacion
  FROM base b LEFT JOIN grupos g ON g.gramajeOrigenId=b.gramajeOrigenId AND g.menuId <=> b.menuId AND g.menuPreparacionId <=> b.menuPreparacionId
)
SELECT clasificacion,COUNT(*) total FROM d GROUP BY clasificacion ORDER BY clasificacion;

-- Colisiones de llave destino previstas: debe devolver cero filas.
WITH candidatos AS (
  SELECT g.id gramajeOrigenId,m.id menuId,mp.id menuPreparacionId,g.productoId,g.grupoBeneficiarioId,MIN(pg.id) programaModalidadGrupoId,COUNT(pg.id) totalGrupos
  FROM `accionpo_pae`.PlaneacionProgramaGramajes g
  INNER JOIN `accionpo_pae`.PlaneacionProgramaMenus m ON m.programaId=g.programaId AND m.modalidadId=g.modalidadId AND m.programaModalidadId IS NOT NULL
  INNER JOIN `accionpo_pae`.PlaneacionProgramaMenusPreparaciones mp ON mp.menuId=m.id AND mp.preparacionId=g.preparacionId
  INNER JOIN `accionpo_pae`.PlaneacionProgramas p ON p.id=m.programaId
  INNER JOIN `accionpo_pae`.PlaneacionProgramaModalidadGruposBeneficiarios pg ON pg.programaModalidadId=m.programaModalidadId AND pg.programaId=g.programaId AND pg.modalidadId=g.modalidadId AND pg.grupoBeneficiarioId=g.grupoBeneficiarioId AND pg.estado=1 AND pg.cancelada=0 AND pg.cerradoAt IS NULL AND pg.vigenciaDesde<=p.fechaFin AND (pg.vigenciaHasta IS NULL OR pg.vigenciaHasta>=p.fechaInicio)
  GROUP BY g.id,m.id,mp.id,g.productoId,g.grupoBeneficiarioId
  HAVING COUNT(pg.id)=1
)
SELECT menuId,menuPreparacionId,productoId,programaModalidadGrupoId,COUNT(*) totalOrigenes,GROUP_CONCAT(gramajeOrigenId) gramajesOrigen
FROM candidatos GROUP BY menuId,menuPreparacionId,productoId,programaModalidadGrupoId HAVING COUNT(*)>1;

COMMIT;
