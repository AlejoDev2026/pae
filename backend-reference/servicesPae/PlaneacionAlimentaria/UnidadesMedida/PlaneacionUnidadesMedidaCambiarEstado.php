<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionUnidadesMedidaHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada(); $idUnidad = unidadesMedidaId($entrada['idUnidad'] ?? ''); $estadoTexto = programasTexto($entrada['estado'] ?? '');
    if (!in_array($estadoTexto, ['0', '1'], true)) programasFallar('El estado no es válido', 422, 'estado_invalido');
    $estado = (int)$estadoTexto;
    global $conexion; $conexion->begin_transaction();
    $unidad = unidadesMedidaPorId($idUnidad, true);
    if (!$unidad) programasFallar('La unidad de medida no existe', 404, 'unidad_no_encontrada');
    if ($unidad['esUnidadBase'] === 1 && $estado === 0) programasFallar('No es posible desactivar una unidad base', 409, 'unidad_base_protegida');
    if ($estado === 1 && !unidadesMedidaBaseActiva($unidad['dimension'], true)) programasFallar('No existe una unidad base activa para la dimensión indicada', 409, 'unidad_base_no_disponible');
    $dependencias = unidadesMedidaDependencias($idUnidad, true);
    if ($estado === 0 && programasFila('SELECT pug.productoId FROM PlaneacionProductosUnidadesGramaje pug INNER JOIN PlaneacionProgramaGramajes pg ON pg.productoId=pug.productoId WHERE pug.unidadMedidaId=? LIMIT 1 FOR UPDATE', 'i', [$idUnidad])) programasFallar('No es posible inactivar la unidad porque está utilizada por productos con gramajes', 409, 'unidad_con_gramajes');
    if ($estado === 0 && $dependencias['totalActivasOFuturas'] > 0) programasFallar('No es posible inactivar la unidad porque tiene configuraciones activas o futuras', 409, 'unidad_con_dependencias_activas');
    unidadesMedidaEjecutar('UPDATE PlaneacionUnidadesMedida SET estado=?, updatedBy=?, updatedAt=NOW() WHERE id=?', 'iii', [$estado, $usuario['id'], $idUnidad]);
    $conexion->commit(); programasResponder('si', $estado === 1 ? 'Unidad de medida activada correctamente' : 'Unidad de medida inactivada correctamente', unidadesMedidaFormatear(unidadesMedidaPorId($idUnidad), unidadesMedidaDependencias($idUnidad)));
} catch (Throwable $error) { programasManejarError($error, 'No fue posible cambiar el estado de la unidad de medida'); }
?>
