-- RM-04.02 — Limpieza protegida. No ejecutar sin aprobar RM-04.01 y respaldo.
USE `accionpo_pae`;
CREATE TEMPORARY TABLE rm04_programas_objetivo (programaId INT UNSIGNED NOT NULL PRIMARY KEY) ENGINE=MEMORY;
-- REQUERIDO: insertar únicamente los programas de prueba autorizados.
-- INSERT INTO rm04_programas_objetivo (programaId) VALUES (3), (4);

DELIMITER $$
CREATE PROCEDURE rm04_limpieza_controlada()
BEGIN
  DECLARE totalPendiente INT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  IF DATABASE()<>'accionpo_pae' OR @@foreign_key_checks<>1 OR @@check_constraint_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04: base o controles referenciales inválidos'; END IF;
  IF (SELECT COUNT(*) FROM rm04_programas_objetivo)=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04: declare programas objetivo'; END IF;
  IF EXISTS(SELECT 1 FROM rm04_programas_objetivo o LEFT JOIN PlaneacionProgramas p ON p.id=o.programaId WHERE p.id IS NULL) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04: programa objetivo inexistente'; END IF;
  IF EXISTS(SELECT 1 FROM PlaneacionCoberturas c LEFT JOIN rm04_programas_objetivo o ON o.programaId=c.programaId WHERE o.programaId IS NULL) OR EXISTS(SELECT 1 FROM PlaneacionCoberturasHistorial h LEFT JOIN rm04_programas_objetivo o ON o.programaId=h.programaId WHERE o.programaId IS NULL) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04: existen Coberturas de programas no autorizados; el DDL posterior quedaría bloqueado'; END IF;
  IF (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN ('PlaneacionCoberturas','PlaneacionCoberturasHistorial','PlaneacionProgramaMenusPreparacionesConfirmaciones','PlaneacionProgramaMenusPreparacionesGramajes','PlaneacionProgramaMenusPreparacionesProductos','PlaneacionProgramaCiclosMenus','PlaneacionProgramaMenusPreparaciones','PlaneacionProgramaMenusModalidades','PlaneacionProgramaCiclos','PlaneacionProgramaMenus','PlaneacionProgramaGramajes','PlaneacionProgramaModalidadPreparaciones','PlaneacionProgramaModalidadGrupoRangosEdad','PlaneacionProgramaModalidadGruposBeneficiarios','PlaneacionProgramaModalidades','PlaneacionProgramaSedes','PlaneacionProgramaInstituciones'))<>17 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04: falta una tabla requerida; limpieza cancelada'; END IF;
  IF (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN ('PlaneacionCoberturas','PlaneacionCoberturasHistorial','PlaneacionProgramaMenusPreparacionesConfirmaciones','PlaneacionProgramaMenusPreparacionesGramajes','PlaneacionProgramaMenusPreparacionesProductos','PlaneacionProgramaCiclosMenus','PlaneacionProgramaMenusPreparaciones','PlaneacionProgramaMenusModalidades','PlaneacionProgramaCiclos','PlaneacionProgramaMenus','PlaneacionProgramaGramajes','PlaneacionProgramaModalidadPreparaciones','PlaneacionProgramaModalidadGrupoRangosEdad','PlaneacionProgramaModalidadGruposBeneficiarios','PlaneacionProgramaModalidades','PlaneacionProgramaSedes','PlaneacionProgramaInstituciones') AND ENGINE<>'InnoDB')>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04: todas las tablas de limpieza deben usar InnoDB'; END IF;
  START TRANSACTION;
  DELETE h FROM PlaneacionCoberturasHistorial h INNER JOIN rm04_programas_objetivo o ON o.programaId=h.programaId;
  DELETE c FROM PlaneacionCoberturas c INNER JOIN rm04_programas_objetivo o ON o.programaId=c.programaId;
  IF EXISTS(SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionProgramaCalendarioMenus') THEN DELETE x FROM PlaneacionProgramaCalendarioMenus x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId; END IF;
  DELETE x FROM PlaneacionProgramaMenusPreparacionesConfirmaciones x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId;
  DELETE x FROM PlaneacionProgramaMenusPreparacionesGramajes x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId;
  DELETE x FROM PlaneacionProgramaMenusPreparacionesProductos x INNER JOIN PlaneacionProgramaMenusPreparaciones mp ON mp.id=x.menuPreparacionId INNER JOIN PlaneacionProgramaMenus m ON m.id=mp.menuId INNER JOIN rm04_programas_objetivo o ON o.programaId=m.programaId;
  DELETE x FROM PlaneacionProgramaCiclosMenus x INNER JOIN PlaneacionProgramaCiclos c ON c.id=x.cicloId INNER JOIN rm04_programas_objetivo o ON o.programaId=c.programaId;
  DELETE x FROM PlaneacionProgramaMenusPreparaciones x INNER JOIN PlaneacionProgramaMenus m ON m.id=x.menuId INNER JOIN rm04_programas_objetivo o ON o.programaId=m.programaId;
  DELETE x FROM PlaneacionProgramaMenusModalidades x INNER JOIN PlaneacionProgramaMenus m ON m.id=x.menuId INNER JOIN rm04_programas_objetivo o ON o.programaId=m.programaId;
  DELETE x FROM PlaneacionProgramaCiclos x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId;
  DELETE x FROM PlaneacionProgramaMenus x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId;
  DELETE x FROM PlaneacionProgramaGramajes x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId;
  DELETE x FROM PlaneacionProgramaModalidadPreparaciones x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId;
  DELETE r FROM PlaneacionProgramaModalidadGrupoRangosEdad r INNER JOIN PlaneacionProgramaModalidadGruposBeneficiarios g ON g.id=r.programaModalidadGrupoId INNER JOIN rm04_programas_objetivo o ON o.programaId=g.programaId;
  DELETE x FROM PlaneacionProgramaModalidadGruposBeneficiarios x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId;
  DELETE x FROM PlaneacionProgramaModalidades x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId;
  IF EXISTS(SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionRutasDistribucion') AND EXISTS(SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME='PlaneacionRutasDistribucionSedes') THEN
    DELETE x FROM PlaneacionRutasDistribucionSedes x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId;
    DELETE x FROM PlaneacionRutasDistribucion x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId;
  END IF;
  DELETE x FROM PlaneacionProgramaSedes x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId;
  DELETE x FROM PlaneacionProgramaInstituciones x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId;
  SELECT SUM(total) INTO totalPendiente FROM (
    SELECT COUNT(*) total FROM PlaneacionCoberturas c INNER JOIN rm04_programas_objetivo o ON o.programaId=c.programaId
    UNION ALL SELECT COUNT(*) FROM PlaneacionCoberturasHistorial c INNER JOIN rm04_programas_objetivo o ON o.programaId=c.programaId
    UNION ALL SELECT COUNT(*) FROM PlaneacionProgramaMenusPreparacionesConfirmaciones x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId
    UNION ALL SELECT COUNT(*) FROM PlaneacionProgramaMenusPreparacionesGramajes x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId
    UNION ALL SELECT COUNT(*) FROM PlaneacionProgramaMenusPreparacionesProductos x INNER JOIN PlaneacionProgramaMenusPreparaciones mp ON mp.id=x.menuPreparacionId INNER JOIN PlaneacionProgramaMenus m ON m.id=mp.menuId INNER JOIN rm04_programas_objetivo o ON o.programaId=m.programaId
    UNION ALL SELECT COUNT(*) FROM PlaneacionProgramaCiclosMenus x INNER JOIN PlaneacionProgramaCiclos c ON c.id=x.cicloId INNER JOIN rm04_programas_objetivo o ON o.programaId=c.programaId
    UNION ALL SELECT COUNT(*) FROM PlaneacionProgramaMenusPreparaciones x INNER JOIN PlaneacionProgramaMenus m ON m.id=x.menuId INNER JOIN rm04_programas_objetivo o ON o.programaId=m.programaId
    UNION ALL SELECT COUNT(*) FROM PlaneacionProgramaMenusModalidades x INNER JOIN PlaneacionProgramaMenus m ON m.id=x.menuId INNER JOIN rm04_programas_objetivo o ON o.programaId=m.programaId
    UNION ALL SELECT COUNT(*) FROM PlaneacionProgramaMenus m INNER JOIN rm04_programas_objetivo o ON o.programaId=m.programaId
    UNION ALL SELECT COUNT(*) FROM PlaneacionProgramaCiclos c INNER JOIN rm04_programas_objetivo o ON o.programaId=c.programaId
    UNION ALL SELECT COUNT(*) FROM PlaneacionProgramaGramajes x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId
    UNION ALL SELECT COUNT(*) FROM PlaneacionProgramaModalidadPreparaciones x INNER JOIN rm04_programas_objetivo o ON o.programaId=x.programaId
    UNION ALL SELECT COUNT(*) FROM PlaneacionProgramaModalidadGrupoRangosEdad r INNER JOIN PlaneacionProgramaModalidadGruposBeneficiarios g ON g.id=r.programaModalidadGrupoId INNER JOIN rm04_programas_objetivo o ON o.programaId=g.programaId
    UNION ALL SELECT COUNT(*) FROM PlaneacionProgramaModalidadGruposBeneficiarios g INNER JOIN rm04_programas_objetivo o ON o.programaId=g.programaId
    UNION ALL SELECT COUNT(*) FROM PlaneacionProgramaModalidades m INNER JOIN rm04_programas_objetivo o ON o.programaId=m.programaId
    UNION ALL SELECT COUNT(*) FROM PlaneacionProgramaSedes s INNER JOIN rm04_programas_objetivo o ON o.programaId=s.programaId
    UNION ALL SELECT COUNT(*) FROM PlaneacionProgramaInstituciones i INNER JOIN rm04_programas_objetivo o ON o.programaId=i.programaId
  ) pendientes;
  IF totalPendiente<>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RM-04: quedaron registros objetivo; se ejecutó ROLLBACK'; END IF;
  COMMIT;
  SELECT 'RM-04 limpieza confirmada: una única transacción protegida.' resultado;
END$$
DELIMITER ;
CALL rm04_limpieza_controlada();
DROP PROCEDURE rm04_limpieza_controlada;
