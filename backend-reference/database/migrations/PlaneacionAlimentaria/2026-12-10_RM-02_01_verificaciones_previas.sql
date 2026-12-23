-- RM-02. No modifica datos ni estructura. Ejecutar primero en accionpo_pae.
USE `accionpo_pae`;

-- Ejecutar desde una sesión de solo lectura. Este archivo no contiene DDL ni DML.
START TRANSACTION READ ONLY;

SELECT VERSION() AS versionServidor, @@version_comment AS comentarioServidor,
       @@sql_mode AS sqlMode, @@foreign_key_checks AS foreignKeyChecks;

-- Existencia y definición real de las tablas involucradas. Deben revisarse antes
-- de asumir los nombres de restricciones usados por el script DDL.
SELECT t.TABLE_NAME, t.ENGINE, t.TABLE_COLLATION, t.TABLE_ROWS
FROM information_schema.TABLES t
WHERE t.TABLE_SCHEMA=DATABASE()
  AND t.TABLE_NAME IN (
    'PlaneacionPreparaciones','PlaneacionPreparacionesProductos',
    'PlaneacionProgramaMenus','PlaneacionProgramaMenusPreparaciones',
    'PlaneacionProgramaGramajes','PlaneacionProgramaModalidadPreparaciones',
    'PlaneacionProgramaModalidades','PlaneacionProgramaModalidadGruposBeneficiarios',
    'PlaneacionProgramaCiclos','PlaneacionProgramaCiclosMenus',
    'PlaneacionProductosUnidadesGramaje',
    'PlaneacionProgramaMenusModalidades','PlaneacionProgramaMenusPreparacionesProductos',
    'PlaneacionProgramaMenusPreparacionesGramajes','PlaneacionProgramaMenusPreparacionesConfirmaciones'
  )
ORDER BY t.TABLE_NAME;

SELECT c.TABLE_NAME,c.ORDINAL_POSITION,c.COLUMN_NAME,c.COLUMN_TYPE,c.IS_NULLABLE,c.COLUMN_DEFAULT,c.EXTRA
FROM information_schema.COLUMNS c
WHERE c.TABLE_SCHEMA=DATABASE()
  AND c.TABLE_NAME IN ('PlaneacionProgramaMenus','PlaneacionProgramaMenusPreparaciones','PlaneacionProgramaGramajes',
                       'PlaneacionProgramaModalidadPreparaciones','PlaneacionProgramaModalidades',
                       'PlaneacionProgramaModalidadGruposBeneficiarios','PlaneacionProgramaCiclosMenus')
ORDER BY c.TABLE_NAME,c.ORDINAL_POSITION;

-- Conteos funcionales: entregar el resultado completo, incluso si es cero.
SELECT 'PlaneacionPreparaciones' entidad,COUNT(*) total FROM PlaneacionPreparaciones
UNION ALL SELECT 'PlaneacionPreparacionesProductos',COUNT(*) FROM PlaneacionPreparacionesProductos
UNION ALL SELECT 'PlaneacionProgramaMenus',COUNT(*) FROM PlaneacionProgramaMenus
UNION ALL SELECT 'PlaneacionProgramaMenusPreparaciones',COUNT(*) FROM PlaneacionProgramaMenusPreparaciones
UNION ALL SELECT 'PlaneacionProgramaGramajes',COUNT(*) FROM PlaneacionProgramaGramajes
UNION ALL SELECT 'PlaneacionProgramaModalidadPreparaciones',COUNT(*) FROM PlaneacionProgramaModalidadPreparaciones
UNION ALL SELECT 'PlaneacionProgramaModalidades',COUNT(*) FROM PlaneacionProgramaModalidades
UNION ALL SELECT 'PlaneacionProgramaModalidadGruposBeneficiarios',COUNT(*) FROM PlaneacionProgramaModalidadGruposBeneficiarios
UNION ALL SELECT 'PlaneacionProgramaCiclos',COUNT(*) FROM PlaneacionProgramaCiclos
UNION ALL SELECT 'PlaneacionProgramaCiclosMenus',COUNT(*) FROM PlaneacionProgramaCiclosMenus
UNION ALL SELECT 'PlaneacionProductosUnidadesGramaje',COUNT(*) FROM PlaneacionProductosUnidadesGramaje;

-- Distribución que preserva la semántica actual: NULL no equivale a cero.
SELECT COUNT(*) totalGramajes,
       SUM(cantidadBrutaPorBeneficiario IS NULL) gramajesNulos,
       SUM(cantidadBrutaPorBeneficiario = 0) gramajesCero,
       SUM(cantidadBrutaPorBeneficiario > 0) gramajesPositivos,
       SUM(cantidadBrutaPorBeneficiario < 0) gramajesNegativos
FROM PlaneacionProgramaGramajes;

-- Estados/vigencias que requerirán normalización de representación en las
-- tablas nuevas, sin cambiar ni inventar fechas en las tablas origen.
SELECT 'menus_estado_invalido' tipo,id FROM PlaneacionProgramaMenus WHERE estado NOT IN (0,1)
UNION ALL SELECT 'menu_preparacion_estado_invalido',id FROM PlaneacionProgramaMenusPreparaciones WHERE estado NOT IN (0,1)
UNION ALL SELECT 'menu_preparacion_vigencia_parcial',id FROM PlaneacionProgramaMenusPreparaciones
  WHERE (estado=1 AND (vigente IS NULL OR vigente<>1)) OR (estado=0 AND vigente=1);

-- Productos usados por gramajes sin unidad global activa: el nuevo FK debe
-- bloquearlos; no se les asigna unidad durante RM-02.
SELECT DISTINCT g.productoId
FROM PlaneacionProgramaGramajes g
LEFT JOIN PlaneacionProductosUnidadesGramaje pug ON pug.productoId=g.productoId
LEFT JOIN PlaneacionUnidadesMedida um ON um.id=pug.unidadMedidaId
WHERE pug.productoId IS NULL OR um.estado<>1;

-- Debe devolver cero filas. Si devuelve filas, NO ejecutar el DDL: no se puede
-- cambiar la unicidad de nombre sin una decisión funcional explícita.
SELECT programaId, nombre, COUNT(*) AS totalMenus, GROUP_CONCAT(id ORDER BY id) AS menuIds
FROM PlaneacionProgramaMenus
GROUP BY programaId, nombre
HAVING COUNT(*) > 1;

-- Inventario real de FKs e índices que el DDL posterior debe preservar/reemplazar.
SELECT k.TABLE_NAME, k.CONSTRAINT_NAME, GROUP_CONCAT(k.COLUMN_NAME ORDER BY k.ORDINAL_POSITION) AS columnas,
       k.REFERENCED_TABLE_NAME, GROUP_CONCAT(k.REFERENCED_COLUMN_NAME ORDER BY k.ORDINAL_POSITION) AS columnasReferenciadas
FROM information_schema.KEY_COLUMN_USAGE k
WHERE k.CONSTRAINT_SCHEMA = DATABASE()
  AND k.TABLE_NAME IN ('PlaneacionProgramaMenus','PlaneacionProgramaMenusPreparaciones','PlaneacionProgramaCiclosMenus',
                       'PlaneacionProgramaModalidadGruposBeneficiarios')
  AND k.REFERENCED_TABLE_NAME IS NOT NULL
GROUP BY k.TABLE_NAME, k.CONSTRAINT_NAME, k.REFERENCED_TABLE_NAME
ORDER BY k.TABLE_NAME, k.CONSTRAINT_NAME;

SELECT TABLE_NAME, INDEX_NAME, NON_UNIQUE, GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX) AS columnas
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME IN ('PlaneacionProgramaMenus','PlaneacionProgramaMenusPreparaciones','PlaneacionProgramaGramajes',
                     'PlaneacionProgramaModalidadGruposBeneficiarios')
GROUP BY TABLE_NAME, INDEX_NAME, NON_UNIQUE
ORDER BY TABLE_NAME, INDEX_NAME;

-- Todo gramaje y toda relación de menú deben conservar referencias válidas.
SELECT 'gramaje_sin_preparacion_producto' AS verificacion, g.id
FROM PlaneacionProgramaGramajes g
LEFT JOIN PlaneacionPreparacionesProductos pp ON pp.preparacionId=g.preparacionId AND pp.productoId=g.productoId
WHERE pp.id IS NULL
UNION ALL
SELECT 'menu_preparacion_sin_menu', mp.id
FROM PlaneacionProgramaMenusPreparaciones mp
LEFT JOIN PlaneacionProgramaMenus m ON m.id=mp.menuId
WHERE m.id IS NULL;

-- No usar createdAt del gramaje como fecha funcional. La clasificación completa
-- se entrega en 2026-12-10_RM-02_01_diagnostico_gramajes.sql y toma el contexto
-- histórico exacto del menú + el intervalo funcional del programa.

-- Referencias de ciclos: son de solo lectura en RM-02 y deben seguir íntegras.
SELECT cm.id AS cicloMenuId, cm.cicloId, cm.menuId
FROM PlaneacionProgramaCiclosMenus cm
LEFT JOIN PlaneacionProgramaCiclos c ON c.id=cm.cicloId
LEFT JOIN PlaneacionProgramaMenus m ON m.id=cm.menuId
WHERE c.id IS NULL OR m.id IS NULL;

-- Huérfanos funcionales que pueden existir aun cuando no haya FK o ésta haya
-- sido creada después de los datos.
SELECT 'menu_preparacion_sin_plantilla' tipo,mp.id registroId
FROM PlaneacionProgramaMenusPreparaciones mp
LEFT JOIN PlaneacionPreparaciones p ON p.id=mp.preparacionId
WHERE p.id IS NULL
UNION ALL
SELECT 'modalidad_preparacion_sin_plantilla',v.id
FROM PlaneacionProgramaModalidadPreparaciones v
LEFT JOIN PlaneacionPreparaciones p ON p.id=v.preparacionId
WHERE p.id IS NULL
UNION ALL
SELECT 'preparacion_producto_sin_producto',pp.id
FROM PlaneacionPreparacionesProductos pp
LEFT JOIN ProductosCatalogo p ON p.id=pp.productoId
WHERE p.id IS NULL;


-- Dependencias directas, incluidas las que no pertenecen a Planeación. Revisar
-- especialmente cualquier FK cuya tabla hija no sea una de las tablas RM-02.
SELECT k.TABLE_NAME tablaDependiente,k.CONSTRAINT_NAME,
       GROUP_CONCAT(k.COLUMN_NAME ORDER BY k.ORDINAL_POSITION) columnas,
       k.REFERENCED_TABLE_NAME tablaReferenciada
FROM information_schema.KEY_COLUMN_USAGE k
WHERE k.CONSTRAINT_SCHEMA=DATABASE()
  AND k.REFERENCED_TABLE_NAME IN ('PlaneacionProgramaMenus','PlaneacionProgramaMenusPreparaciones',
                                  'PlaneacionProgramaGramajes','PlaneacionProgramaModalidadPreparaciones')
GROUP BY k.TABLE_NAME,k.CONSTRAINT_NAME,k.REFERENCED_TABLE_NAME
ORDER BY k.REFERENCED_TABLE_NAME,k.TABLE_NAME;

COMMIT;
