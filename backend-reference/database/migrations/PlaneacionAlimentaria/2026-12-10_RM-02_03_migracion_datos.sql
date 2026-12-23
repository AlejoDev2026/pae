-- RM-02 DML. Ejecutar tras 02 y solo si 01 no tuvo hallazgos bloqueantes.
-- Conserva datos origen y no crea confirmaciones automáticas.
-- EJECUCIÓN OBLIGATORIA: cliente que aborte el archivo ante el primer error
-- (por ejemplo mysql --abort-source-on-error). No usar modo --force ni clientes
-- que continúen tras fallos; así COMMIT nunca se alcanza después de un error.
-- No reejecutar ordinariamente tras publicar servicios nuevos: solo dentro de
-- una nueva ventana cerrada, tras comparar origen/destino y aprobar el reintento.
USE `accionpo_pae`;
START TRANSACTION;

-- Recupera la única modalidad histórica de cada menú sin modificar sus códigos ni ciclos.
INSERT INTO PlaneacionProgramaMenusModalidades
  (menuId,programaModalidadId,programaId,modalidadId,estado,vigente,origenMigracion,asociadoAt,createdBy,updatedBy,createdAt,updatedAt)
SELECT m.id,m.programaModalidadId,m.programaId,m.modalidadId,
       CASE WHEN m.estado=1 THEN 1 ELSE 0 END,
       CASE WHEN m.estado=1 THEN 1 ELSE NULL END,
       1,m.createdAt,m.createdBy,m.updatedBy,m.createdAt,m.updatedAt
FROM PlaneacionProgramaMenus m
WHERE m.programaModalidadId IS NOT NULL AND m.modalidadId IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM PlaneacionProgramaMenusModalidades x
    WHERE x.menuId=m.id AND x.programaModalidadId=m.programaModalidadId AND x.origenMigracion=1
  );

-- La composición inicial de cada instancia de menú proviene de su plantilla.
INSERT INTO PlaneacionProgramaMenusPreparacionesProductos
  (menuPreparacionId,menuId,productoId,estado,vigente,origenMigracion,agregadoAt,createdBy,updatedBy,createdAt,updatedAt)
SELECT mp.id,mp.menuId,pp.productoId,
       CASE WHEN mp.estado=1 AND mp.vigente=1 THEN 1 ELSE 0 END,
       CASE WHEN mp.estado=1 AND mp.vigente=1 THEN 1 ELSE NULL END,
       1,mp.createdAt,mp.createdBy,mp.updatedBy,mp.createdAt,mp.updatedAt
FROM PlaneacionProgramaMenusPreparaciones mp
INNER JOIN PlaneacionPreparacionesProductos pp ON pp.preparacionId=mp.preparacionId
WHERE NOT EXISTS (
  SELECT 1 FROM PlaneacionProgramaMenusPreparacionesProductos x
  WHERE x.menuPreparacionId=mp.id AND x.productoId=pp.productoId AND x.origenMigracion=1
);

-- Cada gramaje se selecciona desde el menú y su programaModalidadId histórico
-- exactos. La versión de grupo se determina por el intervalo del programa, no
-- por createdAt del gramaje ni por la fecha actual. vigente=0 no se excluye:
-- una configuración futura no cancelada puede ser funcionalmente aplicable.
-- Los casos sin destino, sin grupo o ambiguos quedan exclusivamente en origen.
INSERT INTO PlaneacionProgramaMenusPreparacionesGramajes
  (gramajeOrigenId,menuId,menuPreparacionId,menuPreparacionProductoId,productoId,menuModalidadId,programaModalidadId,programaId,modalidadId,programaModalidadGrupoId,grupoBeneficiarioId,cantidadBrutaPorBeneficiario,createdBy,updatedBy,createdAt,updatedAt)
SELECT g.id,c.menuId,c.menuPreparacionId,c.menuPreparacionProductoId,g.productoId,
       c.menuModalidadId,c.programaModalidadId,g.programaId,g.modalidadId,
       c.programaModalidadGrupoId,g.grupoBeneficiarioId,g.cantidadBrutaPorBeneficiario,
       g.createdBy,g.updatedBy,g.createdAt,g.updatedAt
FROM (
  SELECT g0.id gramajeOrigenId,m.id menuId,mp.id menuPreparacionId,mpp.id menuPreparacionProductoId,
         mm.id menuModalidadId,m.programaModalidadId,MIN(pg.id) programaModalidadGrupoId,
         COUNT(pg.id) totalVersionesGrupo
  FROM PlaneacionProgramaGramajes g0
  INNER JOIN PlaneacionProgramaMenus m
    ON m.programaId=g0.programaId AND m.modalidadId=g0.modalidadId AND m.programaModalidadId IS NOT NULL
  INNER JOIN PlaneacionProgramaMenusModalidades mm
    ON mm.menuId=m.id AND mm.programaModalidadId=m.programaModalidadId AND mm.origenMigracion=1
  INNER JOIN PlaneacionProgramaMenusPreparaciones mp
    ON mp.menuId=m.id AND mp.preparacionId=g0.preparacionId
  INNER JOIN PlaneacionProgramaMenusPreparacionesProductos mpp
    ON mpp.menuPreparacionId=mp.id AND mpp.menuId=m.id AND mpp.productoId=g0.productoId AND mpp.origenMigracion=1
  INNER JOIN PlaneacionProgramas p ON p.id=m.programaId
  LEFT JOIN PlaneacionProgramaModalidadGruposBeneficiarios pg
    ON pg.programaModalidadId=m.programaModalidadId
   AND pg.programaId=g0.programaId AND pg.modalidadId=g0.modalidadId
   AND pg.grupoBeneficiarioId=g0.grupoBeneficiarioId
   AND pg.estado=1 AND pg.cancelada=0 AND pg.cerradoAt IS NULL
   AND p.fechaInicio IS NOT NULL AND p.fechaFin IS NOT NULL
   AND pg.vigenciaDesde<=p.fechaFin AND (pg.vigenciaHasta IS NULL OR pg.vigenciaHasta>=p.fechaInicio)
  GROUP BY g0.id,m.id,mp.id,mpp.id,mm.id,m.programaModalidadId
  HAVING COUNT(pg.id)=1
) c
INNER JOIN PlaneacionProgramaGramajes g ON g.id=c.gramajeOrigenId
WHERE NOT EXISTS (
  SELECT 1 FROM PlaneacionProgramaMenusPreparacionesGramajes x
  WHERE x.gramajeOrigenId=g.id AND x.menuPreparacionId=c.menuPreparacionId
);

-- Deliberadamente no hay INSERT a ...Confirmaciones.
COMMIT;
