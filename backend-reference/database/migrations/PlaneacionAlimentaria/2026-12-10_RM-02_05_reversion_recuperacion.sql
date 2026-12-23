-- RM-02 reversión. No ejecutar junto con 02/03. Úsese solo antes de publicar
-- servicios nuevos o tras restaurar una copia de seguridad validada.
USE `accionpo_pae`;

-- Recuperación de datos: las tablas origen PlaneacionProgramaGramajes y
-- PlaneacionProgramaModalidadPreparaciones nunca son modificadas por RM-02.
-- Si 03 falla, ejecutar ROLLBACK en esa misma sesión; no ejecutar DELETE manual.
-- DDL provoca commits implícitos: NO se recupera con ROLLBACK.

-- Recuperación ante fallo parcial de DDL (ventana cerrada y sin escrituras):
-- 1. Antes de DDL, generar backup lógico verificable de las tablas afectadas y
--    guardar SHOW CREATE TABLE + resultados RM-02.01 fuera del servidor.
-- 2. Ejecutar DDL como pasos pequeños, registrando hora y resultado de cada
--    ALTER/CREATE. Ante fallo, DETENER el despliegue: no ejecutar el DML.
-- 3. Restaurar la estructura desde el backup o mediante un script de reversión
--    construido con el SHOW CREATE TABLE capturado. No reconstruir FKs a mano.
-- 4. Solo después de validar estructura, restaurar datos de las tablas nuevas
--    desde backup si llegaron a crearse o a poblarse.
-- 5. Si el fallo sucede en 03, ROLLBACK en esa sesión conserva intactas las
--    tablas origen; después analizar el error antes de cualquier reintento.
--
-- Reversión estructural (solo si no existen consumidores nuevos en producción):
-- Retirar primero las FKs/tablas dependientes: Confirmaciones, Gramajes nuevos,
-- Productos de preparación, Modalidades de menú. Restaurar índices/FKs desde la
-- copia de SHOW CREATE TABLE; volver columnas a NOT NULL solo tras demostrar
-- que no se crearon menús nuevos sin contexto histórico.
--
-- No se incluye DROP TABLE automatizado: sería destructivo y contradice la
-- preservación de trazabilidad exigida para esta fase.

SELECT 'Reversión estructural manual protegida; no se eliminaron datos.' AS mensaje;
