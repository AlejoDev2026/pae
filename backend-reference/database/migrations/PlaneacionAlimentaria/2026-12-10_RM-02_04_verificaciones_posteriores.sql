-- RM-02. Solo lectura. Ejecutar después de 03 antes de publicar servicios nuevos.
USE `accionpo_pae`;

-- Todo menú histórico con contexto debe tener una asociación de modalidad vigente.
SELECT m.id AS menuId, m.codigo, m.nombre
FROM PlaneacionProgramaMenus m
LEFT JOIN PlaneacionProgramaMenusModalidades mm
  ON mm.menuId=m.id AND mm.programaModalidadId=m.programaModalidadId AND mm.estado=1 AND mm.vigente=1
WHERE m.programaModalidadId IS NOT NULL AND mm.id IS NULL;

-- Comparación de ingredientes activos de plantilla contra la primera copia migrada.
SELECT mp.id AS menuPreparacionId, mp.menuId, mp.preparacionId,
       COUNT(DISTINCT pp.productoId) AS productosPlantilla,
       COUNT(DISTINCT mpp.productoId) AS productosCopiados
FROM PlaneacionProgramaMenusPreparaciones mp
LEFT JOIN PlaneacionPreparacionesProductos pp ON pp.preparacionId=mp.preparacionId
LEFT JOIN PlaneacionProgramaMenusPreparacionesProductos mpp
  ON mpp.menuPreparacionId=mp.id AND mpp.estado=1 AND mpp.vigente=1
GROUP BY mp.id,mp.menuId,mp.preparacionId
HAVING productosPlantilla <> productosCopiados;

-- Solo los candidatos inequívocos tienen réplica obligatoria. Los demás se
-- conservan exclusivamente en origen y se reportan por clasificación RM-02.01.
WITH esperados AS (
  SELECT g.id gramajeOrigenId,mp.id menuPreparacionId
  FROM PlaneacionProgramaGramajes g
  INNER JOIN PlaneacionProgramaMenus m ON m.programaId=g.programaId AND m.modalidadId=g.modalidadId AND m.programaModalidadId IS NOT NULL
  INNER JOIN PlaneacionProgramaMenusModalidades mm ON mm.menuId=m.id AND mm.programaModalidadId=m.programaModalidadId AND mm.origenMigracion=1
  INNER JOIN PlaneacionProgramaMenusPreparaciones mp ON mp.menuId=m.id AND mp.preparacionId=g.preparacionId
  INNER JOIN PlaneacionProgramaMenusPreparacionesProductos mpp ON mpp.menuPreparacionId=mp.id AND mpp.productoId=g.productoId AND mpp.origenMigracion=1
  INNER JOIN PlaneacionProgramas p ON p.id=m.programaId
  INNER JOIN PlaneacionProgramaModalidadGruposBeneficiarios pg ON pg.programaModalidadId=m.programaModalidadId AND pg.programaId=g.programaId AND pg.modalidadId=g.modalidadId AND pg.grupoBeneficiarioId=g.grupoBeneficiarioId AND pg.estado=1 AND pg.cancelada=0 AND pg.cerradoAt IS NULL AND pg.vigenciaDesde<=p.fechaFin AND (pg.vigenciaHasta IS NULL OR pg.vigenciaHasta>=p.fechaInicio)
  GROUP BY g.id,mp.id
  HAVING COUNT(pg.id)=1
)
SELECT e.gramajeOrigenId,e.menuPreparacionId
FROM esperados e LEFT JOIN PlaneacionProgramaMenusPreparacionesGramajes ng
  ON ng.gramajeOrigenId=e.gramajeOrigenId AND ng.menuPreparacionId=e.menuPreparacionId
WHERE ng.id IS NULL;

SELECT g.id gramajeOrigenId,'CONSERVADO_SOLO_ORIGEN' clasificacion
FROM PlaneacionProgramaGramajes g
WHERE NOT EXISTS (
  SELECT 1 FROM PlaneacionProgramaMenusPreparacionesGramajes ng WHERE ng.gramajeOrigenId=g.id
);

SELECT ng.gramajeOrigenId,ng.menuPreparacionId,ng.cantidadBrutaPorBeneficiario valorDestino,
       g.cantidadBrutaPorBeneficiario valorOrigen
FROM PlaneacionProgramaMenusPreparacionesGramajes ng
INNER JOIN PlaneacionProgramaGramajes g ON g.id=ng.gramajeOrigenId
WHERE NOT (ng.cantidadBrutaPorBeneficiario <=> g.cantidadBrutaPorBeneficiario);

SELECT SUM(cantidadBrutaPorBeneficiario IS NULL) nulosOrigen,
       SUM(cantidadBrutaPorBeneficiario=0) cerosOrigen,
       SUM(cantidadBrutaPorBeneficiario>0) positivosOrigen
FROM PlaneacionProgramaGramajes;
SELECT SUM(cantidadBrutaPorBeneficiario IS NULL) nulosDestino,
       SUM(cantidadBrutaPorBeneficiario=0) cerosDestino,
       SUM(cantidadBrutaPorBeneficiario>0) positivosDestino
FROM PlaneacionProgramaMenusPreparacionesGramajes;

-- Integridad histórica y coherencia de las nuevas tablas.
SELECT 'modalidad_menu_incoherente' tipo,id FROM PlaneacionProgramaMenusModalidades
WHERE NOT ((estado=1 AND vigente IS NOT NULL AND vigente=1 AND desvinculadoAt IS NULL)
        OR (estado=0 AND vigente IS NULL AND (desvinculadoAt IS NOT NULL OR origenMigracion=1)))
UNION ALL
SELECT 'ingrediente_menu_incoherente',id FROM PlaneacionProgramaMenusPreparacionesProductos
WHERE NOT ((estado=1 AND vigente IS NOT NULL AND vigente=1 AND retiradoAt IS NULL)
        OR (estado=0 AND vigente IS NULL AND (retiradoAt IS NOT NULL OR origenMigracion=1)));

-- Debe ser cero: RM-02 no confirma configuraciones automáticamente.
SELECT COUNT(*) AS confirmacionesMigradasAutomaticamente
FROM PlaneacionProgramaMenusPreparacionesConfirmaciones;

-- Los ciclos permanecen sin alteración y sus claves históricas siguen resolviendo.
SELECT cm.id AS cicloMenuId
FROM PlaneacionProgramaCiclosMenus cm
LEFT JOIN PlaneacionProgramaMenus m ON m.id=cm.menuId
LEFT JOIN PlaneacionProgramaCiclos c ON c.id=cm.cicloId
WHERE m.id IS NULL OR c.id IS NULL;
