-- CAL-08.03. Solo lectura, ejecutar inmediatamente después de CAL-08.02.
USE `accionpo_pae`;
SELECT INDEX_NAME,NON_UNIQUE,GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX) columnas
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaCalendarioMenus'
GROUP BY INDEX_NAME,NON_UNIQUE ORDER BY INDEX_NAME;
SELECT programaId,modalidadId,fecha,menuId,COUNT(*) cantidad
FROM accionpo_pae.PlaneacionProgramaCalendarioMenus WHERE estado=1 AND vigente=1
GROUP BY programaId,modalidadId,fecha,menuId HAVING COUNT(*)>1;
SELECT estado,vigente,COUNT(*) cantidad FROM accionpo_pae.PlaneacionProgramaCalendarioMenus GROUP BY estado,vigente;
SELECT kcu.CONSTRAINT_NAME,kcu.COLUMN_NAME,kcu.REFERENCED_TABLE_NAME,kcu.REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE kcu WHERE kcu.CONSTRAINT_SCHEMA='accionpo_pae' AND kcu.TABLE_NAME='PlaneacionProgramaCalendarioMenus' AND kcu.REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY kcu.CONSTRAINT_NAME,kcu.ORDINAL_POSITION;
-- Esperado: uq_PPCalendarioMenu_vigente_menu con programaId, modalidadId, fecha, menuId, vigente;
-- sin duplicados vigentes y sin cambios en FKs ni en conteos por estado/vigente.
