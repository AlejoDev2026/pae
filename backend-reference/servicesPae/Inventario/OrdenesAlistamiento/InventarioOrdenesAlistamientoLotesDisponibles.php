<?php
declare(strict_types=1);

require_once __DIR__ . '/InventarioOrdenesAlistamientoHelper.php';

try {
    oa_validar_metodo('GET');
    $usuario = oa_usuario_autenticado();
    $operador = oa_operador_por_usuario((int)$usuario['id']);
    $idOrden = (int)oa_parametro('idOrdenAlistamiento', oa_parametro('idOrden', 0));
    $idDetalle = (int)oa_parametro('idDetalleOrden', 0);
    if ($idOrden <= 0 || $idDetalle <= 0) oa_lanzar('La orden y el producto son obligatorios', 422, 'datos_requeridos');

    $orden = oa_orden_base($idOrden);
    if (!$orden) oa_lanzar('La orden de alistamiento no existe', 404, 'orden_no_encontrada');
    oa_validar_acceso_orden($orden, $usuario, $operador);
    if ((string)$orden['estadoAlistamientoCodigo'] !== 'OA_ALIST_EN_PROCESO') oa_lanzar('La orden no permite redistribuir lotes', 409, 'estado_orden_no_admite_lotes');

    $detalle = oa_fila('SELECT id, idProducto, cantidadEnviada FROM InventarioOrdenesAlistamientoDetalle WHERE id = ? AND idOrdenAlistamiento = ? LIMIT 1', 'ii', [$idDetalle, $idOrden]);
    if (!$detalle) oa_lanzar('El producto no pertenece a la orden', 404, 'detalle_no_encontrado');
    if (oa_decimal($detalle['cantidadEnviada']) > 0.0001) oa_lanzar('No se pueden redistribuir lotes que ya fueron enviados a Logistica', 409, 'detalle_con_envios');

    $producto = oa_producto_configurado((int)$detalle['idProducto']);
    if (!$producto) oa_lanzar('El producto no esta habilitado para inventario', 422, 'producto_no_configurado');
    $lotes = oa_consultar(
        "SELECT ex.id AS idExistencia, ex.idLote, ex.idBodega, ex.idUbicacion,
                ex.cantidadDisponible, b.nombre AS bodega, u.nombre AS ubicacion,
                l.lote, l.fechaVencimiento,
                COALESCE(SUM(CASE WHEN r.idDetalleOrden = ? THEN r.cantidadReservada - r.cantidadLiberada ELSE 0 END), 0) AS cantidadReservadaPropia
         FROM InventarioExistencias ex
         INNER JOIN BodegasInventario b ON b.id = ex.idBodega AND b.estado = 1
         LEFT JOIN UbicacionesInventario u ON u.id = ex.idUbicacion AND u.estado = 1
         LEFT JOIN InventarioLotes l ON l.id = ex.idLote AND l.idProducto = ex.idProducto
         LEFT JOIN InventarioOrdenesAlistamientoReservas r ON r.idExistencia = ex.id
         WHERE ex.idProducto = ?
           AND (ex.idUbicacion IS NULL OR u.id IS NOT NULL)
           AND (ex.cantidadDisponible > 0 OR r.idDetalleOrden = ?)
           AND (? = 0 OR (ex.idLote IS NOT NULL AND l.estado = 1))
           AND (? = 0 OR l.fechaVencimiento IS NULL OR l.fechaVencimiento = '' OR l.fechaVencimiento = '0000-00-00' OR l.fechaVencimiento >= CURDATE())
         GROUP BY ex.id, ex.idLote, ex.idBodega, ex.idUbicacion, ex.cantidadDisponible, b.nombre, u.nombre, l.lote, l.fechaVencimiento
         ORDER BY l.fechaVencimiento ASC, l.lote ASC, ex.id ASC",
        'iiiii', [$idDetalle, (int)$detalle['idProducto'], $idDetalle, (int)$producto['manejaLote'], (int)$producto['manejaVencimiento']]
    );
    foreach ($lotes as &$lote) {
        $lote['idExistencia'] = (int)$lote['idExistencia'];
        $lote['cantidadDisponible'] = oa_decimal($lote['cantidadDisponible']);
        $lote['cantidadReservadaPropia'] = oa_decimal($lote['cantidadReservadaPropia']);
        $lote['cantidadMaxima'] = oa_decimal($lote['cantidadDisponible'] + $lote['cantidadReservadaPropia']);
    }
    unset($lote);
    oa_responder('si', 'Lotes disponibles consultados correctamente', ['lotes' => $lotes]);
} catch (Throwable $error) {
    oa_manejar_error($error, 'No fue posible consultar los lotes disponibles');
}
