-- CAL-08.02. Ejecutar únicamente en ventana coordinada, tras bloquear escrituras CAL-02/CAL-08.
-- No elimina ni modifica filas: conserva programaciones vigentes e históricas.
USE `accionpo_pae`;

SET @cal08BaseCorrecta := DATABASE()='accionpo_pae';
SET @cal08FkChecks := @@foreign_key_checks=1;
SET @cal08Tabla := (
  SELECT COUNT(*) FROM information_schema.TABLES
  WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaCalendarioMenus'
)=1;

-- Debe existir exactamente el índice único anterior, sin prefijos de columnas,
-- y con la composición y orden exactos.
SET @cal08IndiceAnterior := COALESCE((
  SELECT MAX(indiceCorrecto) FROM (
    SELECT (
      NON_UNIQUE=0
      AND GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX SEPARATOR ',')='programaId,modalidadId,fecha,vigente'
      AND SUM(CASE WHEN SUB_PART IS NOT NULL THEN 1 ELSE 0 END)=0
    ) indiceCorrecto
    FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA='accionpo_pae'
      AND TABLE_NAME='PlaneacionProgramaCalendarioMenus'
      AND INDEX_NAME='uq_PPCalendarioMenu_vigente'
    GROUP BY INDEX_NAME, NON_UNIQUE
  ) indiceAnterior
),0)=1;

-- La migración no es idempotente: el índice nuevo debe no existir todavía.
SET @cal08IndiceNuevoAusente := (
  SELECT COUNT(*) FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA='accionpo_pae'
    AND TABLE_NAME='PlaneacionProgramaCalendarioMenus'
    AND INDEX_NAME='uq_PPCalendarioMenu_vigente_menu'
)=0;

SET @cal08Duplicados := (
  SELECT COUNT(*) FROM (
    SELECT programaId,modalidadId,fecha,menuId
    FROM accionpo_pae.PlaneacionProgramaCalendarioMenus
    WHERE estado=1 AND vigente=1
    GROUP BY programaId,modalidadId,fecha,menuId
    HAVING COUNT(*)>1
  ) duplicados
);
SET @cal08Seguro := @cal08BaseCorrecta AND @cal08FkChecks AND @cal08Tabla
  AND @cal08IndiceAnterior AND @cal08IndiceNuevoAusente AND @cal08Duplicados=0;

SELECT @cal08Seguro listo, @cal08IndiceAnterior indiceAnteriorCorrecto,
       @cal08IndiceNuevoAusente indiceNuevoAusente, @cal08Duplicados duplicadosVigentes;

SET @cal08Sql := IF(@cal08Seguro,
  'ALTER TABLE `accionpo_pae`.`PlaneacionProgramaCalendarioMenus` DROP INDEX `uq_PPCalendarioMenu_vigente`, ADD UNIQUE KEY `uq_PPCalendarioMenu_vigente_menu` (`programaId`,`modalidadId`,`fecha`,`menuId`,`vigente`)',
  'SELECT ''CAL-08 detenida: valide base, integridad, FOREIGN_KEY_CHECKS, composición exacta del índice anterior, ausencia del índice nuevo y duplicados.'' resultado');
PREPARE cal08Stmt FROM @cal08Sql;
EXECUTE cal08Stmt;
DEALLOCATE PREPARE cal08Stmt;
