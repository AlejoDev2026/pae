-- Solo entorno local accionpo_pae. No contiene credenciales ni datos personales reales.
SET @u := (SELECT id FROM usuarios WHERE correo='test.rm0305@local.invalid' LIMIT 1);
INSERT INTO usuarios(nombre,telefono,correo,rol,contrasena,estado,tokenSesion)
SELECT 'TEST RM0305','0000000000','test.rm0305@local.invalid',1,'NO_USAR_EN_PRODUCCION',1,'TEST_RM0305_TOKEN'
WHERE @u IS NULL;
SET @u := (SELECT id FROM usuarios WHERE correo='test.rm0305@local.invalid' LIMIT 1);
SET @modalidad := (SELECT id FROM PlaneacionModalidadesAlimentarias WHERE estado=1 LIMIT 1);
SET @preparacion := (SELECT id FROM PlaneacionPreparaciones WHERE estado=1 LIMIT 1);
SET @producto := (SELECT id FROM ProductosCatalogo WHERE estado=1 LIMIT 1);
SET @grupo := (SELECT id FROM PlaneacionGruposBeneficiarios WHERE estado=1 LIMIT 1);
SET @unidad := (SELECT id FROM PlaneacionUnidadesMedida WHERE estado=1 LIMIT 1);
INSERT INTO PlaneacionProgramas(codigo,nombre,anioEscolar,fechaInicio,fechaFin,estado) SELECT 'TEST_RM0305','TEST RM0305',2030,'2030-01-01','2030-12-31',1 WHERE NOT EXISTS(SELECT 1 FROM PlaneacionProgramas WHERE codigo='TEST_RM0305');
SET @programa := (SELECT id FROM PlaneacionProgramas WHERE codigo='TEST_RM0305' LIMIT 1);
INSERT IGNORE INTO PlaneacionProgramaModalidades(programaId,modalidadId,estado,vigente,createdBy,updatedBy) VALUES(@programa,@modalidad,1,1,@u,@u);
SET @pm := (SELECT id FROM PlaneacionProgramaModalidades WHERE programaId=@programa AND modalidadId=@modalidad AND vigente=1 LIMIT 1);
INSERT IGNORE INTO PlaneacionProgramaModalidadPreparaciones(programaModalidadId,programaId,modalidadId,preparacionId,estado,vigente,createdBy,updatedBy) VALUES(@pm,@programa,@modalidad,@preparacion,1,1,@u,@u);
SET @pmp := (SELECT id FROM PlaneacionProgramaModalidadPreparaciones WHERE programaModalidadId=@pm AND preparacionId=@preparacion AND vigente=1 LIMIT 1);
INSERT IGNORE INTO PlaneacionProgramaMenus(programaModalidadId,programaId,modalidadId,codigo,nombre,estado,createdBy,updatedBy) VALUES(@pm,@programa,@modalidad,'TEST_RM0305','TEST RM0305',1,@u,@u);
SET @menu := (SELECT id FROM PlaneacionProgramaMenus WHERE codigo='TEST_RM0305' LIMIT 1);
INSERT IGNORE INTO PlaneacionProgramaMenusModalidades(menuId,programaModalidadId,programaId,modalidadId,estado,vigente,createdBy,updatedBy) VALUES(@menu,@pm,@programa,@modalidad,1,1,@u,@u);
SET @mm := (SELECT id FROM PlaneacionProgramaMenusModalidades WHERE menuId=@menu AND modalidadId=@modalidad AND vigente=1 LIMIT 1);
INSERT IGNORE INTO PlaneacionProgramaMenusPreparaciones(menuId,programaModalidadId,programaModalidadPreparacionId,preparacionId,estado,vigente,createdBy,updatedBy) VALUES(@menu,@pm,@pmp,@preparacion,1,1,@u,@u);
SET @mp := (SELECT id FROM PlaneacionProgramaMenusPreparaciones WHERE menuId=@menu AND preparacionId=@preparacion AND vigente=1 LIMIT 1);
INSERT IGNORE INTO PlaneacionProductosUnidadesGramaje(productoId,unidadMedidaId,createdBy,updatedBy) VALUES(@producto,@unidad,@u,@u);
INSERT IGNORE INTO PlaneacionProgramaMenusPreparacionesProductos(menuPreparacionId,menuId,productoId,estado,vigente,createdBy,updatedBy) VALUES(@mp,@menu,@producto,1,1,@u,@u);
SET @mpp := (SELECT id FROM PlaneacionProgramaMenusPreparacionesProductos WHERE menuPreparacionId=@mp AND productoId=@producto AND vigente=1 LIMIT 1);
-- Esta tabla no posee una llave única que impida repetir exactamente la misma
-- versión. Conservar únicamente el registro canónico del fixture y sus rangos;
-- nunca toca configuraciones de programas distintos a TEST_RM0305.
SET @pgBase := (SELECT MIN(id) FROM PlaneacionProgramaModalidadGruposBeneficiarios WHERE programaModalidadId=@pm AND programaId=@programa AND modalidadId=@modalidad AND grupoBeneficiarioId=@grupo);
DELETE r FROM PlaneacionProgramaModalidadGrupoRangosEdad r INNER JOIN PlaneacionProgramaModalidadGruposBeneficiarios pg ON pg.id=r.programaModalidadGrupoId LEFT JOIN PlaneacionProgramaMenusPreparacionesGramajes g ON g.programaModalidadGrupoId=pg.id WHERE pg.programaModalidadId=@pm AND pg.programaId=@programa AND pg.modalidadId=@modalidad AND pg.grupoBeneficiarioId=@grupo AND pg.id<>@pgBase AND g.id IS NULL;
DELETE pg FROM PlaneacionProgramaModalidadGruposBeneficiarios pg LEFT JOIN PlaneacionProgramaMenusPreparacionesGramajes g ON g.programaModalidadGrupoId=pg.id WHERE pg.programaModalidadId=@pm AND pg.programaId=@programa AND pg.modalidadId=@modalidad AND pg.grupoBeneficiarioId=@grupo AND pg.id<>@pgBase AND g.id IS NULL;
UPDATE PlaneacionProgramaModalidadGruposBeneficiarios SET vigenciaDesde='2030-01-01',vigenciaHasta=NULL,fechaReferenciaEdad='2030-01-01',estado=1,cancelada=0,vigente=1,updatedBy=@u,updatedAt=NOW() WHERE id=@pgBase;
SET @pgConservado := (SELECT MIN(id) FROM PlaneacionProgramaModalidadGruposBeneficiarios WHERE programaModalidadId=@pm AND programaId=@programa AND modalidadId=@modalidad AND grupoBeneficiarioId=@grupo AND vigenciaDesde='2030-01-01' AND vigenciaHasta IS NULL AND estado=1 AND cancelada=0 AND vigente=1);
DELETE r FROM PlaneacionProgramaModalidadGrupoRangosEdad r INNER JOIN PlaneacionProgramaModalidadGruposBeneficiarios pg ON pg.id=r.programaModalidadGrupoId WHERE pg.programaModalidadId=@pm AND pg.programaId=@programa AND pg.modalidadId=@modalidad AND pg.grupoBeneficiarioId=@grupo AND pg.vigenciaDesde='2030-01-01' AND pg.vigenciaHasta IS NULL AND pg.estado=1 AND pg.cancelada=0 AND pg.vigente=1 AND pg.id<>@pgConservado;
DELETE FROM PlaneacionProgramaModalidadGruposBeneficiarios WHERE programaModalidadId=@pm AND programaId=@programa AND modalidadId=@modalidad AND grupoBeneficiarioId=@grupo AND vigenciaDesde='2030-01-01' AND vigenciaHasta IS NULL AND estado=1 AND cancelada=0 AND vigente=1 AND id<>@pgConservado;
INSERT INTO PlaneacionProgramaModalidadGruposBeneficiarios(programaModalidadId,programaId,modalidadId,grupoBeneficiarioId,grupoCodigo,grupoNombre,vigenciaDesde,vigenciaHasta,fechaReferenciaEdad,estado,cancelada,vigente,createdBy,updatedBy) SELECT @pm,@programa,@modalidad,@grupo,codigo,nombre,'2030-01-01',NULL,'2030-01-01',1,0,1,@u,@u FROM PlaneacionGruposBeneficiarios WHERE id=@grupo AND NOT EXISTS(SELECT 1 FROM PlaneacionProgramaModalidadGruposBeneficiarios pg WHERE pg.programaModalidadId=@pm AND pg.programaId=@programa AND pg.modalidadId=@modalidad AND pg.grupoBeneficiarioId=@grupo AND pg.vigenciaDesde='2030-01-01' AND pg.vigenciaHasta IS NULL AND pg.estado=1 AND pg.cancelada=0 AND pg.vigente=1);
SET @pg := (SELECT id FROM PlaneacionProgramaModalidadGruposBeneficiarios WHERE programaModalidadId=@pm AND programaId=@programa AND modalidadId=@modalidad AND grupoBeneficiarioId=@grupo AND vigenciaDesde='2030-01-01' AND vigenciaHasta IS NULL AND estado=1 AND cancelada=0 AND vigente=1 ORDER BY id LIMIT 1);
INSERT IGNORE INTO PlaneacionProgramaModalidadGrupoRangosEdad(programaModalidadGrupoId,edadMinima,edadMaxima,createdBy,updatedBy) VALUES(@pg,5,10,@u,@u);
SELECT @u usuarioId,@programa programaId,@menu menuId,@mp menuPreparacionId,@mm menuModalidadId,@mpp menuPreparacionProductoId,@pg programaModalidadGrupoId;
