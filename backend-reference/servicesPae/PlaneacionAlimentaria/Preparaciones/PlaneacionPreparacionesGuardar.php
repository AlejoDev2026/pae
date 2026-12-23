<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionPreparacionesHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada();
    $datos = preparacionesValidarDatos($entrada); $productosNuevos = preparacionesValidarProductos($entrada);
    $editar = array_key_exists('idPreparacion', $entrada);
    $idPreparacion = $editar ? preparacionesId($entrada['idPreparacion']) : null;
    global $conexion; $conexion->begin_transaction();
    if (!$editar) {
        if (programasFila('SELECT id FROM PlaneacionPreparaciones WHERE nombreNormalizado=? FOR UPDATE', 's', [$datos['nombreNormalizado']])) programasFallar('Ya existe una preparación con el mismo nombre', 409, 'preparacion_duplicada');
        preparacionesValidarProductosOperativos($productosNuevos);
        $creada = preparacionesEjecutar('INSERT INTO PlaneacionPreparaciones (nombre,nombreNormalizado,descripcion,estado,createdBy,updatedBy,createdAt,updatedAt) VALUES (?,?,?,1,?,?,NOW(),NOW())', 'sssii', [$datos['nombre'], $datos['nombreNormalizado'], $datos['descripcion'] !== '' ? $datos['descripcion'] : null, $usuario['id'], $usuario['id']]);
        $idPreparacion = (int)$creada['insertId'];
        foreach ($productosNuevos as $productoId) preparacionesEjecutar('INSERT INTO PlaneacionPreparacionesProductos (preparacionId,productoId,createdBy,createdAt) VALUES (?,?,?,NOW())', 'iii', [$idPreparacion, $productoId, $usuario['id']]);
        $conexion->commit(); $preparacion = preparacionesPorId($idPreparacion); $preparacion['productos'] = preparacionesComposicion($idPreparacion);
        programasResponder('si', 'Preparación creada correctamente', $preparacion, [], 201);
    }
    $actual = preparacionesPorId($idPreparacion, true);
    if (!$actual) programasFallar('La preparación no existe', 404, 'preparacion_no_encontrada');
    $existentes = preparacionesComposicion($idPreparacion, true); $idsExistentes = [];
    foreach ($existentes as $producto) $idsExistentes[(int)$producto['productoId']] = (int)$producto['productoId'];
    if ($datos['nombreNormalizado'] !== $actual['nombreNormalizado'] && programasFila('SELECT id FROM PlaneacionPreparaciones WHERE nombreNormalizado=? AND id<>? FOR UPDATE', 'si', [$datos['nombreNormalizado'], $idPreparacion])) programasFallar('Ya existe una preparación con el mismo nombre', 409, 'preparacion_duplicada');
    $agregados = array_values(array_diff($productosNuevos, array_values($idsExistentes))); $retirados = array_values(array_diff(array_values($idsExistentes), $productosNuevos));
    if (($agregados || $retirados) && programasFila('SELECT id FROM PlaneacionProgramaGramajes WHERE preparacionId=? LIMIT 1 FOR UPDATE', 'i', [$idPreparacion])) programasFallar('La composición de esta preparación no puede modificarse porque ya tiene gramajes configurados', 409, 'composicion_preparacion_bloqueada');
    preparacionesValidarProductosOperativos($agregados);
    preparacionesEjecutar('UPDATE PlaneacionPreparaciones SET nombre=?,nombreNormalizado=?,descripcion=?,updatedBy=?,updatedAt=NOW() WHERE id=?', 'sssii', [$datos['nombre'], $datos['nombreNormalizado'], $datos['descripcion'] !== '' ? $datos['descripcion'] : null, $usuario['id'], $idPreparacion]);
    foreach ($retirados as $productoId) preparacionesEjecutar('DELETE FROM PlaneacionPreparacionesProductos WHERE preparacionId=? AND productoId=?', 'ii', [$idPreparacion, $productoId]);
    foreach ($agregados as $productoId) preparacionesEjecutar('INSERT INTO PlaneacionPreparacionesProductos (preparacionId,productoId,createdBy,createdAt) VALUES (?,?,?,NOW())', 'iii', [$idPreparacion, $productoId, $usuario['id']]);
    $conexion->commit(); $preparacion = preparacionesPorId($idPreparacion); $preparacion['productos'] = preparacionesComposicion($idPreparacion);
    programasResponder('si', 'Preparación actualizada correctamente', $preparacion);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible guardar la preparación'); }
?>
