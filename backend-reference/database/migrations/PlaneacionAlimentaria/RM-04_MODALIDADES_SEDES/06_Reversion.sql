-- RM-04.06 — Reversión estructural protegida. NO ejecutar por defecto.
USE `accionpo_pae`;
SET @rm04_autorizar_reversion := 0;

-- DDL tiene commits implícitos. Antes de habilitar la autorización:
-- 1) restaurar/validar el respaldo lógico; 2) detener escrituras;
-- 3) confirmar que ningún servicio nuevo consume estas tablas;
-- 4) comprobar que las cuatro tablas operativas están vacías.

SET @rm04_puede_revertir := (
  @rm04_autorizar_reversion=1 AND DATABASE()='accionpo_pae' AND @@foreign_key_checks=1
  AND (SELECT COUNT(*) FROM PlaneacionCoberturas)=0
  AND (SELECT COUNT(*) FROM PlaneacionCoberturasHistorial)=0
  AND (SELECT COUNT(*) FROM PlaneacionProgramaSedeJornadaModalidadGrupos)=0
  AND (SELECT COUNT(*) FROM PlaneacionProgramaSedesJornadasModalidades)=0
  AND (SELECT COUNT(*) FROM PlaneacionJornadasAlimentarias WHERE codigo IN ('AM','PM','JORNADA_UNICA'))=3
  AND (SELECT COUNT(*) FROM PlaneacionJornadasAlimentarias)=3
  AND (SELECT COUNT(*) FROM information_schema.KEY_COLUMN_USAGE WHERE CONSTRAINT_SCHEMA='accionpo_pae' AND REFERENCED_TABLE_NAME IN ('PlaneacionJornadasAlimentarias','PlaneacionProgramaSedesJornadasModalidades','PlaneacionProgramaSedeJornadaModalidadGrupos') AND TABLE_NAME NOT IN ('PlaneacionProgramaSedesJornadasModalidades','PlaneacionProgramaSedeJornadaModalidadGrupos','PlaneacionCoberturas','PlaneacionCoberturasHistorial'))=0
);

SELECT @rm04_puede_revertir AS reversionAutorizada,
       'Si vale 0 no se ejecuta DDL. La recuperación de datos depende del respaldo previo.' AS instruccion;

-- Las sentencias se convierten en SELECT cuando no hay autorización. No se
-- deshabilitan FKs y el orden retira primero las referencias hijas.
SET @rm04_sql := IF(@rm04_puede_revertir,
  'ALTER TABLE `PlaneacionCoberturasHistorial` DROP FOREIGN KEY `fk_PlaneacionCoberturasHistorial_operacion`, DROP INDEX `idx_PlaneacionCoberturasHistorial_operacion_fecha`, DROP COLUMN `programaSedeJornadaModalidadGrupoId`, DROP COLUMN `programaSedeJornadaModalidadId`, DROP COLUMN `jornadaId`',
  'SELECT ''RM-04 reversión detenida: autorización o precondiciones no aprobadas.'' AS resultado');
PREPARE rm04_stmt FROM @rm04_sql; EXECUTE rm04_stmt; DEALLOCATE PREPARE rm04_stmt;
SET @rm04_sql := IF(@rm04_puede_revertir,
  'ALTER TABLE `PlaneacionCoberturas` DROP FOREIGN KEY `fk_PlaneacionCoberturas_operacion`, DROP INDEX `idx_PlaneacionCoberturas_operacion`, DROP INDEX `uq_PlaneacionCoberturas_contexto_sede_jornada_grupo`, DROP COLUMN `programaSedeJornadaModalidadGrupoId`, DROP COLUMN `programaSedeJornadaModalidadId`, DROP COLUMN `jornadaId`, ADD UNIQUE KEY `uq_PlaneacionCoberturas_contexto` (`programaId`,`sedeId`,`modalidadId`,`grupoBeneficiarioId`)',
  'SELECT ''RM-04 reversión detenida.'' AS resultado');
PREPARE rm04_stmt FROM @rm04_sql; EXECUTE rm04_stmt; DEALLOCATE PREPARE rm04_stmt;
SET @rm04_sql := IF(@rm04_puede_revertir,
  'DROP TABLE `PlaneacionProgramaSedeJornadaModalidadGrupos`',
  'SELECT ''RM-04 reversión detenida.'' AS resultado');
PREPARE rm04_stmt FROM @rm04_sql; EXECUTE rm04_stmt; DEALLOCATE PREPARE rm04_stmt;
SET @rm04_sql := IF(@rm04_puede_revertir,
  'DROP TABLE `PlaneacionProgramaSedesJornadasModalidades`',
  'SELECT ''RM-04 reversión detenida.'' AS resultado');
PREPARE rm04_stmt FROM @rm04_sql; EXECUTE rm04_stmt; DEALLOCATE PREPARE rm04_stmt;
SET @rm04_sql := IF(@rm04_puede_revertir,
  'DELETE FROM `PlaneacionJornadasAlimentarias` WHERE `codigo` IN (''AM'',''PM'',''JORNADA_UNICA'')',
  'SELECT ''RM-04 reversión detenida.'' AS resultado');
PREPARE rm04_stmt FROM @rm04_sql; EXECUTE rm04_stmt; DEALLOCATE PREPARE rm04_stmt;
SET @rm04_sql := IF(@rm04_puede_revertir,
  'DROP TABLE `PlaneacionJornadasAlimentarias`',
  'SELECT ''RM-04 reversión detenida.'' AS resultado');
PREPARE rm04_stmt FROM @rm04_sql; EXECUTE rm04_stmt; DEALLOCATE PREPARE rm04_stmt;
-- El índice soporte se agregó por RM-04 solo cuando no había una llave equivalente.
-- Antes de removerlo, 06 ya exige ausencia de FKs externas a las tablas nuevas;
-- la operación se limita al nombre creado por RM-04.
SET @rm04_sql := IF(@rm04_puede_revertir AND EXISTS(SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaSedes' AND INDEX_NAME='uq_PlaneacionProgramaSedes_id_programa_sede'),
  'ALTER TABLE `PlaneacionProgramaSedes` DROP INDEX `uq_PlaneacionProgramaSedes_id_programa_sede`',
  'SELECT ''RM-04 reversión: no hay índice soporte RM-04 que retirar.'' AS resultado');
PREPARE rm04_stmt FROM @rm04_sql; EXECUTE rm04_stmt; DEALLOCATE PREPARE rm04_stmt;
