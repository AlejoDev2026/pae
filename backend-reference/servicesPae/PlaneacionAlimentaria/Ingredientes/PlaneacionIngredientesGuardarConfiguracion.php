<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionIngredientesIntegralesHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada(); $operacion = programasTexto($entrada['operacion'] ?? '');
    if (!in_array($operacion, ['CREAR_INGREDIENTE', 'RELACIONAR_PRODUCTO'], true)) programasFallar('La operación no es válida', 422, 'operacion_invalida');
    $productoId = ingredientesId($entrada['productoId'] ?? '', 'producto', 2147483647); global $conexion; $bloqueos = [];
    if ($operacion === 'CREAR_INGREDIENTE') $bloqueos[] = integralBloqueoCodigo('ingrediente');
    $bloqueos[] = integralBloqueoCodigo('presentacion');
    $conexion->begin_transaction();
    $producto = integralProductoPorId($productoId); if (!$producto) programasFallar('El producto comercial no existe', 404, 'producto_no_encontrado'); integralValidarProductoOperativo($producto);
    if ($operacion === 'CREAR_INGREDIENTE') { $ingredienteEntrada = is_array($entrada['ingrediente'] ?? null) ? $entrada['ingrediente'] : []; $ingredienteEntrada['grupoProductoId'] = $producto['grupoProductoId']; $ingredienteId = integralCrearIngrediente($ingredienteEntrada, $producto, (int)$usuario['id']); }
    else { $ingredienteId = ingredientesId($entrada['ingredienteId'] ?? '', 'ingrediente'); $ingrediente = ingredientesPorId($ingredienteId, true); if (!$ingrediente) programasFallar('El ingrediente no existe', 404, 'ingrediente_no_encontrado'); if ((int)$ingrediente['estado'] !== 1) programasFallar('El ingrediente se encuentra inactivo', 409, 'ingrediente_inactivo'); }
    $presentacionEntrada = is_array($entrada['presentacion'] ?? null) ? $entrada['presentacion'] : []; $presentacionId = integralResolverPresentacion($presentacionEntrada, (int)$usuario['id']);
    $equivalenciaEntrada = is_array($entrada['equivalencia'] ?? null) ? $entrada['equivalencia'] : []; $datosEq = integralDatosEquivalencia($equivalenciaEntrada, $ingredienteId, $presentacionId, $productoId); eqBloquearUnidades([$datosEq['unidadSalidaId']]); eqValidarRelaciones($datosEq, true); $equivalenciaId = eqCrearVersion($datosEq, [], (int)$usuario['id']);
    $conexion->commit(); foreach (array_reverse($bloqueos) as $bloqueo) integralLiberarBloqueo($bloqueo); $bloqueos = []; programasResponder('si', $operacion === 'CREAR_INGREDIENTE' ? 'Ingrediente y configuración comercial creados correctamente' : 'Producto comercial relacionado correctamente', ['ingrediente' => ingredientesFormatear(ingredientesPorId($ingredienteId), ingredientesDependencias($ingredienteId)), 'presentacion' => presentacionesFormatear(presentacionesPorId($presentacionId), presentacionesDependencias($presentacionId)), 'equivalencia' => eqPorId($equivalenciaId)], [], 201);
} catch (Throwable $error) { if (isset($conexion) && $conexion instanceof mysqli) @$conexion->rollback(); if (isset($bloqueos) && is_array($bloqueos)) foreach (array_reverse($bloqueos) as $bloqueo) integralLiberarBloqueo($bloqueo); programasManejarError($error, 'No fue posible guardar la configuración integral del ingrediente'); }
?>
