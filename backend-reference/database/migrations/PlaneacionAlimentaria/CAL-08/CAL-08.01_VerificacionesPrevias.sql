-- CAL-08.01. Solo lectura. Ejecutar y aprobar antes de la ventana de migración.
USE `accionpo_pae`;
SELECT DATABASE() baseActual, VERSION() versionMotor, @@foreign_key_checks foreignKeyChecks;
SELECT INDEX_NAME,NON_UNIQUE,GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX) columnas
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaCalendarioMenus'
GROUP BY INDEX_NAME,NON_UNIQUE ORDER BY INDEX_NAME;
SELECT programaId,modalidadId,fecha,menuId,COUNT(*) cantidad
FROM accionpo_pae.PlaneacionProgramaCalendarioMenus WHERE estado=1 AND vigente=1
GROUP BY programaId,modalidadId,fecha,menuId HAVING COUNT(*)>1;
SELECT kcu.CONSTRAINT_NAME,kcu.TABLE_NAME,kcu.COLUMN_NAME,kcu.REFERENCED_TABLE_NAME
FROM information_schema.KEY_COLUMN_USAGE kcu
WHERE kcu.CONSTRAINT_SCHEMA='accionpo_pae' AND (kcu.TABLE_NAME='PlaneacionProgramaCalendarioMenus' OR kcu.REFERENCED_TABLE_NAME='PlaneacionProgramaCalendarioMenus')
ORDER BY kcu.TABLE_NAME,kcu.CONSTRAINT_NAME,kcu.ORDINAL_POSITION;
SELECT estado,vigente,COUNT(*) cantidad FROM accionpo_pae.PlaneacionProgramaCalendarioMenus GROUP BY estado,vigente;
-- Continuar solo si la base es accionpo_pae, FK checks = 1, existe uq_PPCalendarioMenu_vigente,
-- y no hay duplicados vigentes por programa/modalidad/fecha/menu.
