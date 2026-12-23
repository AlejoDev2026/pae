-- RT-01.04 - Reversión condicional e inocua. Ejecutar solo sin escrituras concurrentes.
SET @rt_esquema := 'accionpo_pae'; SET @rt_autorizar_reversion := 0;
SET @rt_base_ok := (DATABASE()=@rt_esquema AND @@foreign_key_checks=1);
SET @rt_rutas_existe := (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=@rt_esquema AND TABLE_NAME='PlaneacionRutasDistribucion');
SET @rt_asoc_existe := (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=@rt_esquema AND TABLE_NAME='PlaneacionRutasDistribucionSedes');
SET @rt_sql_conteos := IF(@rt_rutas_existe=1 AND @rt_asoc_existe=1,'SELECT (SELECT COUNT(*) FROM `accionpo_pae`.`PlaneacionRutasDistribucion`),(SELECT COUNT(*) FROM `accionpo_pae`.`PlaneacionRutasDistribucionSedes`) INTO @rt_rutas_n,@rt_asoc_n','SET @rt_rutas_n:=NULL,@rt_asoc_n:=NULL');
PREPARE rt_conteos FROM @rt_sql_conteos; EXECUTE rt_conteos; DEALLOCATE PREPARE rt_conteos;
SET @rt_estructura_ok := (
 (SELECT COUNT(*)=10 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@rt_esquema AND TABLE_NAME='PlaneacionRutasDistribucion')
 AND (SELECT COUNT(*)=15 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@rt_esquema AND TABLE_NAME='PlaneacionRutasDistribucionSedes')
 AND (SELECT COUNT(*)=1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=@rt_esquema AND TABLE_NAME='PlaneacionRutasDistribucion' AND ENGINE='InnoDB' AND TABLE_COLLATION='utf8mb4_unicode_ci')
 AND (SELECT COUNT(*)=1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=@rt_esquema AND TABLE_NAME='PlaneacionRutasDistribucionSedes' AND ENGINE='InnoDB' AND TABLE_COLLATION='utf8mb4_unicode_ci')
 AND (SELECT COUNT(*)=1 FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA=@rt_esquema AND TABLE_NAME='PlaneacionRutasDistribucionSedes' AND CONSTRAINT_NAME='chk_PRutasDistribucionSedes_vigencia' AND CONSTRAINT_TYPE='CHECK')
 AND (SELECT COUNT(*)=5 FROM information_schema.KEY_COLUMN_USAGE WHERE CONSTRAINT_SCHEMA=@rt_esquema AND TABLE_NAME='PlaneacionRutasDistribucionSedes' AND REFERENCED_TABLE_NAME IS NOT NULL)
 AND (SELECT GROUP_CONCAT(CONCAT(CONSTRAINT_NAME,':',COLUMN_NAME,'>',REFERENCED_TABLE_NAME,'.',REFERENCED_COLUMN_NAME) ORDER BY CONSTRAINT_NAME,ORDINAL_POSITION SEPARATOR '|')='fk_PRutasDistribucionSedes_programa_sede:programaSedeId>PlaneacionProgramaSedes.id|fk_PRutasDistribucionSedes_programa_sede:programaId>PlaneacionProgramaSedes.programaId|fk_PRutasDistribucionSedes_programa_sede:sedeId>PlaneacionProgramaSedes.sedeId|fk_PRutasDistribucionSedes_ruta_programa:rutaId>PlaneacionRutasDistribucion.id|fk_PRutasDistribucionSedes_ruta_programa:programaId>PlaneacionRutasDistribucion.programaId' FROM information_schema.KEY_COLUMN_USAGE WHERE CONSTRAINT_SCHEMA=@rt_esquema AND TABLE_NAME='PlaneacionRutasDistribucionSedes' AND REFERENCED_TABLE_NAME IS NOT NULL)
);
SET @rt_indice_ok := (SELECT COUNT(*)=3 AND MIN(NON_UNIQUE)=0 AND GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX SEPARATOR ',')='id,programaId,sedeId' FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=@rt_esquema AND TABLE_NAME='PlaneacionProgramaSedes' AND INDEX_NAME='uq_PlaneacionProgramaSedes_id_programa_sede');
SET @rt_dependencias := (SELECT COUNT(*) FROM information_schema.KEY_COLUMN_USAGE WHERE REFERENCED_TABLE_SCHEMA=@rt_esquema AND REFERENCED_TABLE_NAME IN ('PlaneacionRutasDistribucion','PlaneacionRutasDistribucionSedes') AND TABLE_NAME NOT IN ('PlaneacionRutasDistribucion','PlaneacionRutasDistribucionSedes'));
SET @rt_indice_dependencias := (SELECT COUNT(*) FROM (SELECT TABLE_SCHEMA,TABLE_NAME,CONSTRAINT_NAME FROM information_schema.KEY_COLUMN_USAGE WHERE REFERENCED_TABLE_SCHEMA=@rt_esquema AND REFERENCED_TABLE_NAME='PlaneacionProgramaSedes' AND TABLE_NAME <> 'PlaneacionRutasDistribucionSedes' GROUP BY TABLE_SCHEMA,TABLE_NAME,CONSTRAINT_NAME HAVING GROUP_CONCAT(REFERENCED_COLUMN_NAME ORDER BY ORDINAL_POSITION SEPARATOR ',')='id,programaId,sedeId') dependenciasIndice);
SET @rt_listo := (@rt_autorizar_reversion=1 AND @rt_base_ok=1 AND @rt_rutas_n=0 AND @rt_asoc_n=0 AND @rt_estructura_ok=1 AND @rt_indice_ok=1 AND @rt_dependencias=0 AND @rt_indice_dependencias=0);
SELECT @rt_listo AS reversionAutorizada, @rt_rutas_n AS rutasRegistros, @rt_asoc_n AS asociacionesRegistros, @rt_estructura_ok AS estructuraExacta, @rt_indice_ok AS indiceExacto, @rt_dependencias AS dependenciasExternas, @rt_indice_dependencias AS dependenciasIndice;

SET @rt_sql_1 := IF(@rt_listo=1,'DROP TABLE `accionpo_pae`.`PlaneacionRutasDistribucionSedes`','SELECT ''Reversión detenida; no se ejecutó DROP de asociaciones.'' AS resultado');
PREPARE rt_rev_1 FROM @rt_sql_1; EXECUTE rt_rev_1; DEALLOCATE PREPARE rt_rev_1;
SET @rt_paso_1 := (@rt_listo=1 AND (SELECT COUNT(*)=0 FROM information_schema.TABLES WHERE TABLE_SCHEMA=@rt_esquema AND TABLE_NAME='PlaneacionRutasDistribucionSedes'));
SET @rt_sql_2 := IF(@rt_paso_1=1,'DROP TABLE `accionpo_pae`.`PlaneacionRutasDistribucion`','SELECT ''Reversión detenida; no se ejecutó DROP de rutas.'' AS resultado');
PREPARE rt_rev_2 FROM @rt_sql_2; EXECUTE rt_rev_2; DEALLOCATE PREPARE rt_rev_2;
SET @rt_paso_2 := (@rt_paso_1=1 AND (SELECT COUNT(*)=0 FROM information_schema.TABLES WHERE TABLE_SCHEMA=@rt_esquema AND TABLE_NAME='PlaneacionRutasDistribucion'));
SET @rt_sql_3 := IF(@rt_paso_2=1,'ALTER TABLE `accionpo_pae`.`PlaneacionProgramaSedes` DROP INDEX `uq_PlaneacionProgramaSedes_id_programa_sede`','SELECT ''Reversión detenida; no se ejecutó ALTER.'' AS resultado');
PREPARE rt_rev_3 FROM @rt_sql_3; EXECUTE rt_rev_3; DEALLOCATE PREPARE rt_rev_3;
SELECT @rt_paso_1 AS asociacionesEliminadas, @rt_paso_2 AS rutasEliminadas;
