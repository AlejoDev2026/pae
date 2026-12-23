-- Etapa 6.3 - Consultas de verificación posterior.
-- SOLO LECTURA. Ejecutar manualmente en phpMyAdmin después de aplicar
-- 2026-11-29_PlaneacionCatalogosAlimentarios.sql.

-- 1. Existencia y motor/collation de las cuatro tablas.
SELECT TABLE_NAME, ENGINE, TABLE_COLLATION
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME IN (
  'PlaneacionUnidadesMedida',
  'PlaneacionIngredientes',
  'PlaneacionPresentaciones',
  'PlaneacionIngredientesEquivalencias'
)
ORDER BY TABLE_NAME;

-- 2. Estructura efectiva creada por MySQL/MariaDB.
SHOW CREATE TABLE `PlaneacionUnidadesMedida`;
SHOW CREATE TABLE `PlaneacionIngredientes`;
SHOW CREATE TABLE `PlaneacionPresentaciones`;
SHOW CREATE TABLE `PlaneacionIngredientesEquivalencias`;

-- 3. Columnas, tipos, nulabilidad y valores por defecto.
SELECT TABLE_NAME, ORDINAL_POSITION, COLUMN_NAME, COLUMN_TYPE,
       IS_NULLABLE, COLUMN_DEFAULT, COLUMN_KEY, EXTRA
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME IN (
  'PlaneacionUnidadesMedida',
  'PlaneacionIngredientes',
  'PlaneacionPresentaciones',
  'PlaneacionIngredientesEquivalencias'
)
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- 4. Índices y restricciones de unicidad.
SELECT TABLE_NAME, INDEX_NAME, NON_UNIQUE, SEQ_IN_INDEX, COLUMN_NAME
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME IN (
  'PlaneacionUnidadesMedida',
  'PlaneacionIngredientes',
  'PlaneacionPresentaciones',
  'PlaneacionIngredientesEquivalencias'
)
ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;

-- 5. Claves foráneas y sus tipos de referencia.
SELECT k.TABLE_NAME, k.CONSTRAINT_NAME, k.COLUMN_NAME,
       k.REFERENCED_TABLE_NAME, k.REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE k
WHERE k.TABLE_SCHEMA = DATABASE()
  AND k.TABLE_NAME IN (
  'PlaneacionIngredientes',
  'PlaneacionPresentaciones',
  'PlaneacionIngredientesEquivalencias'
)
  AND k.REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY k.TABLE_NAME, k.CONSTRAINT_NAME, k.ORDINAL_POSITION;

-- 6. Las siete unidades iniciales esperadas.
SELECT codigo, nombre, simbolo, dimension, factorBase, esUnidadBase, estado
FROM PlaneacionUnidadesMedida
ORDER BY FIELD(codigo, 'MG', 'G', 'KG', 'ML', 'CC', 'L', 'UND');

-- 7. Debe devolver exactamente una unidad base por dimensión y factor 1.
SELECT dimension, COUNT(*) AS totalUnidadesBase,
       MIN(factorBase) AS factorBaseMinimo,
       MAX(factorBase) AS factorBaseMaximo
FROM PlaneacionUnidadesMedida
WHERE esUnidadBase = 1
GROUP BY dimension
ORDER BY dimension;

-- 8. Debe devolver cero filas si hay dimensiones sin una única base o bases con
-- factor distinto de 1.
SELECT d.dimension,
       COALESCE(b.totalUnidadesBase, 0) AS totalUnidadesBase,
       b.factorBaseMinimo,
       b.factorBaseMaximo
FROM (
  SELECT 'MASA' AS dimension
  UNION ALL SELECT 'VOLUMEN'
  UNION ALL SELECT 'CANTIDAD'
) d
LEFT JOIN (
  SELECT dimension, COUNT(*) AS totalUnidadesBase,
         MIN(factorBase) AS factorBaseMinimo,
         MAX(factorBase) AS factorBaseMaximo
  FROM PlaneacionUnidadesMedida
  WHERE esUnidadBase = 1
  GROUP BY dimension
) b ON b.dimension = d.dimension
WHERE COALESCE(b.totalUnidadesBase, 0) <> 1
   OR COALESCE(b.factorBaseMinimo, 0) <> 1
   OR COALESCE(b.factorBaseMaximo, 0) <> 1;

-- 9. Al finalizar la migración inicial deben ser 0, 0 y 0.
SELECT
  (SELECT COUNT(*) FROM PlaneacionIngredientes) AS totalIngredientes,
  (SELECT COUNT(*) FROM PlaneacionPresentaciones) AS totalPresentaciones,
  (SELECT COUNT(*) FROM PlaneacionIngredientesEquivalencias) AS totalEquivalencias;
