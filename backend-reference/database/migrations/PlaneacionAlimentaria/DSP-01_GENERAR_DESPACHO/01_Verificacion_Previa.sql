-- DSP-01 | Generacion de despachos de Planeacion Alimentaria.
-- Base autorizada: accionpo_pae. Identificadores de tabla totalmente calificados.
-- No ejecutar en produccion sin respaldo y autorizacion.
USE `accionpo_pae`;

SELECT 'accionpo_pae' AS baseObjetivo, DATABASE() AS baseSesion, VERSION() AS motor, @@foreign_key_checks AS FK;
-- Toda discrepancia es bloqueante. Debe retornar cero filas.
SELECT e.*, c.COLUMN_TYPE AS tipoReal
FROM (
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
LEFT JOIN `information_schema`.`COLUMNS` c ON c.TABLE_SCHEMA='accionpo_pae' AND c.TABLE_NAME=e.tabla AND c.COLUMN_NAME=e.columna
WHERE NOT (c.COLUMN_NAME IS NOT NULL AND c.DATA_TYPE=e.tipo
  AND (e.tipo NOT IN ('tinyint','smallint','int','bigint') OR (LOCATE('unsigned',LOWER(c.COLUMN_TYPE))>0)=e.unsigned_esperado)
  AND (e.longitud IS NULL OR c.CHARACTER_MAXIMUM_LENGTH=e.longitud)
  AND (e.precision_esperada IS NULL OR (c.NUMERIC_PRECISION=e.precision_esperada AND c.NUMERIC_SCALE=e.escala)));
-- Debe retornar 28 filas InnoDB.
SELECT TABLE_NAME, ENGINE FROM `information_schema`.`TABLES`
 WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN ('PlaneacionProgramas', 'PlaneacionProgramaModalidades', 'PlaneacionModalidadesAlimentarias', 'PlaneacionRutasDistribucion', 'PlaneacionRutasDistribucionSedes', 'PlaneacionProgramaSedes', 'PlaneacionProgramaInstituciones', 'PlaneacionSedesEducativas', 'PlaneacionInstitucionesEducativas', 'PlaneacionMunicipios', 'PlaneacionProgramaSedesJornadasModalidades', 'PlaneacionProgramaSedeJornadaModalidadGrupos', 'PlaneacionProgramaModalidadGruposBeneficiarios', 'PlaneacionGruposBeneficiarios', 'PlaneacionJornadasAlimentarias', 'PlaneacionCoberturas', 'PlaneacionProgramaCalendarioMenus', 'PlaneacionProgramaMenus', 'PlaneacionProgramaMenusModalidades', 'PlaneacionProgramaMenusPreparaciones', 'PlaneacionPreparaciones', 'PlaneacionProgramaMenusPreparacionesProductos', 'PlaneacionProgramaMenusPreparacionesGramajes', 'PlaneacionProgramaMenusPreparacionesConfirmaciones', 'PlaneacionProductosUnidadesGramaje', 'PlaneacionUnidadesMedida', 'ProductosCatalogo', 'usuarios');
-- La salida anterior permite identificar el origen concreto. Esta segunda
-- comprobación bloquea la fase para que 02 no pueda ejecutarse con fuentes
-- ausentes o con un motor distinto de InnoDB.
DROP PROCEDURE IF EXISTS `accionpo_pae`.`dsp01_validar_previa_v1`;
DELIMITER $$
CREATE PROCEDURE `accionpo_pae`.`dsp01_validar_previa_v1`()
BEGIN
  DECLARE fuentes INT DEFAULT 0;
  DECLARE innodb INT DEFAULT 0;
  IF DATABASE()<>'accionpo_pae' OR @@foreign_key_checks<>1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='DSP-01: identidad de conexion o controles FK no validos';
  END IF;
  SELECT COUNT(*) INTO fuentes
  FROM `information_schema`.`TABLES`
  WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN ('PlaneacionProgramas', 'PlaneacionProgramaModalidades', 'PlaneacionModalidadesAlimentarias', 'PlaneacionRutasDistribucion', 'PlaneacionRutasDistribucionSedes', 'PlaneacionProgramaSedes', 'PlaneacionProgramaInstituciones', 'PlaneacionSedesEducativas', 'PlaneacionInstitucionesEducativas', 'PlaneacionMunicipios', 'PlaneacionProgramaSedesJornadasModalidades', 'PlaneacionProgramaSedeJornadaModalidadGrupos', 'PlaneacionProgramaModalidadGruposBeneficiarios', 'PlaneacionGruposBeneficiarios', 'PlaneacionJornadasAlimentarias', 'PlaneacionCoberturas', 'PlaneacionProgramaCalendarioMenus', 'PlaneacionProgramaMenus', 'PlaneacionProgramaMenusModalidades', 'PlaneacionProgramaMenusPreparaciones', 'PlaneacionPreparaciones', 'PlaneacionProgramaMenusPreparacionesProductos', 'PlaneacionProgramaMenusPreparacionesGramajes', 'PlaneacionProgramaMenusPreparacionesConfirmaciones', 'PlaneacionProductosUnidadesGramaje', 'PlaneacionUnidadesMedida', 'ProductosCatalogo', 'usuarios');
  SELECT COUNT(*) INTO innodb
  FROM `information_schema`.`TABLES`
  WHERE TABLE_SCHEMA='accionpo_pae' AND ENGINE='InnoDB' AND TABLE_NAME IN ('PlaneacionProgramas', 'PlaneacionProgramaModalidades', 'PlaneacionModalidadesAlimentarias', 'PlaneacionRutasDistribucion', 'PlaneacionRutasDistribucionSedes', 'PlaneacionProgramaSedes', 'PlaneacionProgramaInstituciones', 'PlaneacionSedesEducativas', 'PlaneacionInstitucionesEducativas', 'PlaneacionMunicipios', 'PlaneacionProgramaSedesJornadasModalidades', 'PlaneacionProgramaSedeJornadaModalidadGrupos', 'PlaneacionProgramaModalidadGruposBeneficiarios', 'PlaneacionGruposBeneficiarios', 'PlaneacionJornadasAlimentarias', 'PlaneacionCoberturas', 'PlaneacionProgramaCalendarioMenus', 'PlaneacionProgramaMenus', 'PlaneacionProgramaMenusModalidades', 'PlaneacionProgramaMenusPreparaciones', 'PlaneacionProgramaMenusPreparacionesProductos', 'PlaneacionProgramaMenusPreparacionesGramajes', 'PlaneacionProgramaMenusPreparacionesConfirmaciones', 'PlaneacionProductosUnidadesGramaje', 'PlaneacionUnidadesMedida', 'ProductosCatalogo', 'usuarios');
  IF fuentes<>28 OR innodb<>28 THEN
    SET @dsp01_previa_falla = 1;
  ELSE
    SET @dsp01_previa_falla = 0;
  END IF;
END$$
DELIMITER ;
CALL `accionpo_pae`.`dsp01_validar_previa_v1`();
DROP PROCEDURE `accionpo_pae`.`dsp01_validar_previa_v1`;
-- Bloqueo posterior a la limpieza de la rutina temporal: el cliente debe
-- ejecutar con abort-source-on-error y no continuar hacia 02 cuando falle.
SET @dsp01_previa_falla := IF(DATABASE()='accionpo_pae' AND @@foreign_key_checks=1
  AND (SELECT COUNT(*) FROM `information_schema`.`TABLES` WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN ('PlaneacionProgramas', 'PlaneacionProgramaModalidades', 'PlaneacionModalidadesAlimentarias', 'PlaneacionRutasDistribucion', 'PlaneacionRutasDistribucionSedes', 'PlaneacionProgramaSedes', 'PlaneacionProgramaInstituciones', 'PlaneacionSedesEducativas', 'PlaneacionInstitucionesEducativas', 'PlaneacionMunicipios', 'PlaneacionProgramaSedesJornadasModalidades', 'PlaneacionProgramaSedeJornadaModalidadGrupos', 'PlaneacionProgramaModalidadGruposBeneficiarios', 'PlaneacionGruposBeneficiarios', 'PlaneacionJornadasAlimentarias', 'PlaneacionCoberturas', 'PlaneacionProgramaCalendarioMenus', 'PlaneacionProgramaMenus', 'PlaneacionProgramaMenusModalidades', 'PlaneacionProgramaMenusPreparaciones', 'PlaneacionPreparaciones', 'PlaneacionProgramaMenusPreparacionesProductos', 'PlaneacionProgramaMenusPreparacionesGramajes', 'PlaneacionProgramaMenusPreparacionesConfirmaciones', 'PlaneacionProductosUnidadesGramaje', 'PlaneacionUnidadesMedida', 'ProductosCatalogo', 'usuarios'))=28
  AND (SELECT COUNT(*) FROM `information_schema`.`TABLES` WHERE TABLE_SCHEMA='accionpo_pae' AND ENGINE='InnoDB' AND TABLE_NAME IN ('PlaneacionProgramas', 'PlaneacionProgramaModalidades', 'PlaneacionModalidadesAlimentarias', 'PlaneacionRutasDistribucion', 'PlaneacionRutasDistribucionSedes', 'PlaneacionProgramaSedes', 'PlaneacionProgramaInstituciones', 'PlaneacionSedesEducativas', 'PlaneacionInstitucionesEducativas', 'PlaneacionMunicipios', 'PlaneacionProgramaSedesJornadasModalidades', 'PlaneacionProgramaSedeJornadaModalidadGrupos', 'PlaneacionProgramaModalidadGruposBeneficiarios', 'PlaneacionGruposBeneficiarios', 'PlaneacionJornadasAlimentarias', 'PlaneacionCoberturas', 'PlaneacionProgramaCalendarioMenus', 'PlaneacionProgramaMenus', 'PlaneacionProgramaMenusModalidades', 'PlaneacionProgramaMenusPreparaciones', 'PlaneacionPreparaciones', 'PlaneacionProgramaMenusPreparacionesProductos', 'PlaneacionProgramaMenusPreparacionesGramajes', 'PlaneacionProgramaMenusPreparacionesConfirmaciones', 'PlaneacionProductosUnidadesGramaje', 'PlaneacionUnidadesMedida', 'ProductosCatalogo', 'usuarios'))=28,0,1);
SET @dsp01_sql_bloqueo := IF(@dsp01_previa_falla=0,
  'SELECT ''DSP-01: fuentes InnoDB confirmadas'' AS resultado',
  'SELECT * FROM `accionpo_pae`.`DSP01_FUENTES_REQUERIDAS_AUSENTES_O_NO_INNODB`');
PREPARE dsp01_previa_stmt FROM @dsp01_sql_bloqueo;
EXECUTE dsp01_previa_stmt;
DEALLOCATE PREPARE dsp01_previa_stmt;
-- Debe retornar cero filas.
SELECT TABLE_NAME, TABLE_COMMENT FROM `information_schema`.`TABLES`
 WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN ('PlaneacionDespachosGenerados', 'PlaneacionDespachosGeneradosRutas', 'PlaneacionDespachosGeneradosSedes', 'PlaneacionDespachosGeneradosConsumos', 'PlaneacionDespachosGeneradosConsumoPreparaciones', 'PlaneacionDespachosGeneradosDetallesNutricionales', 'PlaneacionDespachosGeneradosSedeProductosComerciales', 'PlaneacionDespachosGeneradosSedeProductos', 'PlaneacionDespachosGeneradosHistorial');
SELECT ROUTINE_NAME FROM `information_schema`.`ROUTINES` WHERE ROUTINE_SCHEMA='accionpo_pae' AND ROUTINE_NAME IN ('dsp01_crear_v1','dsp01_revertir_v1');
