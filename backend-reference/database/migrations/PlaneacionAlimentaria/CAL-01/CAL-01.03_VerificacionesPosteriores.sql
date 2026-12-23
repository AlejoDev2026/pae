-- CAL-01.03 - Verificaciones posteriores del Calendario Alimentario.
-- Solo lectura. Debe ejecutarse inmediatamente después de CAL-01.02.

USE `accionpo_pae`;

SELECT 'Tabla creada' AS verificacion, TABLE_SCHEMA, TABLE_NAME, ENGINE, TABLE_COLLATION,
       TABLE_ROWS
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'accionpo_pae'
  AND TABLE_NAME = 'PlaneacionProgramaCalendarioMenus';

SELECT 'Columnas de calendario' AS verificacion, ORDINAL_POSITION, COLUMN_NAME,
       COLUMN_TYPE, IS_NULLABLE, COLUMN_DEFAULT, EXTRA
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'accionpo_pae'
  AND TABLE_NAME = 'PlaneacionProgramaCalendarioMenus'
ORDER BY ORDINAL_POSITION;

SELECT 'Índices de calendario' AS verificacion, INDEX_NAME, NON_UNIQUE,
       GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX SEPARATOR ', ') AS columnas
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'accionpo_pae'
  AND TABLE_NAME = 'PlaneacionProgramaCalendarioMenus'
GROUP BY INDEX_NAME, NON_UNIQUE
ORDER BY INDEX_NAME;

SELECT 'Claves foráneas de calendario' AS verificacion, kcu.CONSTRAINT_NAME,
       GROUP_CONCAT(kcu.COLUMN_NAME ORDER BY kcu.ORDINAL_POSITION SEPARATOR ', ') AS columnas,
       kcu.REFERENCED_TABLE_NAME,
       GROUP_CONCAT(kcu.REFERENCED_COLUMN_NAME ORDER BY kcu.ORDINAL_POSITION SEPARATOR ', ') AS columnasReferenciadas,
       rc.UPDATE_RULE, rc.DELETE_RULE
FROM information_schema.KEY_COLUMN_USAGE kcu
INNER JOIN information_schema.REFERENTIAL_CONSTRAINTS rc
  ON rc.CONSTRAINT_SCHEMA = kcu.CONSTRAINT_SCHEMA
 AND rc.CONSTRAINT_NAME = kcu.CONSTRAINT_NAME
WHERE kcu.CONSTRAINT_SCHEMA = 'accionpo_pae'
  AND rc.CONSTRAINT_SCHEMA = 'accionpo_pae'
  AND kcu.TABLE_NAME = 'PlaneacionProgramaCalendarioMenus'
  AND kcu.REFERENCED_TABLE_NAME IS NOT NULL
GROUP BY kcu.CONSTRAINT_NAME, kcu.REFERENCED_TABLE_NAME, rc.UPDATE_RULE, rc.DELETE_RULE
ORDER BY kcu.CONSTRAINT_NAME;

SELECT 'Restricción CHECK de calendario' AS verificacion, tc.CONSTRAINT_NAME, cc.CHECK_CLAUSE
FROM information_schema.TABLE_CONSTRAINTS tc
INNER JOIN information_schema.CHECK_CONSTRAINTS cc
  ON cc.CONSTRAINT_SCHEMA = tc.CONSTRAINT_SCHEMA
 AND cc.CONSTRAINT_NAME = tc.CONSTRAINT_NAME
WHERE tc.CONSTRAINT_SCHEMA = 'accionpo_pae'
  AND cc.CONSTRAINT_SCHEMA = 'accionpo_pae'
  AND tc.TABLE_NAME = 'PlaneacionProgramaCalendarioMenus'
  AND tc.CONSTRAINT_TYPE = 'CHECK';

SELECT 'Conteos posteriores' AS verificacion,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionProgramaCalendarioMenus) AS programacionesCalendario,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionProgramas) AS programas,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionProgramaModalidades) AS programaModalidades,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionProgramaMenus) AS menus,
       (SELECT COUNT(*) FROM accionpo_pae.PlaneacionProgramaMenusModalidades) AS menuModalidades;

-- Resultado esperado: una tabla InnoDB utf8mb4_unicode_ci, 18 columnas, PK id
-- AUTO_INCREMENT, una llave única vigente, cinco índices secundarios, tres FKs,
-- una CHECK y cero registros de programación.
