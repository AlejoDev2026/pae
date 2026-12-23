<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionPreparacionesHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada();
    $idPreparacion = preparacionesId($entrada['idPreparacion'] ?? ''); $estadoTexto = programasTexto($entrada['estado'] ?? '');
    if (!in_array($estadoTexto, ['0', '1'], true)) programasFallar('El estado no es válido', 422, 'estado_invalido');
    global $conexion; $conexion->begin_transaction(); $preparacion = preparacionesPorId($idPreparacion, true);
    if (!$preparacion) programasFallar('La preparación no existe', 404, 'preparacion_no_encontrada');
    $estado = (int)$estadoTexto;
    if ($estado === 1) {
        $productos = preparacionesComposicion($idPreparacion, true);
        if (count($productos) === 0) programasFallar('No es posible activar una preparación sin productos asociados', 409, 'preparacion_sin_productos');
        foreach ($productos as $producto) if (!$producto['operativo']) programasFallar('No es posible activar la preparación porque contiene productos inoperativos', 409, 'preparacion_con_productos_inoperativos');
    }
    preparacionesEjecutar('UPDATE PlaneacionPreparaciones SET estado=?,updatedBy=?,updatedAt=NOW() WHERE id=?', 'iii', [$estado, $usuario['id'], $idPreparacion]);
    $conexion->commit(); programasResponder('si', $estado === 1 ? 'Preparación activada correctamente' : 'Preparación inactivada correctamente', preparacionesPorId($idPreparacion));
} catch (Throwable $error) { programasManejarError($error, 'No fue posible cambiar el estado de la preparación'); }
?>
