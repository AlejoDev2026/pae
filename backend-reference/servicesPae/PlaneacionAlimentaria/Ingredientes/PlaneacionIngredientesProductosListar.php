<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionIngredientesIntegralesHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado(); $ingredienteId = ingredientesId(programasParametro('ingredienteId', '')); $fecha = eqFecha(programasParametro('fechaConsulta', date('Y-m-d')), 'fecha de consulta');
    if (!ingredientesPorId($ingredienteId)) programasFallar('El ingrediente no existe', 404, 'ingrediente_no_encontrado');
    $filas = programasConsultar(eqSeleccion() . ' WHERE e.ingredienteId=? ORDER BY e.productoId,e.version DESC,e.id DESC', 'i', [$ingredienteId]); $data = [];
    foreach ($filas as $fila) { $item = eqFormatear($fila); $producto = integralProductoPorId($item['productoId']); $item['estadoVigencia'] = eqEstadoFecha($item, $fecha); $item['embalaje'] = ['nombre' => $producto['embalajeNombre'] ?? null, 'presentacionTextual' => $producto['presentacionTextual'] ?? null, 'uniCaja' => $producto['uniCaja'] ?? null]; $data[] = $item; }
    programasResponder('si', 'Productos comerciales relacionados consultados correctamente', $data, ['total' => count($data), 'fechaConsulta' => $fecha]);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible consultar los productos comerciales relacionados'); }
?>
