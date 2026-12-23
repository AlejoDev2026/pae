-- RM-04.01 — Solo lectura. No ejecuta DDL ni DML.
USE `accionpo_pae`;

CREATE TEMPORARY TABLE rm04_programas_objetivo (
  programaId INT UNSIGNED NOT NULL PRIMARY KEY
) ENGINE=MEMORY;

-- REQUERIDO: declarar exclusivamente programas de prueba autorizados.
-- INSERT INTO rm04_programas_objetivo (programaId) VALUES (3), (4);

SELECT DATABASE() AS baseActual, VERSION() AS versionServidor,
       @@foreign_key_checks AS foreignKeyChecks,
       @@check_constraint_checks AS checkConstraintChecks;

SELECT 'Programas objetivo' AS seccion, p.id,p.codigo,p.nombre,p.fechaInicio,p.fechaFin,p.estado
FROM PlaneacionProgramas p INNER JOIN rm04_programas_objetivo o ON o.programaId=p.id
ORDER BY p.id;

SELECT 'Objetivos inexistentes' AS seccion,o.programaId
FROM rm04_programas_objetivo o LEFT JOIN PlaneacionProgramas p ON p.id=o.programaId
WHERE p.id IS NULL;

SELECT TABLE_NAME,ENGINE,TABLE_COLLATION,TABLE_ROWS
FROM information_schema.TABLES
WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN (
  'PlaneacionProgramaInstituciones','PlaneacionProgramaSedes','PlaneacionProgramaModalidades',
  'PlaneacionProgramaModalidadGruposBeneficiarios','PlaneacionProgramaModalidadGrupoRangosEdad',
  'PlaneacionCoberturas','PlaneacionCoberturasHistorial','PlaneacionProgramaGramajes',
  'PlaneacionProgramaModalidadPreparaciones','PlaneacionProgramaMenus','PlaneacionProgramaMenusModalidades',
  'PlaneacionProgramaMenusPreparaciones','PlaneacionProgramaMenusPreparacionesProductos',
  'PlaneacionProgramaMenusPreparacionesGramajes','PlaneacionProgramaMenusPreparacionesConfirmaciones',
  'PlaneacionProgramaCiclos','PlaneacionProgramaCiclosMenus','PlaneacionProgramaCalendarioMenus',
  'PlaneacionRutasDistribucion','PlaneacionRutasDistribucionSedes'
) ORDER BY TABLE_NAME;

SELECT 'coberturas' entidad,COUNT(*) registros FROM PlaneacionCoberturas c INNER JOIN rm04_programas_objetivo o ON o.programaId=c.programaId
UNION ALL SELECT 'historial_coberturas',COUNT(*) FROM PlaneacionCoberturasHistorial c INNER JOIN rm04_programas_objetivo o ON o.programaId=c.programaId
UNION ALL SELECT 'gramajes_programa',COUNT(*) FROM PlaneacionProgramaGramajes g INNER JOIN rm04_programas_objetivo o ON o.programaId=g.programaId
UNION ALL SELECT 'modalidades_programa',COUNT(*) FROM PlaneacionProgramaModalidades m INNER JOIN rm04_programas_objetivo o ON o.programaId=m.programaId
UNION ALL SELECT 'grupos_programa_modalidad',COUNT(*) FROM PlaneacionProgramaModalidadGruposBeneficiarios g INNER JOIN rm04_programas_objetivo o ON o.programaId=g.programaId
UNION ALL SELECT 'preparaciones_programa_modalidad',COUNT(*) FROM PlaneacionProgramaModalidadPreparaciones x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId
UNION ALL SELECT 'menus',COUNT(*) FROM PlaneacionProgramaMenus m INNER JOIN rm04_programas_objetivo o ON o.programaId=m.programaId
UNION ALL SELECT 'ciclos',COUNT(*) FROM PlaneacionProgramaCiclos c INNER JOIN rm04_programas_objetivo o ON o.programaId=c.programaId
UNION ALL SELECT 'sedes_vinculadas',COUNT(*) FROM PlaneacionProgramaSedes s INNER JOIN rm04_programas_objetivo o ON o.programaId=s.programaId
UNION ALL SELECT 'instituciones_vinculadas',COUNT(*) FROM PlaneacionProgramaInstituciones i INNER JOIN rm04_programas_objetivo o ON o.programaId=i.programaId;

-- Dependencias no contempladas: debe devolver cero filas antes de limpiar.
SELECT k.TABLE_NAME tablaHija,k.CONSTRAINT_NAME,k.REFERENCED_TABLE_NAME tablaPadre
FROM information_schema.KEY_COLUMN_USAGE k
WHERE k.CONSTRAINT_SCHEMA='accionpo_pae'
  AND k.REFERENCED_TABLE_NAME IN ('PlaneacionProgramaSedes','PlaneacionProgramaModalidades',
    'PlaneacionProgramaModalidadGruposBeneficiarios','PlaneacionProgramaMenus',
    'PlaneacionProgramaMenusPreparaciones','PlaneacionProgramaCiclos')
  -- Una relación entre cualquiera de las 20 tablas de limpieza es interna y
  -- se resuelve por el orden explícito de RM-04.02; solo se reportan hijas externas.
  AND k.TABLE_NAME NOT IN ('PlaneacionCoberturas','PlaneacionCoberturasHistorial','PlaneacionProgramaCalendarioMenus',
    'PlaneacionProgramaMenusPreparacionesConfirmaciones','PlaneacionProgramaMenusPreparacionesGramajes',
    'PlaneacionProgramaMenusPreparacionesProductos','PlaneacionProgramaCiclosMenus','PlaneacionProgramaMenusPreparaciones',
    'PlaneacionProgramaMenusModalidades','PlaneacionProgramaCiclos','PlaneacionProgramaMenus','PlaneacionProgramaGramajes',
    'PlaneacionProgramaModalidadPreparaciones','PlaneacionProgramaModalidadGrupoRangosEdad',
    'PlaneacionProgramaModalidadGruposBeneficiarios','PlaneacionProgramaModalidades','PlaneacionRutasDistribucionSedes',
    'PlaneacionRutasDistribucion','PlaneacionProgramaSedes','PlaneacionProgramaInstituciones')
ORDER BY k.REFERENCED_TABLE_NAME,k.TABLE_NAME,k.CONSTRAINT_NAME;

SELECT 'No ejecute 02 si no se declararon objetivos, hay programas inexistentes o dependencias externas no revisadas.' AS advertencia;

-- Motores: todos deben ser InnoDB para que RM-04.02 sea una transacción real.
SELECT TABLE_NAME,ENGINE,TABLE_COLLATION,
       CASE WHEN ENGINE='InnoDB' THEN 'OK' ELSE 'BLOQUEA_LIMPIEZA' END estadoMotor
FROM information_schema.TABLES
WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN (
 'PlaneacionCoberturas','PlaneacionCoberturasHistorial','PlaneacionProgramaCalendarioMenus','PlaneacionProgramaMenusPreparacionesConfirmaciones','PlaneacionProgramaMenusPreparacionesGramajes','PlaneacionProgramaMenusPreparacionesProductos','PlaneacionProgramaCiclosMenus','PlaneacionProgramaMenusPreparaciones','PlaneacionProgramaMenusModalidades','PlaneacionProgramaCiclos','PlaneacionProgramaMenus','PlaneacionProgramaGramajes','PlaneacionProgramaModalidadPreparaciones','PlaneacionProgramaModalidadGrupoRangosEdad','PlaneacionProgramaModalidadGruposBeneficiarios','PlaneacionProgramaModalidades','PlaneacionRutasDistribucionSedes','PlaneacionRutasDistribucion','PlaneacionProgramaSedes','PlaneacionProgramaInstituciones')
ORDER BY TABLE_NAME;

-- Conteo completo de todas las tablas que RM-04.02 toca, delimitado al objetivo.
SELECT 'confirmaciones_menu' entidad,COUNT(*) total FROM PlaneacionProgramaMenusPreparacionesConfirmaciones x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId
UNION ALL SELECT 'gramajes_menu',COUNT(*) FROM PlaneacionProgramaMenusPreparacionesGramajes x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId
UNION ALL SELECT 'productos_preparacion_menu',COUNT(*) FROM PlaneacionProgramaMenusPreparacionesProductos x INNER JOIN PlaneacionProgramaMenusPreparaciones mp ON mp.id=x.menuPreparacionId INNER JOIN PlaneacionProgramaMenus m ON m.id=mp.menuId INNER JOIN rm04_programas_objetivo o ON o.programaId=m.programaId
UNION ALL SELECT 'ciclos_menus',COUNT(*) FROM PlaneacionProgramaCiclosMenus x INNER JOIN PlaneacionProgramaCiclos c ON c.id=x.cicloId INNER JOIN rm04_programas_objetivo o ON o.programaId=c.programaId
UNION ALL SELECT 'preparaciones_menu',COUNT(*) FROM PlaneacionProgramaMenusPreparaciones x INNER JOIN PlaneacionProgramaMenus m ON m.id=x.menuId INNER JOIN rm04_programas_objetivo o ON o.programaId=m.programaId
UNION ALL SELECT 'modalidades_menu',COUNT(*) FROM PlaneacionProgramaMenusModalidades x INNER JOIN PlaneacionProgramaMenus m ON m.id=x.menuId INNER JOIN rm04_programas_objetivo o ON o.programaId=m.programaId
UNION ALL SELECT 'menus',COUNT(*) FROM PlaneacionProgramaMenus x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId
UNION ALL SELECT 'ciclos',COUNT(*) FROM PlaneacionProgramaCiclos x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId
UNION ALL SELECT 'coberturas',COUNT(*) FROM PlaneacionCoberturas x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId
UNION ALL SELECT 'historial_coberturas',COUNT(*) FROM PlaneacionCoberturasHistorial x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId
UNION ALL SELECT 'gramajes_programa',COUNT(*) FROM PlaneacionProgramaGramajes x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId
UNION ALL SELECT 'preparaciones_programa_modalidad',COUNT(*) FROM PlaneacionProgramaModalidadPreparaciones x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId
UNION ALL SELECT 'rangos_grupos',COUNT(*) FROM PlaneacionProgramaModalidadGrupoRangosEdad x INNER JOIN PlaneacionProgramaModalidadGruposBeneficiarios g ON g.id=x.programaModalidadGrupoId INNER JOIN rm04_programas_objetivo o ON o.programaId=g.programaId
UNION ALL SELECT 'grupos_programa_modalidad',COUNT(*) FROM PlaneacionProgramaModalidadGruposBeneficiarios x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId
UNION ALL SELECT 'modalidades_programa',COUNT(*) FROM PlaneacionProgramaModalidades x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId
UNION ALL SELECT 'sedes_vinculadas',COUNT(*) FROM PlaneacionProgramaSedes x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId
UNION ALL SELECT 'instituciones_vinculadas',COUNT(*) FROM PlaneacionProgramaInstituciones x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId
;

SET @rm04_sql_calendario := IF(EXISTS(SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaCalendarioMenus'),
  'SELECT ''calendario'' entidad,COUNT(*) total FROM PlaneacionProgramaCalendarioMenus c INNER JOIN rm04_programas_objetivo o ON o.programaId=c.programaId',
  'SELECT ''calendario_no_instalado'' entidad,0 total');
PREPARE rm04_stmt_calendario FROM @rm04_sql_calendario; EXECUTE rm04_stmt_calendario; DEALLOCATE PREPARE rm04_stmt_calendario;
SET @rm04_sql_rutas := IF(EXISTS(SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionRutasDistribucion') AND EXISTS(SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionRutasDistribucionSedes'),
  'SELECT ''rutas'' entidad,COUNT(*) total FROM PlaneacionRutasDistribucion r INNER JOIN rm04_programas_objetivo o ON o.programaId=r.programaId UNION ALL SELECT ''rutas_sedes'',COUNT(*) FROM PlaneacionRutasDistribucionSedes r INNER JOIN rm04_programas_objetivo o ON o.programaId=r.programaId',
  'SELECT ''rutas_no_instaladas'' entidad,0 total UNION ALL SELECT ''rutas_sedes_no_instaladas'',0');
PREPARE rm04_stmt_rutas FROM @rm04_sql_rutas; EXECUTE rm04_stmt_rutas; DEALLOCATE PREPARE rm04_stmt_rutas;

-- Contratos físicos que el DDL requiere: tipo, orden de índice y FK compuesta.
SELECT c.TABLE_NAME,c.COLUMN_NAME,c.COLUMN_TYPE,c.IS_NULLABLE
FROM information_schema.COLUMNS c WHERE c.TABLE_SCHEMA='accionpo_pae'
  AND ((c.TABLE_NAME='PlaneacionProgramaSedes' AND c.COLUMN_NAME IN ('id','programaId','sedeId'))
    OR (c.TABLE_NAME='PlaneacionProgramaModalidades' AND c.COLUMN_NAME IN ('id','programaId','modalidadId'))
    OR (c.TABLE_NAME='PlaneacionProgramaModalidadGruposBeneficiarios' AND c.COLUMN_NAME IN ('id','programaModalidadId','programaId','modalidadId','grupoBeneficiarioId')))
ORDER BY c.TABLE_NAME,c.ORDINAL_POSITION;
SELECT TABLE_NAME,INDEX_NAME,NON_UNIQUE,GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX SEPARATOR ',') columnas
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA='accionpo_pae'
 AND (TABLE_NAME='PlaneacionProgramaSedes' AND INDEX_NAME='uq_PlaneacionProgramaSedes_id_programa_sede'
   OR TABLE_NAME='PlaneacionProgramaModalidades' AND INDEX_NAME='uq_PlaneacionProgramaModalidades_id_programa_modalidad'
   OR TABLE_NAME='PlaneacionProgramaModalidadGruposBeneficiarios' AND INDEX_NAME='uq_PPModalidadGrupo_id_contexto_completo')
GROUP BY TABLE_NAME,INDEX_NAME,NON_UNIQUE;
SELECT TABLE_NAME,CONSTRAINT_NAME,GROUP_CONCAT(COLUMN_NAME ORDER BY ORDINAL_POSITION SEPARATOR ',') columnas,REFERENCED_TABLE_NAME
FROM information_schema.KEY_COLUMN_USAGE WHERE CONSTRAINT_SCHEMA='accionpo_pae'
 AND TABLE_NAME IN ('PlaneacionProgramaSedes','PlaneacionProgramaModalidades','PlaneacionProgramaModalidadGruposBeneficiarios','PlaneacionCoberturas','PlaneacionCoberturasHistorial') AND REFERENCED_TABLE_NAME IS NOT NULL
GROUP BY TABLE_NAME,CONSTRAINT_NAME,REFERENCED_TABLE_NAME ORDER BY TABLE_NAME,CONSTRAINT_NAME;

-- 03 exige ambas tablas de cobertura vacías globalmente; los registros de otros
-- programas se conservan y bloquean el DDL hasta una decisión explícita.
SELECT 'coberturas_otros_programas' entidad,COUNT(*) total FROM PlaneacionCoberturas c LEFT JOIN rm04_programas_objetivo o ON o.programaId=c.programaId WHERE o.programaId IS NULL
UNION ALL SELECT 'historial_otros_programas',COUNT(*) FROM PlaneacionCoberturasHistorial h LEFT JOIN rm04_programas_objetivo o ON o.programaId=h.programaId WHERE o.programaId IS NULL;
