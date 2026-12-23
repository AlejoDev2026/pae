-- RM-04.05 — Solo lectura. Ejecutar inmediatamente después de 04.
USE `accionpo_pae`;
CREATE TEMPORARY TABLE rm04_programas_objetivo (programaId INT UNSIGNED NOT NULL PRIMARY KEY) ENGINE=MEMORY;
-- Opcional para comprobar la limpieza ya autorizada:
-- INSERT INTO rm04_programas_objetivo (programaId) VALUES (3), (4);

SELECT TABLE_NAME,ENGINE,TABLE_COLLATION
FROM information_schema.TABLES
WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN ('PlaneacionJornadasAlimentarias','PlaneacionProgramaSedesJornadasModalidades','PlaneacionProgramaSedeJornadaModalidadGrupos')
ORDER BY TABLE_NAME;

SELECT TABLE_NAME,INDEX_NAME,NON_UNIQUE,GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX SEPARATOR ', ') columnas
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN ('PlaneacionJornadasAlimentarias','PlaneacionProgramaSedesJornadasModalidades','PlaneacionProgramaSedeJornadaModalidadGrupos','PlaneacionCoberturas','PlaneacionCoberturasHistorial')
GROUP BY TABLE_NAME,INDEX_NAME,NON_UNIQUE ORDER BY TABLE_NAME,INDEX_NAME;

SELECT k.TABLE_NAME,k.CONSTRAINT_NAME,GROUP_CONCAT(k.COLUMN_NAME ORDER BY k.ORDINAL_POSITION SEPARATOR ', ') columnas,k.REFERENCED_TABLE_NAME
FROM information_schema.KEY_COLUMN_USAGE k
WHERE k.CONSTRAINT_SCHEMA='accionpo_pae' AND k.TABLE_NAME IN ('PlaneacionProgramaSedesJornadasModalidades','PlaneacionProgramaSedeJornadaModalidadGrupos','PlaneacionCoberturas','PlaneacionCoberturasHistorial') AND k.REFERENCED_TABLE_NAME IS NOT NULL
GROUP BY k.TABLE_NAME,k.CONSTRAINT_NAME,k.REFERENCED_TABLE_NAME ORDER BY k.TABLE_NAME,k.CONSTRAINT_NAME;

SELECT codigo,nombre,estado FROM PlaneacionJornadasAlimentarias WHERE codigo IN ('AM','PM','JORNADA_UNICA') ORDER BY codigo;

-- Deben devolver cero filas.
SELECT 'cobertura_huerfana' tipo,c.id FROM PlaneacionCoberturas c LEFT JOIN PlaneacionProgramaSedeJornadaModalidadGrupos g ON g.id=c.programaSedeJornadaModalidadGrupoId WHERE g.id IS NULL
UNION ALL SELECT 'grupo_operativo_huerfano',g.id FROM PlaneacionProgramaSedeJornadaModalidadGrupos g LEFT JOIN PlaneacionProgramaSedesJornadasModalidades x ON x.id=g.programaSedeJornadaModalidadId WHERE x.id IS NULL
UNION ALL SELECT 'jornada_modalidad_vigencia_invalida',x.id FROM PlaneacionProgramaSedesJornadasModalidades x WHERE NOT ((x.estado=1 AND x.vigente IS NOT NULL AND x.vigente=1 AND x.cerradoAt IS NULL) OR (x.estado=0 AND x.vigente IS NULL AND x.cerradoAt IS NOT NULL));

SELECT COUNT(*) coberturas,COUNT(DISTINCT CONCAT(programaId,':',sedeId,':',jornadaId,':',modalidadId,':',grupoBeneficiarioId)) clavesUnicas
FROM PlaneacionCoberturas;

-- Duplicidades activas: todos deben devolver cero filas.
SELECT programaSedeId,jornadaId,COUNT(*) total
FROM PlaneacionProgramaSedesJornadasModalidades WHERE estado=1 AND vigente=1
GROUP BY programaSedeId,jornadaId HAVING COUNT(*)>1;
SELECT programaSedeJornadaModalidadId,grupoBeneficiarioId,COUNT(*) total
FROM PlaneacionProgramaSedeJornadaModalidadGrupos WHERE estado=1 AND vigente=1
GROUP BY programaSedeJornadaModalidadId,grupoBeneficiarioId HAVING COUNT(*)>1;

-- Vigencia/estado y referencias completas, incluido historial de Coberturas.
SELECT 'asociacion_sede_incoherente' tipo,id FROM PlaneacionProgramaSedesJornadasModalidades
WHERE NOT ((estado=1 AND vigente IS NOT NULL AND vigente=1 AND cerradoAt IS NULL AND (vigenciaHasta IS NULL OR vigenciaHasta>=vigenciaDesde)) OR (estado=0 AND vigente IS NULL AND cerradoAt IS NOT NULL))
UNION ALL SELECT 'grupo_operativo_incoherente',id FROM PlaneacionProgramaSedeJornadaModalidadGrupos
WHERE NOT ((estado=1 AND vigente IS NOT NULL AND vigente=1 AND cerradoAt IS NULL AND (vigenciaHasta IS NULL OR vigenciaHasta>=vigenciaDesde)) OR (estado=0 AND vigente IS NULL AND cerradoAt IS NOT NULL))
UNION ALL SELECT 'historial_cobertura_huerfano',h.id FROM PlaneacionCoberturasHistorial h LEFT JOIN PlaneacionCoberturas c ON c.id=h.coberturaId WHERE c.id IS NULL
UNION ALL SELECT 'historial_operacion_huerfana',h.id FROM PlaneacionCoberturasHistorial h LEFT JOIN PlaneacionProgramaSedeJornadaModalidadGrupos g ON g.id=h.programaSedeJornadaModalidadGrupoId WHERE g.id IS NULL;

-- Las tres jornadas deben existir una vez y estar activas.
SELECT codigo,COUNT(*) total,SUM(estado=1) activas
FROM PlaneacionJornadasAlimentarias WHERE codigo IN ('AM','PM','JORNADA_UNICA')
GROUP BY codigo;

-- Debe devolver ceros para los programas que se declararon arriba.
SELECT 'coberturas_prueba_restantes' entidad,COUNT(*) total FROM PlaneacionCoberturas c INNER JOIN rm04_programas_objetivo o ON o.programaId=c.programaId
UNION ALL SELECT 'historial_prueba_restante',COUNT(*) FROM PlaneacionCoberturasHistorial h INNER JOIN rm04_programas_objetivo o ON o.programaId=h.programaId
UNION ALL SELECT 'menus_prueba_restantes',COUNT(*) FROM PlaneacionProgramaMenus m INNER JOIN rm04_programas_objetivo o ON o.programaId=m.programaId
UNION ALL SELECT 'ciclos_prueba_restantes',COUNT(*) FROM PlaneacionProgramaCiclos c INNER JOIN rm04_programas_objetivo o ON o.programaId=c.programaId
UNION ALL SELECT 'modalidades_prueba_restantes',COUNT(*) FROM PlaneacionProgramaModalidades m INNER JOIN rm04_programas_objetivo o ON o.programaId=m.programaId
UNION ALL SELECT 'sedes_prueba_restantes',COUNT(*) FROM PlaneacionProgramaSedes s INNER JOIN rm04_programas_objetivo o ON o.programaId=s.programaId;
