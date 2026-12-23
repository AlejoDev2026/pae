-- CAL-08.04. Reversión estructural conservadora; no elimina registros.
-- Viene deshabilitada y solo es posible si no hay varias programaciones vigentes por fecha/modalidad.
USE `accionpo_pae`;

SET @autorizarReversionCAL08 := 0;
SET @cal08BaseCorrecta := DATABASE()='accionpo_pae';
SET @cal08FkChecks := @@foreign_key_checks=1;
SET @cal08Tabla := (
  SELECT COUNT(*) FROM information_schema.TABLES
  WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaCalendarioMenus'
)=1;

-- Debe existir exactamente el índice único CAL-08, sin prefijos de columnas.
SET @cal08IndiceNuevo := COALESCE((
  SELECT MAX(indiceCorrecto) FROM (
    SELECT (
      NON_UNIQUE=0
      AND GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX SEPARATOR ',')='programaId,modalidadId,fecha,menuId,vigente'
      AND SUM(CASE WHEN SUB_PART IS NOT NULL THEN 1 ELSE 0 END)=0
    ) indiceCorrecto
    FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA='accionpo_pae'
      AND TABLE_NAME='PlaneacionProgramaCalendarioMenus'
      AND INDEX_NAME='uq_PPCalendarioMenu_vigente_menu'
    GROUP BY INDEX_NAME, NON_UNIQUE
  ) indiceNuevo
),0)=1;

-- La reversión solo procede si la llave anterior no existe aún.
SET @cal08IndiceAnteriorAusente := (
  SELECT COUNT(*) FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA='accionpo_pae'
    AND TABLE_NAME='PlaneacionProgramaCalendarioMenus'
    AND INDEX_NAME='uq_PPCalendarioMenu_vigente'
)=0;

-- La llave anterior no admite más de un menú vigente para una misma fecha/modalidad.
SET @cal08Conflictos := (
  SELECT COUNT(*) FROM (
    SELECT programaId,modalidadId,fecha
    FROM accionpo_pae.PlaneacionProgramaCalendarioMenus
    WHERE estado=1 AND vigente=1
    GROUP BY programaId,modalidadId,fecha
    HAVING COUNT(*)>1
  ) conflictos
);
SET @cal08SeguroReversion := @cal08BaseCorrecta AND @cal08FkChecks AND @cal08Tabla
  AND @autorizarReversionCAL08=1 AND @cal08IndiceNuevo AND @cal08IndiceAnteriorAusente
  AND @cal08Conflictos=0;

SELECT @cal08SeguroReversion listo, @autorizarReversionCAL08 autorizada,
       @cal08IndiceNuevo indiceNuevoCorrecto, @cal08IndiceAnteriorAusente indiceAnteriorAusente,
       @cal08Conflictos conflictosVigentes;

SET @cal08SqlReversion := IF(@cal08SeguroReversion,
  'ALTER TABLE `accionpo_pae`.`PlaneacionProgramaCalendarioMenus` DROP INDEX `uq_PPCalendarioMenu_vigente_menu`, ADD UNIQUE KEY `uq_PPCalendarioMenu_vigente` (`programaId`,`modalidadId`,`fecha`,`vigente`)',
  'SELECT ''Reversión CAL-08 detenida: falta autorización, integridad, FOREIGN_KEY_CHECKS, composición exacta del índice nuevo, ausencia del índice anterior o no se cumple la unicidad por fecha/modalidad. No se eliminó ningún registro.'' resultado');
PREPARE cal08Reversion FROM @cal08SqlReversion;
EXECUTE cal08Reversion;
DEALLOCATE PREPARE cal08Reversion;
