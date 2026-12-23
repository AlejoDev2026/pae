-- CAL-01.04 - Reversion controlada del Calendario Alimentario.
-- Ejecutar exclusivamente durante una ventana controlada y sin escrituras concurrentes.
-- La reversion viene deshabilitada: cambiar @autorizarReversion a 1 requiere aprobacion explicita.

SET @cal_esquema_objetivo := 'accionpo_pae';
SET @cal_base_actual := DATABASE();
SET @cal_tabla := 'PlaneacionProgramaCalendarioMenus';
SET @autorizarReversion := 0;
SET @cal_base_correcta := (@cal_base_actual = @cal_esquema_objetivo);
SET @cal_fk_checks := @@foreign_key_checks;

SET @cal_tabla_existe := (
  SELECT COUNT(*) FROM information_schema.TABLES
  WHERE TABLE_SCHEMA = @cal_esquema_objetivo AND TABLE_NAME = @cal_tabla
);
SET @cal_registros := NULL;
SET @cal_conteo_sql := IF(
  @cal_base_correcta = 1 AND @cal_tabla_existe = 1,
  'SELECT COUNT(*) INTO @cal_registros FROM `accionpo_pae`.`PlaneacionProgramaCalendarioMenus`',
  'SET @cal_registros := NULL'
);
PREPARE cal_conteo_stmt FROM @cal_conteo_sql;
EXECUTE cal_conteo_stmt;
DEALLOCATE PREPARE cal_conteo_stmt;

SET @cal_dependencias_externas := (
  SELECT COUNT(*) FROM information_schema.KEY_COLUMN_USAGE kcu
  WHERE kcu.REFERENCED_TABLE_SCHEMA = @cal_esquema_objetivo
    AND kcu.REFERENCED_TABLE_NAME = @cal_tabla
    AND NOT (
      kcu.TABLE_SCHEMA = @cal_esquema_objetivo
      AND kcu.TABLE_NAME = @cal_tabla
      AND kcu.REFERENCED_TABLE_SCHEMA = @cal_esquema_objetivo
      AND kcu.REFERENCED_TABLE_NAME = @cal_tabla
    )
);

SELECT 'Estado previo a reversion' AS verificacion,
       @cal_base_actual AS baseActual,
       @cal_esquema_objetivo AS baseObjetivo,
       @cal_base_correcta AS baseCorrecta,
       @autorizarReversion AS autorizada,
       @cal_fk_checks AS foreignKeyChecks,
       @cal_tabla_existe AS tablaExiste,
       @cal_registros AS registrosCalendario,
       @cal_dependencias_externas AS dependenciasExternas;

SELECT 'Dependencias externas hacia calendario' AS verificacion,
       kcu.TABLE_SCHEMA, kcu.TABLE_NAME, kcu.CONSTRAINT_NAME, kcu.COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE kcu
WHERE kcu.REFERENCED_TABLE_SCHEMA = @cal_esquema_objetivo
  AND kcu.REFERENCED_TABLE_NAME = @cal_tabla
  AND NOT (
    kcu.TABLE_SCHEMA = @cal_esquema_objetivo
    AND kcu.TABLE_NAME = @cal_tabla
    AND kcu.REFERENCED_TABLE_SCHEMA = @cal_esquema_objetivo
    AND kcu.REFERENCED_TABLE_NAME = @cal_tabla
  )
ORDER BY kcu.TABLE_SCHEMA, kcu.TABLE_NAME, kcu.CONSTRAINT_NAME, kcu.ORDINAL_POSITION;

-- DROP solo es posible con base objetivo, autorizacion explicita, tabla existente,
-- conteo comprobado en cero, sin FKs externas y con validacion referencial habilitada.
SET @cal_reversion_sql := IF(
  @cal_base_correcta = 1
  AND @autorizarReversion = 1
  AND @cal_fk_checks = 1
  AND @cal_tabla_existe = 1
  AND @cal_registros IS NOT NULL
  AND @cal_registros = 0
  AND @cal_dependencias_externas = 0,
  'DROP TABLE `accionpo_pae`.`PlaneacionProgramaCalendarioMenus`',
  'SELECT ''Reversion detenida: falta autorizacion, la base no es accionpo_pae, el conteo no es valido o cero, hay dependencias externas o FOREIGN_KEY_CHECKS esta deshabilitado.'' AS resultado'
);
PREPARE cal_reversion_stmt FROM @cal_reversion_sql;
EXECUTE cal_reversion_stmt;
DEALLOCATE PREPARE cal_reversion_stmt;
