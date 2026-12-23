-- DSP-01 | Generacion de despachos de Planeacion Alimentaria.
-- Base autorizada: accionpo_pae. Identificadores de tabla totalmente calificados.
-- No ejecutar en produccion sin respaldo y autorizacion.
USE `accionpo_pae`;

-- Ejecutar el archivo completo. Si ocurre un error, DETENERSE; DDL no es atomico.
DELIMITER $$
CREATE PROCEDURE `accionpo_pae`.`dsp01_crear_v1`()
BEGIN
 IF @@foreign_key_checks <> 1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='DSP-01: activar foreign_key_checks'; END IF;
 IF (SELECT COUNT(*) FROM `information_schema`.`TABLES` WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN ('PlaneacionProgramas', 'PlaneacionProgramaModalidades', 'PlaneacionModalidadesAlimentarias', 'PlaneacionRutasDistribucion', 'PlaneacionRutasDistribucionSedes', 'PlaneacionProgramaSedes', 'PlaneacionProgramaInstituciones', 'PlaneacionSedesEducativas', 'PlaneacionInstitucionesEducativas', 'PlaneacionMunicipios', 'PlaneacionProgramaSedesJornadasModalidades', 'PlaneacionProgramaSedeJornadaModalidadGrupos', 'PlaneacionProgramaModalidadGruposBeneficiarios', 'PlaneacionGruposBeneficiarios', 'PlaneacionJornadasAlimentarias', 'PlaneacionCoberturas', 'PlaneacionProgramaCalendarioMenus', 'PlaneacionProgramaMenus', 'PlaneacionProgramaMenusModalidades', 'PlaneacionProgramaMenusPreparaciones', 'PlaneacionPreparaciones', 'PlaneacionProgramaMenusPreparacionesProductos', 'PlaneacionProgramaMenusPreparacionesGramajes', 'PlaneacionProgramaMenusPreparacionesConfirmaciones', 'PlaneacionProductosUnidadesGramaje', 'PlaneacionUnidadesMedida', 'ProductosCatalogo', 'usuarios') AND ENGINE='InnoDB') <> 28 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='DSP-01: fuentes faltantes o motores incompatibles'; END IF;
 IF EXISTS (SELECT 1 FROM (
  SELECT 'PlaneacionProgramas' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramas' AS tabla, 'codigo' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 40 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramas' AS tabla, 'nombre' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 160 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramas' AS tabla, 'anioEscolar' AS columna, 'smallint' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramas' AS tabla, 'fechaInicio' AS columna, 'date' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramas' AS tabla, 'fechaFin' AS columna, 'date' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramas' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaModalidades' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaModalidades' AS tabla, 'programaId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaModalidades' AS tabla, 'modalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaModalidades' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaModalidades' AS tabla, 'vigente' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionModalidadesAlimentarias' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionModalidadesAlimentarias' AS tabla, 'codigo' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 40 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionModalidadesAlimentarias' AS tabla, 'nombre' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 160 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionModalidadesAlimentarias' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionRutasDistribucion' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionRutasDistribucion' AS tabla, 'programaId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionRutasDistribucion' AS tabla, 'codigo' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 40 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionRutasDistribucion' AS tabla, 'nombre' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 160 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionRutasDistribucion' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionRutasDistribucionSedes' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionRutasDistribucionSedes' AS tabla, 'rutaId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionRutasDistribucionSedes' AS tabla, 'programaId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionRutasDistribucionSedes' AS tabla, 'programaSedeId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionRutasDistribucionSedes' AS tabla, 'sedeId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionRutasDistribucionSedes' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionRutasDistribucionSedes' AS tabla, 'vigente' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedes' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedes' AS tabla, 'programaInstitucionId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedes' AS tabla, 'programaId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedes' AS tabla, 'institucionId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedes' AS tabla, 'sedeId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedes' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedes' AS tabla, 'vigente' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaInstituciones' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaInstituciones' AS tabla, 'programaId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaInstituciones' AS tabla, 'institucionId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaInstituciones' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaInstituciones' AS tabla, 'vigente' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionSedesEducativas' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionSedesEducativas' AS tabla, 'nombre' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 200 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionSedesEducativas' AS tabla, 'codigoDane' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 50 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionSedesEducativas' AS tabla, 'codigoInterface' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 50 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionSedesEducativas' AS tabla, 'municipioId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionSedesEducativas' AS tabla, 'tipoZona' AS columna, 'enum' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionSedesEducativas' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionInstitucionesEducativas' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionInstitucionesEducativas' AS tabla, 'nombre' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 200 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionInstitucionesEducativas' AS tabla, 'codigoDane' AS columna, 'char' AS tipo, 0 AS unsigned_esperado, 12 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionInstitucionesEducativas' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionMunicipios' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionMunicipios' AS tabla, 'nombre' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 120 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionMunicipios' AS tabla, 'codigoDane' AS columna, 'char' AS tipo, 0 AS unsigned_esperado, 5 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionMunicipios' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedesJornadasModalidades' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedesJornadasModalidades' AS tabla, 'programaSedeId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedesJornadasModalidades' AS tabla, 'programaId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedesJornadasModalidades' AS tabla, 'sedeId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedesJornadasModalidades' AS tabla, 'jornadaId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedesJornadasModalidades' AS tabla, 'programaModalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedesJornadasModalidades' AS tabla, 'modalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedesJornadasModalidades' AS tabla, 'vigenciaDesde' AS columna, 'date' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedesJornadasModalidades' AS tabla, 'vigenciaHasta' AS columna, 'date' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedesJornadasModalidades' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedesJornadasModalidades' AS tabla, 'vigente' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedeJornadaModalidadGrupos' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedeJornadaModalidadGrupos' AS tabla, 'programaSedeJornadaModalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedeJornadaModalidadGrupos' AS tabla, 'programaSedeId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedeJornadaModalidadGrupos' AS tabla, 'programaModalidadGrupoId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedeJornadaModalidadGrupos' AS tabla, 'programaModalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedeJornadaModalidadGrupos' AS tabla, 'programaId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedeJornadaModalidadGrupos' AS tabla, 'sedeId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedeJornadaModalidadGrupos' AS tabla, 'jornadaId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedeJornadaModalidadGrupos' AS tabla, 'modalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedeJornadaModalidadGrupos' AS tabla, 'grupoBeneficiarioId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedeJornadaModalidadGrupos' AS tabla, 'gradoMinimo' AS columna, 'smallint' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedeJornadaModalidadGrupos' AS tabla, 'gradoMaximo' AS columna, 'smallint' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedeJornadaModalidadGrupos' AS tabla, 'vigenciaDesde' AS columna, 'date' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedeJornadaModalidadGrupos' AS tabla, 'vigenciaHasta' AS columna, 'date' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedeJornadaModalidadGrupos' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaSedeJornadaModalidadGrupos' AS tabla, 'vigente' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaModalidadGruposBeneficiarios' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaModalidadGruposBeneficiarios' AS tabla, 'programaModalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaModalidadGruposBeneficiarios' AS tabla, 'programaId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaModalidadGruposBeneficiarios' AS tabla, 'modalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaModalidadGruposBeneficiarios' AS tabla, 'grupoBeneficiarioId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaModalidadGruposBeneficiarios' AS tabla, 'grupoCodigo' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 40 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaModalidadGruposBeneficiarios' AS tabla, 'grupoNombre' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 160 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaModalidadGruposBeneficiarios' AS tabla, 'vigenciaDesde' AS columna, 'date' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaModalidadGruposBeneficiarios' AS tabla, 'vigenciaHasta' AS columna, 'date' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaModalidadGruposBeneficiarios' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaModalidadGruposBeneficiarios' AS tabla, 'cancelada' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaModalidadGruposBeneficiarios' AS tabla, 'vigente' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionGruposBeneficiarios' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionGruposBeneficiarios' AS tabla, 'codigo' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 40 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionGruposBeneficiarios' AS tabla, 'nombre' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 160 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionGruposBeneficiarios' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionJornadasAlimentarias' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionJornadasAlimentarias' AS tabla, 'codigo' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 40 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionJornadasAlimentarias' AS tabla, 'nombre' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 160 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionJornadasAlimentarias' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionCoberturas' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionCoberturas' AS tabla, 'programaId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionCoberturas' AS tabla, 'sedeId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionCoberturas' AS tabla, 'programaSedeJornadaModalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionCoberturas' AS tabla, 'modalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionCoberturas' AS tabla, 'jornadaId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionCoberturas' AS tabla, 'grupoBeneficiarioId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionCoberturas' AS tabla, 'programaSedeJornadaModalidadGrupoId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionCoberturas' AS tabla, 'cantidad' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionCoberturas' AS tabla, 'version' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionCoberturas' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionCoberturas' AS tabla, 'vigente' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionCoberturas' AS tabla, 'updatedAt' AS columna, 'datetime' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaCalendarioMenus' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaCalendarioMenus' AS tabla, 'programaId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaCalendarioMenus' AS tabla, 'programaModalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaCalendarioMenus' AS tabla, 'modalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaCalendarioMenus' AS tabla, 'fecha' AS columna, 'date' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaCalendarioMenus' AS tabla, 'menuId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaCalendarioMenus' AS tabla, 'menuModalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaCalendarioMenus' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaCalendarioMenus' AS tabla, 'vigente' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenus' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenus' AS tabla, 'programaId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenus' AS tabla, 'codigo' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 50 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenus' AS tabla, 'nombre' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 160 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenus' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusModalidades' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusModalidades' AS tabla, 'menuId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusModalidades' AS tabla, 'programaModalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusModalidades' AS tabla, 'programaId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusModalidades' AS tabla, 'modalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusModalidades' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusModalidades' AS tabla, 'vigente' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparaciones' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparaciones' AS tabla, 'menuId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparaciones' AS tabla, 'preparacionId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparaciones' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparaciones' AS tabla, 'vigente' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionPreparaciones' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionPreparaciones' AS tabla, 'nombre' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 180 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionPreparaciones' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesProductos' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesProductos' AS tabla, 'menuPreparacionId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesProductos' AS tabla, 'menuId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesProductos' AS tabla, 'productoId' AS columna, 'int' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesProductos' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesProductos' AS tabla, 'vigente' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesGramajes' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesGramajes' AS tabla, 'gramajeOrigenId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesGramajes' AS tabla, 'menuId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesGramajes' AS tabla, 'menuPreparacionId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesGramajes' AS tabla, 'menuPreparacionProductoId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesGramajes' AS tabla, 'productoId' AS columna, 'int' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesGramajes' AS tabla, 'menuModalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesGramajes' AS tabla, 'programaModalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesGramajes' AS tabla, 'programaId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesGramajes' AS tabla, 'modalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesGramajes' AS tabla, 'programaModalidadGrupoId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesGramajes' AS tabla, 'grupoBeneficiarioId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesGramajes' AS tabla, 'cantidadBrutaPorBeneficiario' AS columna, 'decimal' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, 20 AS precision_esperada, 9 AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesConfirmaciones' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesConfirmaciones' AS tabla, 'menuId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesConfirmaciones' AS tabla, 'menuPreparacionId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesConfirmaciones' AS tabla, 'menuModalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesConfirmaciones' AS tabla, 'programaModalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesConfirmaciones' AS tabla, 'programaId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesConfirmaciones' AS tabla, 'modalidadId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesConfirmaciones' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesConfirmaciones' AS tabla, 'vigente' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesConfirmaciones' AS tabla, 'confirmadaAt' AS columna, 'datetime' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesConfirmaciones' AS tabla, 'configuracionHash' AS columna, 'char' AS tipo, 0 AS unsigned_esperado, 64 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProgramaMenusPreparacionesConfirmaciones' AS tabla, 'configuracionConfirmada' AS columna, 'longtext' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProductosUnidadesGramaje' AS tabla, 'productoId' AS columna, 'int' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionProductosUnidadesGramaje' AS tabla, 'unidadMedidaId' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionUnidadesMedida' AS tabla, 'id' AS columna, 'int' AS tipo, 1 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionUnidadesMedida' AS tabla, 'codigo' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 20 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionUnidadesMedida' AS tabla, 'nombre' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 100 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionUnidadesMedida' AS tabla, 'simbolo' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 20 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionUnidadesMedida' AS tabla, 'dimension' AS columna, 'enum' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'PlaneacionUnidadesMedida' AS tabla, 'factorBase' AS columna, 'decimal' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, 20 AS precision_esperada, 9 AS escala
  UNION ALL SELECT 'PlaneacionUnidadesMedida' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'ProductosCatalogo' AS tabla, 'id' AS columna, 'int' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'ProductosCatalogo' AS tabla, 'codigo' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 30 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'ProductosCatalogo' AS tabla, 'descripcion' AS columna, 'varchar' AS tipo, 0 AS unsigned_esperado, 255 AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'ProductosCatalogo' AS tabla, 'estado' AS columna, 'tinyint' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
  UNION ALL SELECT 'usuarios' AS tabla, 'id' AS columna, 'int' AS tipo, 0 AS unsigned_esperado, NULL AS longitud, NULL AS precision_esperada, NULL AS escala
) e
LEFT JOIN `information_schema`.`COLUMNS` c ON c.TABLE_SCHEMA='accionpo_pae' AND c.TABLE_NAME=e.tabla AND c.COLUMN_NAME=e.columna WHERE NOT (c.COLUMN_NAME IS NOT NULL AND c.DATA_TYPE=e.tipo
  AND (e.tipo NOT IN ('tinyint','smallint','int','bigint') OR (LOCATE('unsigned',LOWER(c.COLUMN_TYPE))>0)=e.unsigned_esperado)
  AND (e.longitud IS NULL OR c.CHARACTER_MAXIMUM_LENGTH=e.longitud)
  AND (e.precision_esperada IS NULL OR (c.NUMERIC_PRECISION=e.precision_esperada AND c.NUMERIC_SCALE=e.escala)))) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='DSP-01: columnas fuente incompatibles'; END IF;
 IF EXISTS (SELECT 1 FROM `information_schema`.`TABLES` WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN ('PlaneacionDespachosGenerados', 'PlaneacionDespachosGeneradosRutas', 'PlaneacionDespachosGeneradosSedes', 'PlaneacionDespachosGeneradosConsumos', 'PlaneacionDespachosGeneradosConsumoPreparaciones', 'PlaneacionDespachosGeneradosDetallesNutricionales', 'PlaneacionDespachosGeneradosSedeProductosComerciales', 'PlaneacionDespachosGeneradosSedeProductos', 'PlaneacionDespachosGeneradosHistorial')) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='DSP-01: objetos existentes; verificar, no sobrescribir'; END IF;
 CREATE TABLE `accionpo_pae`.`PlaneacionDespachosGenerados` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `codigo` VARCHAR(50) NOT NULL,
  `programaId` INT UNSIGNED NOT NULL,
  `programaModalidadId` INT UNSIGNED NOT NULL,
  `modalidadId` INT UNSIGNED NOT NULL,
  `programaCodigo` VARCHAR(40) NOT NULL,
  `programaNombre` VARCHAR(160) NOT NULL,
  `anioEscolar` SMALLINT UNSIGNED NOT NULL,
  `modalidadCodigo` VARCHAR(40) NOT NULL,
  `modalidadNombre` VARCHAR(160) NOT NULL,
  `descripcion` TEXT NULL,
  `fechaDespacho` DATE NOT NULL,
  `fechaRequerida` DATE NULL,
  `fechaConsumoDesde` DATE NOT NULL,
  `fechaConsumoHasta` DATE NOT NULL,
  `estadoProceso` ENUM('GENERADO','PREPARADO','ANULADO') NOT NULL DEFAULT 'GENERADO',
  `estadoConversion` ENUM('PENDIENTE','COMPLETA') NOT NULL DEFAULT 'PENDIENTE',
  `tokenIdempotencia` CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `hashGeneracion` CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `parametrosGeneracion` LONGTEXT NOT NULL,
  `generadoAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `generadoBy` INT NOT NULL,
  `anuladoAt` DATETIME NULL,
  `anuladoBy` INT NULL,
  `motivoAnulacion` VARCHAR(500) NULL,
  `version` INT UNSIGNED NOT NULL DEFAULT 1,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `createdBy` INT NOT NULL,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `updatedBy` INT NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_DSP01_codigo (codigo),
  UNIQUE KEY uq_DSP01_token (generadoBy, programaId, tokenIdempotencia),
  UNIQUE KEY uq_DSP01_contexto (id, programaId, programaModalidadId, modalidadId),
  KEY idx_DSP01_programa_estado (programaId, estadoProceso, fechaDespacho, id),
  CONSTRAINT `chk_DSP01_fechas` CHECK (fechaConsumoDesde <= fechaConsumoHasta),
  CONSTRAINT `chk_DSP01_hash` CHECK (hashGeneracion REGEXP '^[0-9a-f]{64}$'),
  CONSTRAINT `chk_DSP01_json_param` CHECK (JSON_VALID(parametrosGeneracion)),
  CONSTRAINT `chk_DSP01_version` CHECK (version > 0),
  CONSTRAINT `chk_DSP01_anulado` CHECK ((estadoProceso = 'ANULADO' AND anuladoAt IS NOT NULL AND anuladoBy IS NOT NULL AND motivoAnulacion IS NOT NULL AND CHAR_LENGTH(TRIM(motivoAnulacion)) > 0) OR (estadoProceso <> 'ANULADO' AND anuladoAt IS NULL AND anuladoBy IS NULL AND motivoAnulacion IS NULL))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='PAE DSP-01 v1';
 CREATE TABLE `accionpo_pae`.`PlaneacionDespachosGeneradosRutas` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `despachoId` INT UNSIGNED NOT NULL,
  `rutaOrigenId` INT UNSIGNED NOT NULL,
  `rutaCodigo` VARCHAR(40) NOT NULL,
  `rutaNombre` VARCHAR(160) NOT NULL,
  `tipoSeleccion` ENUM('COMPLETA','PARCIAL') NOT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_DSP01_ruta_id (id, despachoId),
  UNIQUE KEY uq_DSP01_ruta_origen (despachoId, rutaOrigenId),
  CONSTRAINT `fk_DSP01_ruta_despacho` FOREIGN KEY (despachoId) REFERENCES `accionpo_pae`.`PlaneacionDespachosGenerados` (id) ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='PAE DSP-01 v1';
 CREATE TABLE `accionpo_pae`.`PlaneacionDespachosGeneradosSedes` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `despachoId` INT UNSIGNED NOT NULL,
  `despachoRutaId` INT UNSIGNED NULL,
  `rutaSedeOrigenId` INT UNSIGNED NULL,
  `sedeOrigenId` INT UNSIGNED NOT NULL,
  `programaSedeOrigenId` INT UNSIGNED NOT NULL,
  `institucionOrigenId` INT UNSIGNED NOT NULL,
  `municipioOrigenId` INT UNSIGNED NOT NULL,
  `sedeNombre` VARCHAR(200) NOT NULL,
  `sedeCodigoDane` VARCHAR(50) NULL,
  `sedeCodigoInterface` VARCHAR(50) NULL,
  `institucionNombre` VARCHAR(200) NOT NULL,
  `institucionCodigoDane` CHAR(12) NULL,
  `municipioNombre` VARCHAR(120) NOT NULL,
  `municipioCodigoDane` CHAR(5) NOT NULL,
  `tipoZona` ENUM('RURAL','URBANO') NOT NULL,
  `observacion` VARCHAR(1000) NULL,
  `estadoRegistro` ENUM('ACTIVO','RETIRADO') NOT NULL DEFAULT 'ACTIVO',
  `retiradoAt` DATETIME NULL,
  `retiradoBy` INT NULL,
  `motivoRetiro` VARCHAR(500) NULL,
  `version` INT UNSIGNED NOT NULL DEFAULT 1,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `createdBy` INT NOT NULL,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `updatedBy` INT NOT NULL,
  CONSTRAINT `chk_DSP01_sede_retiro` CHECK ((estadoRegistro = 'ACTIVO' AND retiradoAt IS NULL AND retiradoBy IS NULL AND motivoRetiro IS NULL) OR (estadoRegistro = 'RETIRADO' AND retiradoAt IS NOT NULL AND retiradoBy IS NOT NULL AND motivoRetiro IS NOT NULL AND CHAR_LENGTH(TRIM(motivoRetiro)) > 0)),
  CONSTRAINT `chk_DSP01_sede_version` CHECK (version > 0),
  PRIMARY KEY (id),
  UNIQUE KEY uq_DSP01_sede_id (id, despachoId),
  UNIQUE KEY uq_DSP01_sede_ref (id, despachoId, sedeOrigenId),
  UNIQUE KEY uq_DSP01_sede_origen (despachoId, sedeOrigenId),
  KEY idx_DSP01_sede_ruta (despachoRutaId, despachoId),
  CONSTRAINT `fk_DSP01_sede_despacho` FOREIGN KEY (despachoId) REFERENCES `accionpo_pae`.`PlaneacionDespachosGenerados` (id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT `fk_DSP01_sede_ruta` FOREIGN KEY (despachoRutaId, despachoId) REFERENCES `accionpo_pae`.`PlaneacionDespachosGeneradosRutas` (id, despachoId) ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT `chk_DSP01_sede_ruta_par` CHECK ((despachoRutaId IS NULL AND rutaSedeOrigenId IS NULL) OR (despachoRutaId IS NOT NULL AND rutaSedeOrigenId IS NOT NULL))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='PAE DSP-01 v1';
 CREATE TABLE `accionpo_pae`.`PlaneacionDespachosGeneradosConsumos` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `despachoId` INT UNSIGNED NOT NULL,
  `despachoSedeId` INT UNSIGNED NOT NULL,
  `programaId` INT UNSIGNED NOT NULL,
  `programaModalidadId` INT UNSIGNED NOT NULL,
  `modalidadId` INT UNSIGNED NOT NULL,
  `sedeOrigenId` INT UNSIGNED NOT NULL,
  `fechaConsumo` DATE NOT NULL,
  `jornadaId` INT UNSIGNED NOT NULL,
  `jornadaCodigo` VARCHAR(40) NOT NULL,
  `jornadaNombre` VARCHAR(160) NOT NULL,
  `grupoBeneficiarioId` INT UNSIGNED NOT NULL,
  `grupoCodigo` VARCHAR(40) NOT NULL,
  `grupoNombre` VARCHAR(160) NOT NULL,
  `programaModalidadGrupoOrigenId` INT UNSIGNED NOT NULL,
  `programaSedeJornadaModalidadOrigenId` INT UNSIGNED NOT NULL,
  `programaSedeJornadaGrupoOrigenId` INT UNSIGNED NOT NULL,
  `gradoMinimo` SMALLINT UNSIGNED NULL,
  `gradoMaximo` SMALLINT UNSIGNED NULL,
  `coberturaOrigenId` INT UNSIGNED NOT NULL,
  `coberturaOrigenVersion` INT UNSIGNED NOT NULL,
  `coberturaOriginal` INT UNSIGNED NOT NULL,
  `coberturaAjustada` INT UNSIGNED NOT NULL,
  `calendarioOrigenId` INT UNSIGNED NOT NULL,
  `menuOrigenId` INT UNSIGNED NOT NULL,
  `menuModalidadOrigenId` INT UNSIGNED NOT NULL,
  `menuCodigo` VARCHAR(50) NOT NULL,
  `menuNombre` VARCHAR(160) NOT NULL,
  `estadoRegistro` ENUM('ACTIVO','RETIRADO') NOT NULL DEFAULT 'ACTIVO',
  `retiradoAt` DATETIME NULL,
  `retiradoBy` INT NULL,
  `motivoRetiro` VARCHAR(500) NULL,
  `version` INT UNSIGNED NOT NULL DEFAULT 1,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `createdBy` INT NOT NULL,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `updatedBy` INT NOT NULL,
  CONSTRAINT `chk_DSP01_consumo_retiro` CHECK ((estadoRegistro = 'ACTIVO' AND retiradoAt IS NULL AND retiradoBy IS NULL AND motivoRetiro IS NULL) OR (estadoRegistro = 'RETIRADO' AND retiradoAt IS NOT NULL AND retiradoBy IS NOT NULL AND motivoRetiro IS NOT NULL AND CHAR_LENGTH(TRIM(motivoRetiro)) > 0)),
  CONSTRAINT `chk_DSP01_consumo_version` CHECK (version > 0),
  PRIMARY KEY (id),
  UNIQUE KEY uq_DSP01_consumo_id (id, despachoId, despachoSedeId),
  UNIQUE KEY uq_DSP01_consumo (despachoSedeId, fechaConsumo, modalidadId, jornadaId, grupoBeneficiarioId),
  KEY idx_DSP01_consumo_coincide (programaId, sedeOrigenId, fechaConsumo, modalidadId, jornadaId, grupoBeneficiarioId, estadoRegistro),
  KEY idx_DSP01_consumo_contexto (despachoId, programaId, programaModalidadId, modalidadId),
  KEY idx_DSP01_consumo_sede (despachoSedeId, despachoId, sedeOrigenId),
  CONSTRAINT `fk_DSP01_consumo_contexto` FOREIGN KEY (despachoId, programaId, programaModalidadId, modalidadId) REFERENCES `accionpo_pae`.`PlaneacionDespachosGenerados` (id, programaId, programaModalidadId, modalidadId) ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT `fk_DSP01_consumo_sede` FOREIGN KEY (despachoSedeId, despachoId, sedeOrigenId) REFERENCES `accionpo_pae`.`PlaneacionDespachosGeneradosSedes` (id, despachoId, sedeOrigenId) ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT `chk_DSP01_consumo_grados` CHECK ((gradoMinimo IS NULL AND gradoMaximo IS NULL) OR (gradoMinimo IS NOT NULL AND gradoMaximo IS NOT NULL AND gradoMinimo <= gradoMaximo)),
  CONSTRAINT `chk_DSP01_cobertura_version` CHECK (coberturaOrigenVersion > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='PAE DSP-01 v1';
 CREATE TABLE `accionpo_pae`.`PlaneacionDespachosGeneradosConsumoPreparaciones` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `despachoId` INT UNSIGNED NOT NULL,
  `despachoSedeId` INT UNSIGNED NOT NULL,
  `consumoId` BIGINT UNSIGNED NOT NULL,
  `menuPreparacionOrigenId` INT UNSIGNED NOT NULL,
  `preparacionOrigenId` INT UNSIGNED NOT NULL,
  `preparacionNombre` VARCHAR(180) NOT NULL,
  `confirmacionOrigenId` INT UNSIGNED NOT NULL,
  `confirmacionHash` CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `confirmadaAt` DATETIME NOT NULL,
  `configuracionConfirmada` LONGTEXT NOT NULL,
  `estadoRegistro` ENUM('ACTIVO','RETIRADO') NOT NULL DEFAULT 'ACTIVO',
  `retiradoAt` DATETIME NULL,
  `retiradoBy` INT NULL,
  `motivoRetiro` VARCHAR(500) NULL,
  `version` INT UNSIGNED NOT NULL DEFAULT 1,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `createdBy` INT NOT NULL,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `updatedBy` INT NOT NULL,
  CONSTRAINT `chk_DSP01_prep_retiro` CHECK ((estadoRegistro = 'ACTIVO' AND retiradoAt IS NULL AND retiradoBy IS NULL AND motivoRetiro IS NULL) OR (estadoRegistro = 'RETIRADO' AND retiradoAt IS NOT NULL AND retiradoBy IS NOT NULL AND motivoRetiro IS NOT NULL AND CHAR_LENGTH(TRIM(motivoRetiro)) > 0)),
  CONSTRAINT `chk_DSP01_prep_version` CHECK (version > 0),
  PRIMARY KEY (id),
  UNIQUE KEY uq_DSP01_prep_id (id, despachoId, despachoSedeId, consumoId),
  UNIQUE KEY uq_DSP01_prep (consumoId, menuPreparacionOrigenId),
  KEY idx_DSP01_prep_consumo (consumoId, despachoId, despachoSedeId),
  CONSTRAINT `fk_DSP01_prep_consumo` FOREIGN KEY (consumoId, despachoId, despachoSedeId) REFERENCES `accionpo_pae`.`PlaneacionDespachosGeneradosConsumos` (id, despachoId, despachoSedeId) ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT `chk_DSP01_prep_hash` CHECK (confirmacionHash REGEXP '^[0-9a-f]{64}$'),
  CONSTRAINT `chk_DSP01_prep_snapshot` CHECK (JSON_VALID(configuracionConfirmada))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='PAE DSP-01 v1';
 CREATE TABLE `accionpo_pae`.`PlaneacionDespachosGeneradosDetallesNutricionales` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `despachoId` INT UNSIGNED NOT NULL,
  `despachoSedeId` INT UNSIGNED NOT NULL,
  `consumoId` BIGINT UNSIGNED NOT NULL,
  `consumoPreparacionId` BIGINT UNSIGNED NOT NULL,
  `menuPreparacionProductoOrigenId` INT UNSIGNED NOT NULL,
  `gramajeOrigenId` INT UNSIGNED NOT NULL,
  `productoOrigenId` INT NOT NULL,
  `productoCodigo` VARCHAR(30) NOT NULL,
  `productoNombre` VARCHAR(255) NOT NULL,
  `unidadNutricionalId` INT UNSIGNED NOT NULL,
  `unidadCodigo` VARCHAR(20) NOT NULL,
  `unidadNombre` VARCHAR(100) NOT NULL,
  `unidadSimbolo` VARCHAR(20) NOT NULL,
  `unidadDimension` ENUM('MASA','VOLUMEN','CANTIDAD') NOT NULL,
  `factorBase` DECIMAL(20,9) NOT NULL,
  `cantidadBrutaPorBeneficiario` DECIMAL(20,9) NOT NULL,
  `coberturaOriginalAplicada` INT UNSIGNED NOT NULL,
  `coberturaRecalculadaAplicada` INT UNSIGNED NOT NULL,
  `necesidadNutricionalOriginal` DECIMAL(38,9) NOT NULL,
  `necesidadNutricionalRecalculada` DECIMAL(38,9) NOT NULL,
  `estadoRegistro` ENUM('ACTIVO','RETIRADO') NOT NULL DEFAULT 'ACTIVO',
  `retiradoAt` DATETIME NULL,
  `retiradoBy` INT NULL,
  `motivoRetiro` VARCHAR(500) NULL,
  `version` INT UNSIGNED NOT NULL DEFAULT 1,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `createdBy` INT NOT NULL,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `updatedBy` INT NOT NULL,
  CONSTRAINT `chk_DSP01_detalle_retiro` CHECK ((estadoRegistro = 'ACTIVO' AND retiradoAt IS NULL AND retiradoBy IS NULL AND motivoRetiro IS NULL) OR (estadoRegistro = 'RETIRADO' AND retiradoAt IS NOT NULL AND retiradoBy IS NOT NULL AND motivoRetiro IS NOT NULL AND CHAR_LENGTH(TRIM(motivoRetiro)) > 0)),
  CONSTRAINT `chk_DSP01_detalle_version` CHECK (version > 0),
  PRIMARY KEY (id),
  UNIQUE KEY uq_DSP01_detalle (consumoPreparacionId, menuPreparacionProductoOrigenId),
  KEY idx_DSP01_detalle_producto (despachoSedeId, productoOrigenId, unidadNutricionalId),
  KEY idx_DSP01_detalle_prep (consumoPreparacionId, despachoId, despachoSedeId, consumoId),
  CONSTRAINT `fk_DSP01_detalle_prep` FOREIGN KEY (consumoPreparacionId, despachoId, despachoSedeId, consumoId) REFERENCES `accionpo_pae`.`PlaneacionDespachosGeneradosConsumoPreparaciones` (id, despachoId, despachoSedeId, consumoId) ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT `chk_DSP01_detalle_factor` CHECK (factorBase > 0),
  CONSTRAINT `chk_DSP01_detalle_cantidades` CHECK (cantidadBrutaPorBeneficiario >= 0 AND necesidadNutricionalOriginal = cantidadBrutaPorBeneficiario * coberturaOriginalAplicada AND necesidadNutricionalRecalculada = cantidadBrutaPorBeneficiario * coberturaRecalculadaAplicada)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='PAE DSP-01 v1';
 CREATE TABLE `accionpo_pae`.`PlaneacionDespachosGeneradosSedeProductosComerciales` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `despachoId` INT UNSIGNED NOT NULL,
  `despachoSedeId` INT UNSIGNED NOT NULL,
  `productoComercialId` INT NOT NULL,
  `productoCodigo` VARCHAR(30) NOT NULL,
  `productoNombre` VARCHAR(255) NOT NULL,
  `presentacionOrigenId` INT UNSIGNED NOT NULL,
  `presentacionNombre` VARCHAR(160) NOT NULL,
  `unidadSalidaId` INT UNSIGNED NOT NULL,
  `unidadSalidaCodigo` VARCHAR(20) NOT NULL,
  `unidadSalidaNombre` VARCHAR(100) NOT NULL,
  `tipoCantidadSalida` ENUM('ENTERA','DECIMAL') NOT NULL,
  `cantidadExactaOriginal` DECIMAL(48,18) NOT NULL,
  `cantidadRedondeadaOriginal` DECIMAL(48,18) NOT NULL,
  `cantidadExactaRecalculada` DECIMAL(48,18) NOT NULL,
  `cantidadRedondeadaRecalculada` DECIMAL(48,18) NOT NULL,
  `saldoDisponible` DECIMAL(48,18) NULL,
  `ajusteManual` DECIMAL(48,18) NULL,
  `cantidadFinalParaEnviar` DECIMAL(48,18) NOT NULL,
  `incluido` TINYINT UNSIGNED NOT NULL DEFAULT 1,
  `estadoRegistro` ENUM('ACTIVO','RETIRADO') NOT NULL DEFAULT 'ACTIVO',
  `retiradoAt` DATETIME NULL,
  `retiradoBy` INT NULL,
  `motivoRetiro` VARCHAR(500) NULL,
  `version` INT UNSIGNED NOT NULL DEFAULT 1,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `createdBy` INT NOT NULL,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `updatedBy` INT NOT NULL,
  CONSTRAINT `chk_DSP01_comercial_retiro` CHECK ((estadoRegistro = 'ACTIVO' AND retiradoAt IS NULL AND retiradoBy IS NULL AND motivoRetiro IS NULL) OR (estadoRegistro = 'RETIRADO' AND retiradoAt IS NOT NULL AND retiradoBy IS NOT NULL AND motivoRetiro IS NOT NULL AND CHAR_LENGTH(TRIM(motivoRetiro)) > 0)),
  CONSTRAINT `chk_DSP01_comercial_version` CHECK (version > 0),
  PRIMARY KEY (id),
  UNIQUE KEY uq_DSP01_comercial_id (id, despachoId, despachoSedeId),
  UNIQUE KEY uq_DSP01_comercial (despachoSedeId, productoComercialId, presentacionOrigenId, unidadSalidaId, tipoCantidadSalida),
  KEY idx_DSP01_comercial_sede (despachoSedeId, despachoId),
  CONSTRAINT `fk_DSP01_comercial_sede` FOREIGN KEY (despachoSedeId, despachoId) REFERENCES `accionpo_pae`.`PlaneacionDespachosGeneradosSedes` (id, despachoId) ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT `chk_DSP01_comercial_redondeo` CHECK ((tipoCantidadSalida = 'ENTERA' AND cantidadRedondeadaOriginal = CEILING(cantidadExactaOriginal) AND cantidadRedondeadaRecalculada = CEILING(cantidadExactaRecalculada)) OR (tipoCantidadSalida = 'DECIMAL' AND cantidadRedondeadaOriginal = cantidadExactaOriginal AND cantidadRedondeadaRecalculada = cantidadExactaRecalculada)),
  CONSTRAINT `chk_DSP01_comercial_cantidades` CHECK (cantidadExactaOriginal >= 0 AND cantidadExactaRecalculada >= 0 AND cantidadFinalParaEnviar >= 0 AND (saldoDisponible IS NULL OR saldoDisponible >= 0) AND incluido IN (0,1)),
  CONSTRAINT `chk_DSP01_comercial_entera` CHECK (tipoCantidadSalida <> 'ENTERA' OR cantidadFinalParaEnviar = CEILING(cantidadFinalParaEnviar))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='PAE DSP-01 v1';
 CREATE TABLE `accionpo_pae`.`PlaneacionDespachosGeneradosSedeProductos` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `despachoId` INT UNSIGNED NOT NULL,
  `despachoSedeId` INT UNSIGNED NOT NULL,
  `productoOrigenId` INT NOT NULL,
  `productoCodigo` VARCHAR(30) NOT NULL,
  `productoNombre` VARCHAR(255) NOT NULL,
  `unidadNutricionalId` INT UNSIGNED NOT NULL,
  `unidadCodigo` VARCHAR(20) NOT NULL,
  `unidadNombre` VARCHAR(100) NOT NULL,
  `unidadSimbolo` VARCHAR(20) NOT NULL,
  `unidadDimension` ENUM('MASA','VOLUMEN','CANTIDAD') NOT NULL,
  `factorBase` DECIMAL(20,9) NOT NULL,
  `necesidadNutricionalOriginal` DECIMAL(38,9) NOT NULL,
  `necesidadNutricionalRecalculada` DECIMAL(38,9) NOT NULL,
  `incluido` TINYINT UNSIGNED NOT NULL DEFAULT 1,
  `saldoDisponible` DECIMAL(38,9) NULL,
  `ajusteManual` DECIMAL(38,9) NULL,
  `cantidadFinalNutricional` DECIMAL(38,9) NOT NULL,
  `estadoConversion` ENUM('PENDIENTE','RESUELTA') NOT NULL DEFAULT 'PENDIENTE',
  `despachoSedeProductoComercialId` BIGINT UNSIGNED NULL,
  `equivalenciaOrigenId` INT UNSIGNED NULL,
  `conversionSnapshot` LONGTEXT NULL,
  `aporteComercialExactoOriginal` DECIMAL(48,18) NULL,
  `aporteComercialExactoRecalculado` DECIMAL(48,18) NULL,
  `estadoRegistro` ENUM('ACTIVO','RETIRADO') NOT NULL DEFAULT 'ACTIVO',
  `retiradoAt` DATETIME NULL,
  `retiradoBy` INT NULL,
  `motivoRetiro` VARCHAR(500) NULL,
  `version` INT UNSIGNED NOT NULL DEFAULT 1,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `createdBy` INT NOT NULL,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `updatedBy` INT NOT NULL,
  CONSTRAINT `chk_DSP01_producto_retiro` CHECK ((estadoRegistro = 'ACTIVO' AND retiradoAt IS NULL AND retiradoBy IS NULL AND motivoRetiro IS NULL) OR (estadoRegistro = 'RETIRADO' AND retiradoAt IS NOT NULL AND retiradoBy IS NOT NULL AND motivoRetiro IS NOT NULL AND CHAR_LENGTH(TRIM(motivoRetiro)) > 0)),
  CONSTRAINT `chk_DSP01_producto_version` CHECK (version > 0),
  PRIMARY KEY (id),
  UNIQUE KEY uq_DSP01_producto (despachoSedeId, productoOrigenId, unidadNutricionalId),
  KEY idx_DSP01_producto_sede (despachoSedeId, despachoId),
  KEY idx_DSP01_producto_comercial (despachoSedeProductoComercialId, despachoId, despachoSedeId),
  CONSTRAINT `fk_DSP01_producto_sede` FOREIGN KEY (despachoSedeId, despachoId) REFERENCES `accionpo_pae`.`PlaneacionDespachosGeneradosSedes` (id, despachoId) ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT `fk_DSP01_producto_comercial` FOREIGN KEY (despachoSedeProductoComercialId, despachoId, despachoSedeId) REFERENCES `accionpo_pae`.`PlaneacionDespachosGeneradosSedeProductosComerciales` (id, despachoId, despachoSedeId) ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT `chk_DSP01_producto_cantidades` CHECK (factorBase > 0 AND necesidadNutricionalOriginal >= 0 AND necesidadNutricionalRecalculada >= 0 AND cantidadFinalNutricional >= 0 AND (saldoDisponible IS NULL OR saldoDisponible >= 0) AND incluido IN (0,1)),
  CONSTRAINT `chk_DSP01_producto_conversion` CHECK ((estadoConversion = 'PENDIENTE' AND despachoSedeProductoComercialId IS NULL AND equivalenciaOrigenId IS NULL AND conversionSnapshot IS NULL AND aporteComercialExactoOriginal IS NULL AND aporteComercialExactoRecalculado IS NULL) OR (estadoConversion = 'RESUELTA' AND despachoSedeProductoComercialId IS NOT NULL AND equivalenciaOrigenId IS NOT NULL AND conversionSnapshot IS NOT NULL AND JSON_VALID(conversionSnapshot) AND aporteComercialExactoOriginal IS NOT NULL AND aporteComercialExactoOriginal >= 0 AND aporteComercialExactoRecalculado IS NOT NULL AND aporteComercialExactoRecalculado >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='PAE DSP-01 v1';
 CREATE TABLE `accionpo_pae`.`PlaneacionDespachosGeneradosHistorial` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `despachoId` INT UNSIGNED NOT NULL,
  `entidad` ENUM('DESPACHO','RUTA','SEDE','CONSUMO','PREPARACION','DETALLE','PRODUCTO','COMERCIAL') NOT NULL,
  `entidadId` BIGINT UNSIGNED NOT NULL,
  `accion` ENUM('GENERACION','RECALCULO','AJUSTE_COBERTURA','RETIRO_SEDE','RETIRO_CONSUMO','RETIRO_PREPARACION','RETIRO_PRODUCTO','CAMBIO_INCLUSION_PRODUCTO','AJUSTE_MANUAL_PRODUCTO','AJUSTE_SALDO','RESOLVER_CONVERSION','CAMBIO_ESTADO','ANULACION','OBSERVACION') NOT NULL,
  `motivo` VARCHAR(1000) NULL,
  `valorAnterior` LONGTEXT NULL,
  `valorPosterior` LONGTEXT NOT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `createdBy` INT NOT NULL,
  PRIMARY KEY (id),
  KEY idx_DSP01_historial (despachoId, createdAt, id),
  CONSTRAINT `fk_DSP01_historial_despacho` FOREIGN KEY (despachoId) REFERENCES `accionpo_pae`.`PlaneacionDespachosGenerados` (id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT `chk_DSP01_historial_json` CHECK ((valorAnterior IS NULL OR JSON_VALID(valorAnterior)) AND JSON_VALID(valorPosterior))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='PAE DSP-01 v1';
 SELECT 'DSP-01: tablas creadas; ejecutar verificacion posterior' AS resultado;
END$$
DELIMITER ;
CALL `accionpo_pae`.`dsp01_crear_v1`();
DROP PROCEDURE `accionpo_pae`.`dsp01_crear_v1`;
