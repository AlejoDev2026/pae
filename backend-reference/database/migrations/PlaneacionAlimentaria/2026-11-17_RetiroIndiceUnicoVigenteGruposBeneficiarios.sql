-- Fase 3 - Ejecutar únicamente después de publicar y validar los servicios PHP
-- que validan intervalos no cancelados mediante transacciones y FOR UPDATE.
-- NO EJECUTAR AUTOMÁTICAMENTE.
-- Precondición: ejecutar antes la consulta de superposiciones temporales de Fase 1;
-- debe devolver cero filas para configuraciones no canceladas.

ALTER TABLE `PlaneacionProgramaModalidadGruposBeneficiarios`
  DROP INDEX `uq_PlaneacionProgramaModalidadGrupos_activa`;
