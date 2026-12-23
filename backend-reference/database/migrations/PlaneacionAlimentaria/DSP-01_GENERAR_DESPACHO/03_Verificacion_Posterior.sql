-- DSP-01 | Generacion de despachos de Planeacion Alimentaria.
-- Base autorizada: accionpo_pae. Identificadores de tabla totalmente calificados.
-- No ejecutar en produccion sin respaldo y autorizacion.
USE `accionpo_pae`;

-- Esperado: 9 tablas InnoDB y comentario PAE DSP-01 v1.
SELECT TABLE_NAME, ENGINE, TABLE_COLLATION, TABLE_COMMENT
 FROM `information_schema`.`TABLES` WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN ('PlaneacionDespachosGenerados', 'PlaneacionDespachosGeneradosRutas', 'PlaneacionDespachosGeneradosSedes', 'PlaneacionDespachosGeneradosConsumos', 'PlaneacionDespachosGeneradosConsumoPreparaciones', 'PlaneacionDespachosGeneradosDetallesNutricionales', 'PlaneacionDespachosGeneradosSedeProductosComerciales', 'PlaneacionDespachosGeneradosSedeProductos', 'PlaneacionDespachosGeneradosHistorial');
-- Cero filas: columnas faltantes.
SELECT e.* FROM (
  SELECT 'PlaneacionDespachosGenerados' AS tabla,'id' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'codigo' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'programaId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'programaModalidadId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'modalidadId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'programaCodigo' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'programaNombre' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'anioEscolar' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'modalidadCodigo' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'modalidadNombre' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'descripcion' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'fechaDespacho' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'fechaRequerida' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'fechaConsumoDesde' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'fechaConsumoHasta' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'estadoProceso' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'estadoConversion' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'tokenIdempotencia' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'hashGeneracion' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'parametrosGeneracion' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'generadoAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'generadoBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'anuladoAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'anuladoBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'motivoAnulacion' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'version' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'createdAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'createdBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'updatedAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGenerados' AS tabla,'updatedBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosRutas' AS tabla,'id' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosRutas' AS tabla,'despachoId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosRutas' AS tabla,'rutaOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosRutas' AS tabla,'rutaCodigo' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosRutas' AS tabla,'rutaNombre' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosRutas' AS tabla,'tipoSeleccion' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosRutas' AS tabla,'createdAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'id' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'despachoId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'despachoRutaId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'rutaSedeOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'sedeOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'programaSedeOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'institucionOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'municipioOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'sedeNombre' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'sedeCodigoDane' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'sedeCodigoInterface' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'institucionNombre' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'institucionCodigoDane' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'municipioNombre' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'municipioCodigoDane' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'tipoZona' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'observacion' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'estadoRegistro' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'retiradoAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'retiradoBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'motivoRetiro' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'version' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'createdAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'createdBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'updatedAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla,'updatedBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'id' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'despachoId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'despachoSedeId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'programaId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'programaModalidadId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'modalidadId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'sedeOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'fechaConsumo' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'jornadaId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'jornadaCodigo' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'jornadaNombre' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'grupoBeneficiarioId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'grupoCodigo' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'grupoNombre' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'programaModalidadGrupoOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'programaSedeJornadaModalidadOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'programaSedeJornadaGrupoOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'gradoMinimo' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'gradoMaximo' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'coberturaOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'coberturaOrigenVersion' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'coberturaOriginal' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'coberturaAjustada' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'calendarioOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'menuOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'menuModalidadOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'menuCodigo' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'menuNombre' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'estadoRegistro' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'retiradoAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'retiradoBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'motivoRetiro' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'version' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'createdAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'createdBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'updatedAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla,'updatedBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla,'id' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla,'despachoId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla,'despachoSedeId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla,'consumoId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla,'menuPreparacionOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla,'preparacionOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla,'preparacionNombre' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla,'confirmacionOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla,'confirmacionHash' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla,'confirmadaAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla,'configuracionConfirmada' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla,'estadoRegistro' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla,'retiradoAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla,'retiradoBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla,'motivoRetiro' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla,'version' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla,'createdAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla,'createdBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla,'updatedAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla,'updatedBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'id' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'despachoId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'despachoSedeId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'consumoId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'consumoPreparacionId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'menuPreparacionProductoOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'gramajeOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'productoOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'productoCodigo' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'productoNombre' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'unidadNutricionalId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'unidadCodigo' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'unidadNombre' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'unidadSimbolo' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'unidadDimension' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'factorBase' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'cantidadBrutaPorBeneficiario' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'coberturaOriginalAplicada' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'coberturaRecalculadaAplicada' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'necesidadNutricionalOriginal' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'necesidadNutricionalRecalculada' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'estadoRegistro' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'retiradoAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'retiradoBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'motivoRetiro' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'version' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'createdAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'createdBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'updatedAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla,'updatedBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'id' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'despachoId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'despachoSedeId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'productoComercialId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'productoCodigo' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'productoNombre' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'presentacionOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'presentacionNombre' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'unidadSalidaId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'unidadSalidaCodigo' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'unidadSalidaNombre' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'tipoCantidadSalida' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'cantidadExactaOriginal' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'cantidadRedondeadaOriginal' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'cantidadExactaRecalculada' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'cantidadRedondeadaRecalculada' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'saldoDisponible' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'ajusteManual' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'cantidadFinalParaEnviar' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'incluido' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'estadoRegistro' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'retiradoAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'retiradoBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'motivoRetiro' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'version' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'createdAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'createdBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'updatedAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla,'updatedBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'id' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'despachoId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'despachoSedeId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'productoOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'productoCodigo' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'productoNombre' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'unidadNutricionalId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'unidadCodigo' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'unidadNombre' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'unidadSimbolo' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'unidadDimension' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'factorBase' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'necesidadNutricionalOriginal' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'necesidadNutricionalRecalculada' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'incluido' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'saldoDisponible' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'ajusteManual' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'cantidadFinalNutricional' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'estadoConversion' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'despachoSedeProductoComercialId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'equivalenciaOrigenId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'conversionSnapshot' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'aporteComercialExactoOriginal' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'aporteComercialExactoRecalculado' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'estadoRegistro' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'retiradoAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'retiradoBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'motivoRetiro' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'version' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'createdAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'createdBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'updatedAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla,'updatedBy' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosHistorial' AS tabla,'id' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosHistorial' AS tabla,'despachoId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosHistorial' AS tabla,'entidad' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosHistorial' AS tabla,'entidadId' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosHistorial' AS tabla,'accion' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosHistorial' AS tabla,'motivo' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosHistorial' AS tabla,'valorAnterior' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosHistorial' AS tabla,'valorPosterior' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosHistorial' AS tabla,'createdAt' AS columna
  UNION ALL SELECT 'PlaneacionDespachosGeneradosHistorial' AS tabla,'createdBy' AS columna
) e LEFT JOIN `information_schema`.`COLUMNS` c
 ON c.TABLE_SCHEMA='accionpo_pae' AND c.TABLE_NAME=e.tabla AND c.COLUMN_NAME=e.columna WHERE c.COLUMN_NAME IS NULL;
-- Comparar detalle de tipos y restricciones con 02.
SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_DEFAULT, EXTRA
 FROM `information_schema`.`COLUMNS` WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN ('PlaneacionDespachosGenerados', 'PlaneacionDespachosGeneradosRutas', 'PlaneacionDespachosGeneradosSedes', 'PlaneacionDespachosGeneradosConsumos', 'PlaneacionDespachosGeneradosConsumoPreparaciones', 'PlaneacionDespachosGeneradosDetallesNutricionales', 'PlaneacionDespachosGeneradosSedeProductosComerciales', 'PlaneacionDespachosGeneradosSedeProductos', 'PlaneacionDespachosGeneradosHistorial') ORDER BY TABLE_NAME,ORDINAL_POSITION;
SELECT TABLE_NAME, INDEX_NAME, NON_UNIQUE, GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX SEPARATOR ',') AS columnas
 FROM `information_schema`.`STATISTICS` WHERE TABLE_SCHEMA='accionpo_pae' AND TABLE_NAME IN ('PlaneacionDespachosGenerados', 'PlaneacionDespachosGeneradosRutas', 'PlaneacionDespachosGeneradosSedes', 'PlaneacionDespachosGeneradosConsumos', 'PlaneacionDespachosGeneradosConsumoPreparaciones', 'PlaneacionDespachosGeneradosDetallesNutricionales', 'PlaneacionDespachosGeneradosSedeProductosComerciales', 'PlaneacionDespachosGeneradosSedeProductos', 'PlaneacionDespachosGeneradosHistorial')
 GROUP BY TABLE_NAME,INDEX_NAME,NON_UNIQUE ORDER BY TABLE_NAME,INDEX_NAME;
SELECT k.TABLE_NAME,k.CONSTRAINT_NAME,k.ORDINAL_POSITION,k.COLUMN_NAME,k.REFERENCED_TABLE_SCHEMA,k.REFERENCED_TABLE_NAME,k.REFERENCED_COLUMN_NAME,r.UPDATE_RULE,r.DELETE_RULE
 FROM `information_schema`.`KEY_COLUMN_USAGE` k JOIN `information_schema`.`REFERENTIAL_CONSTRAINTS` r
 ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME
 WHERE k.TABLE_SCHEMA='accionpo_pae' AND k.TABLE_NAME IN ('PlaneacionDespachosGenerados', 'PlaneacionDespachosGeneradosRutas', 'PlaneacionDespachosGeneradosSedes', 'PlaneacionDespachosGeneradosConsumos', 'PlaneacionDespachosGeneradosConsumoPreparaciones', 'PlaneacionDespachosGeneradosDetallesNutricionales', 'PlaneacionDespachosGeneradosSedeProductosComerciales', 'PlaneacionDespachosGeneradosSedeProductos', 'PlaneacionDespachosGeneradosHistorial') AND k.REFERENCED_TABLE_NAME IS NOT NULL
 ORDER BY k.TABLE_NAME,k.CONSTRAINT_NAME,k.ORDINAL_POSITION;
SELECT TABLE_NAME,CONSTRAINT_NAME,CHECK_CLAUSE FROM `information_schema`.`CHECK_CONSTRAINTS`
 WHERE CONSTRAINT_SCHEMA='accionpo_pae' AND TABLE_NAME IN ('PlaneacionDespachosGenerados', 'PlaneacionDespachosGeneradosRutas', 'PlaneacionDespachosGeneradosSedes', 'PlaneacionDespachosGeneradosConsumos', 'PlaneacionDespachosGeneradosConsumoPreparaciones', 'PlaneacionDespachosGeneradosDetallesNutricionales', 'PlaneacionDespachosGeneradosSedeProductosComerciales', 'PlaneacionDespachosGeneradosSedeProductos', 'PlaneacionDespachosGeneradosHistorial') ORDER BY TABLE_NAME,CONSTRAINT_NAME;
-- Cero filas en tablas nuevas inmediatamente despues de aplicar.
SELECT 'PlaneacionDespachosGenerados' AS tabla, COUNT(*) AS registros FROM `accionpo_pae`.`PlaneacionDespachosGenerados`
UNION ALL
SELECT 'PlaneacionDespachosGeneradosRutas' AS tabla, COUNT(*) AS registros FROM `accionpo_pae`.`PlaneacionDespachosGeneradosRutas`
UNION ALL
SELECT 'PlaneacionDespachosGeneradosSedes' AS tabla, COUNT(*) AS registros FROM `accionpo_pae`.`PlaneacionDespachosGeneradosSedes`
UNION ALL
SELECT 'PlaneacionDespachosGeneradosConsumos' AS tabla, COUNT(*) AS registros FROM `accionpo_pae`.`PlaneacionDespachosGeneradosConsumos`
UNION ALL
SELECT 'PlaneacionDespachosGeneradosConsumoPreparaciones' AS tabla, COUNT(*) AS registros FROM `accionpo_pae`.`PlaneacionDespachosGeneradosConsumoPreparaciones`
UNION ALL
SELECT 'PlaneacionDespachosGeneradosDetallesNutricionales' AS tabla, COUNT(*) AS registros FROM `accionpo_pae`.`PlaneacionDespachosGeneradosDetallesNutricionales`
UNION ALL
SELECT 'PlaneacionDespachosGeneradosSedeProductosComerciales' AS tabla, COUNT(*) AS registros FROM `accionpo_pae`.`PlaneacionDespachosGeneradosSedeProductosComerciales`
UNION ALL
SELECT 'PlaneacionDespachosGeneradosSedeProductos' AS tabla, COUNT(*) AS registros FROM `accionpo_pae`.`PlaneacionDespachosGeneradosSedeProductos`
UNION ALL
SELECT 'PlaneacionDespachosGeneradosHistorial' AS tabla, COUNT(*) AS registros FROM `accionpo_pae`.`PlaneacionDespachosGeneradosHistorial`;
SELECT COUNT(*) AS procedimientosTemporales FROM `information_schema`.`ROUTINES` WHERE ROUTINE_SCHEMA='accionpo_pae' AND ROUTINE_NAME IN ('dsp01_crear_v1','dsp01_revertir_v1');
