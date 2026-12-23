<?php
declare(strict_types=1);

require_once __DIR__ . '/InventarioOrdenesAlistamientoHelper.php';

try {
    oa_validar_metodo('POST');
    $usuario = oa_usuario_autenticado();
    $operador = oa_operador_por_usuario((int)$usuario['id']);
    if (!$operador) oa_lanzar('El usuario no tiene un operador activo asociado', 403, 'operador_no_configurado');
    $entrada = oa_json();
    $idOrden = (int)($entrada['idOrdenAlistamiento'] ?? 0);
    $idDetalle = (int)($entrada['idDetalleOrden'] ?? 0);
    $version = (int)($entrada['versionRegistro'] ?? 0);
    $asignacionesEntrada = $entrada['asignaciones'] ?? [];
    if ($idOrden <= 0 || $idDetalle <= 0 || $version <= 0) oa_lanzar('Debes recargar la orden antes de distribuir los lotes', 422, 'datos_requeridos');
    if (!is_array($asignacionesEntrada) || !$asignacionesEntrada) oa_lanzar('Debes seleccionar al menos un lote', 422, 'lotes_requeridos');

    $asignaciones = [];
    foreach ($asignacionesEntrada as $item) {
        $idExistencia = (int)($item['idExistencia'] ?? 0);
        $cantidad = oa_decimal_entrada($item['cantidad'] ?? null, 'cantidad por lote');
        if ($idExistencia <= 0 || $cantidad <= 0) oa_lanzar('Cada lote debe tener una cantidad válida', 422, 'asignacion_lote_invalida');
        if (isset($asignaciones[$idExistencia])) oa_lanzar('Un lote fue enviado más de una vez', 422, 'lote_duplicado');
        $asignaciones[$idExistencia] = $cantidad;
    }

    oa_iniciar_transaccion();
    $orden = oa_orden_base($idOrden, true);
    if (!$orden) oa_lanzar('La orden de alistamiento no existe', 404, 'orden_no_encontrado');
    oa_validar_acceso_orden($orden, $usuario, $operador);
    if ((int)$orden['versionRegistro'] !== $version) oa_lanzar('La orden fue actualizada por otro usuario', 409, 'version_registro_desactualizada');
    if ((string)$orden['estadoAlistamientoCodigo'] !== 'OA_ALIST_EN_PROCESO') oa_lanzar('La orden no permite redistribuir lotes', 409, 'estado_orden_no_admite_lotes');
    $asignacion = oa_asignacion_activa($idOrden, true);
    if (!$asignacion || (int)$asignacion['idOperador'] !== (int)$operador['idOperador'] || (string)$asignacion['estadoAsignacion'] !== 'EN_PROCESO') oa_lanzar('La asignación activa no permite redistribuir lotes', 409, 'asignacion_no_valida');

    $detalle = oa_fila('SELECT * FROM InventarioOrdenesAlistamientoDetalle WHERE id = ? AND idOrdenAlistamiento = ? LIMIT 1 FOR UPDATE', 'ii', [$idDetalle, $idOrden]);
    if (!$detalle) oa_lanzar('El producto no pertenece a la orden', 404, 'detalle_no_encontrado');
    if (oa_decimal($detalle['cantidadAlistada']) > 0.0001 || oa_decimal($detalle['cantidadEnviada']) > 0.0001) oa_lanzar('Solo puedes distribuir lotes antes de registrar o enviar cantidades de este producto', 409, 'detalle_con_movimiento');

    $producto = oa_producto_configurado((int)$detalle['idProducto']);
    if (!$producto) oa_lanzar('El producto no está habilitado para inventario', 422, 'producto_no_configurado');
    $reservas = oa_consultar('SELECT r.*, d.idProducto FROM InventarioOrdenesAlistamientoReservas r INNER JOIN InventarioOrdenesAlistamientoDetalle d ON d.id = r.idDetalleOrden WHERE r.idDetalleOrden = ? FOR UPDATE', 'i', [$idDetalle]);
    foreach ($reservas as $reserva) {
        if (oa_decimal($reserva['cantidadAlistada']) > 0.0001 || oa_decimal($reserva['cantidadEnviada']) > 0.0001) oa_lanzar('Una reserva ya tiene movimiento y no puede redistribuirse', 409, 'reserva_con_movimiento');
        $liberar = oa_decimal($reserva['cantidadReservada'] - $reserva['cantidadLiberada']);
        if ($liberar > 0) oa_liberar_reserva($idOrden, $reserva, $liberar, (int)$usuario['id'], (int)$operador['idOperador'], 'REDISTRIBUCION_LOTE_LIBERADA');
    }

    foreach ($asignaciones as $idExistencia => $cantidad) {
        $existencia = oa_fila(
            "SELECT ex.id AS idExistencia, ex.idProducto, ex.idLote, ex.idBodega, ex.idUbicacion, ex.cantidadDisponible,
                    b.nombre AS bodega, u.nombre AS ubicacion, l.estado AS estadoLote, l.fechaVencimiento
             FROM InventarioExistencias ex
             INNER JOIN BodegasInventario b ON b.id = ex.idBodega AND b.estado = 1
             LEFT JOIN UbicacionesInventario u ON u.id = ex.idUbicacion AND u.estado = 1
             LEFT JOIN InventarioLotes l ON l.id = ex.idLote AND l.idProducto = ex.idProducto
             WHERE ex.id = ? AND ex.idProducto = ? LIMIT 1 FOR UPDATE",
            'ii', [$idExistencia, (int)$detalle['idProducto']]
        );
        if (!$existencia || ((int)$producto['manejaLote'] === 1 && ($existencia['idLote'] === null || (int)$existencia['estadoLote'] !== 1))) oa_lanzar('Uno de los lotes seleccionados ya no está disponible', 409, 'lote_no_disponible');
        if ((int)$producto['manejaVencimiento'] === 1 && !empty($existencia['fechaVencimiento']) && $existencia['fechaVencimiento'] !== '0000-00-00' && $existencia['fechaVencimiento'] < date('Y-m-d')) oa_lanzar('No puedes seleccionar un lote vencido', 409, 'lote_vencido');
        if (oa_decimal($existencia['cantidadDisponible']) + 0.0001 < $cantidad) oa_lanzar('La cantidad seleccionada supera el disponible de uno de los lotes', 409, 'cantidad_lote_insuficiente', ['idExistencia' => $idExistencia]);
        oa_crear_reserva($idOrden, $idDetalle, $existencia, $cantidad, (int)$usuario['id'], (int)$operador['idOperador'], 'RESERVA_ALISTAMIENTO_LOTE_SELECCIONADO');
    }
    oa_recalcular_detalle($idDetalle);
    oa_ejecutar('UPDATE InventarioOrdenesAlistamiento SET versionRegistro = versionRegistro + 1, updated_at = NOW() WHERE id = ?', 'i', [$idOrden]);
    oa_registrar_historial(['idOrdenAlistamiento' => $idOrden, 'idDetalleOrden' => $idDetalle, 'idAsignacion' => (int)$asignacion['id'], 'evento' => 'LOTES_REDISTRIBUIDOS', 'idUsuario' => (int)$usuario['id'], 'idOperador' => (int)$operador['idOperador'], 'datos' => ['asignaciones' => $asignaciones]]);
    $respuesta = oa_detalle_completo($idOrden, $usuario, $operador);
    oa_confirmar_transaccion();
    oa_responder('si', 'Distribución por lotes actualizada correctamente', array_merge($respuesta, ['orden' => $respuesta]));
} catch (Throwable $error) {
    oa_manejar_error($error, 'No fue posible actualizar la distribución por lotes');
}
