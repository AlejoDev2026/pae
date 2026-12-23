-- Fase 1 - Vigencias calculadas por fecha para Grupos de Beneficiarios.
-- MIGRACION PREPARADA, NO EJECUTAR SIN AUTORIZACION.
-- Esta fase es aditiva y conserva temporalmente el índice único
-- uq_PlaneacionProgramaModalidadGrupos_activa para no alterar los servicios PHP publicados.
-- No crea cron, no elimina datos y no modifica configuraciones fuera de los IDs auditados.

-- PREVIO A LA EJECUCION EN LA BASE DE DESTINO:
-- 1) Crear respaldo de estructura y datos.
-- 2) Confirmar que existen las tablas de grupos y que las columnas cancelada/canceladaAt
--    no existen todavía.
-- 3) Ejecutar las consultas de verificación de este archivo y revisar sus resultados.
-- 4) Confirmar con el área funcional que no existen dependencias operativas no migradas
--    (coberturas, gramajes, minutas o programaciones) para los IDs 1, 2, 3 y 5.

ALTER TABLE `PlaneacionProgramaModalidadGruposBeneficiarios`
  ADD COLUMN `cancelada` TINYINT(1) NOT NULL DEFAULT 0 AFTER `estado`,
  ADD COLUMN `canceladaAt` DATETIME NULL DEFAULT NULL AFTER `cerradoAt`;

-- Índices aditivos para la futura resolución por fecha. El índice único actual se mantiene.
CREATE INDEX `idx_PlaneacionProgramaModalidadGrupos_aplicacion`
  ON `PlaneacionProgramaModalidadGruposBeneficiarios`
  (`programaModalidadId`, `grupoBeneficiarioId`, `cancelada`, `vigenciaDesde`, `vigenciaHasta`);

CREATE INDEX `idx_PlaneacionProgramaModalidadGrupos_ciclo_fecha`
  ON `PlaneacionProgramaModalidadGruposBeneficiarios`
  (`programaModalidadId`, `cancelada`, `vigenciaDesde`, `vigenciaHasta`);

-- IMPORTANTE: ALTER TABLE y CREATE INDEX producen COMMIT implícito en MySQL.
-- La clasificación de datos se entrega en un script separado y transaccional:
-- 2026-11-17_ClasificacionCanceladasGruposBeneficiarios.sql.

-- FASE 2, NO EJECUTAR EN ESTA MIGRACION:
-- Requiere PHP publicado que valide intervalos temporalmente dentro de transacciones.
-- ALTER TABLE `PlaneacionProgramaModalidadGruposBeneficiarios`
--   DROP INDEX `uq_PlaneacionProgramaModalidadGrupos_activa`;
-- A partir de esa fase, la aplicabilidad se calculará por cancelada + vigenciaDesde/
-- vigenciaHasta + período del programa, nunca por vigente como única fuente.
