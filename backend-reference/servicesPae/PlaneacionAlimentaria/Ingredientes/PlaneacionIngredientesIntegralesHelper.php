<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionIngredientesHelper.php';
require_once __DIR__ . '/../Presentaciones/PlaneacionPresentacionesHelper.php';
require_once __DIR__ . '/../Equivalencias/PlaneacionEquivalenciasHelper.php';

function integralProductoSeleccion(): string
{
    return "SELECT pr.id productoId,pr.codigo productoCodigo,pr.descripcion productoNombre,pr.estado productoEstado,pr.idEstado productoEstadoId,pr.idGrupo grupoProductoId,g.codigo grupoProductoCodigo,g.estado grupoProductoEstado,c.id categoriaId,c.nombre categoriaNombre,c.idEstado categoriaEstadoId,e.codigo categoriaEstadoCodigo,e.estado categoriaEstadoCatalogoActivo,eb.id embalajeId,eb.producto_base embalajeProductoBase,eb.presentacion embalajePresentacion,eb.embalaje embalajeNombre,eb.`uni/caja` uniCaja,pic.id inventarioConfigId,pic.unidadBaseInventario,pic.manejaLote,pic.manejaVencimiento,pic.estado inventarioEstado FROM ProductosCatalogo pr LEFT JOIN GruposProducto g ON g.id=pr.idGrupo LEFT JOIN CategoriasProducto c ON c.id=g.idCategoria LEFT JOIN Estados e ON e.id=c.idEstado LEFT JOIN EmbalajeCatalogo eb ON eb.id=pr.idEmbalaje LEFT JOIN ProductosInventarioConfig pic ON pic.idProducto=pr.id AND pic.estado=1";
}

function integralProductoFormatear(array $fila): array
{
    return [
        'id' => (int)$fila['productoId'], 'codigo' => $fila['productoCodigo'], 'nombre' => $fila['productoNombre'], 'estado' => (int)$fila['productoEstado'],
        'grupoProductoId' => $fila['grupoProductoId'] === null ? null : (int)$fila['grupoProductoId'], 'grupoProductoCodigo' => $fila['grupoProductoCodigo'], 'grupoProductoEstado' => $fila['grupoProductoEstado'] === null ? null : (int)$fila['grupoProductoEstado'],
        'categoriaId' => $fila['categoriaId'] === null ? null : (int)$fila['categoriaId'], 'categoriaNombre' => $fila['categoriaNombre'], 'categoriaEstadoCodigo' => $fila['categoriaEstadoCodigo'], 'categoriaOperativa' => $fila['categoriaEstadoCatalogoActivo'] !== null && (int)$fila['categoriaEstadoCatalogoActivo'] === 1 && mb_strtoupper((string)$fila['categoriaEstadoCodigo'], 'UTF-8') === 'ACTIVO',
        'embalajeId' => $fila['embalajeId'] === null ? null : (int)$fila['embalajeId'], 'embalajeProductoBase' => $fila['embalajeProductoBase'], 'presentacionTextual' => $fila['embalajePresentacion'], 'embalajeNombre' => $fila['embalajeNombre'], 'uniCaja' => $fila['uniCaja'] === null ? null : (string)$fila['uniCaja'],
        'inventario' => $fila['inventarioConfigId'] === null ? null : ['id' => (int)$fila['inventarioConfigId'], 'unidadBase' => $fila['unidadBaseInventario'], 'manejaLote' => (int)$fila['manejaLote'], 'manejaVencimiento' => (int)$fila['manejaVencimiento']],
    ];
}

function integralProductoPorId(int $idProducto, bool $bloquear = false): ?array
{
    $fila = programasFila(integralProductoSeleccion() . ' WHERE pr.id=? LIMIT 1' . ($bloquear ? ' FOR UPDATE' : ''), 'i', [$idProducto]);
    return $fila ? integralProductoFormatear($fila) : null;
}

function integralValidarProductoOperativo(array $producto): void
{
    if ((int)$producto['estado'] !== 1 || (int)$producto['grupoProductoEstado'] !== 1 || !$producto['categoriaOperativa']) programasFallar('El producto, grupo o categoría no se encuentra operativo', 409, 'producto_no_operativo');
}

function integralBloqueoCodigo(string $tipo): string
{
    global $conexion;
    $nombre = 'planeacion_' . $tipo . '_consecutivo';
    $fila = programasFila('SELECT GET_LOCK(?, 10) bloqueado', 's', [$nombre]);
    if ((int)($fila['bloqueado'] ?? 0) !== 1) programasFallar('No fue posible reservar el consecutivo; intenta nuevamente', 409, 'consecutivo_ocupado');
    return $nombre;
}

function integralLiberarBloqueo(?string $nombre): void
{
    if ($nombre === null) return;
    try { programasFila('SELECT RELEASE_LOCK(?) liberado', 's', [$nombre]); } catch (Throwable $error) { }
}

function integralSiguienteCodigo(string $prefijo, string $tabla): string
{
    $fila = programasFila("SELECT COALESCE(MAX(CAST(SUBSTRING(codigo, 5) AS UNSIGNED)), 0) consecutivo FROM {$tabla} WHERE codigo REGEXP ? FOR UPDATE", 's', ['^' . $prefijo . '-[0-9]{6}$']);
    $siguiente = (int)($fila['consecutivo'] ?? 0) + 1;
    if ($siguiente > 999999) programasFallar('Se agotó el consecutivo disponible', 409, 'consecutivo_agotado');
    return $prefijo . '-' . str_pad((string)$siguiente, 6, '0', STR_PAD_LEFT);
}

function integralCrearIngrediente(array $entrada, array $producto, int $usuario): int
{
    $entrada['codigo'] = integralSiguienteCodigo('ING', 'PlaneacionIngredientes');
    $datos = ingredientesValidarDatos($entrada);
    ingredientesBloquearUnidades([$datos['unidadBaseId']]);
    ingredientesValidarRelaciones($datos, true);
    if ((int)$datos['grupoProductoId'] !== (int)$producto['grupoProductoId']) programasFallar('El grupo del ingrediente debe corresponder al producto seleccionado', 422, 'grupo_producto_incompatible');
    if (programasFila('SELECT id FROM PlaneacionIngredientes WHERE grupoProductoId=? AND nombreNormalizado=? AND unidadBaseId=? FOR UPDATE', 'isi', [$datos['grupoProductoId'], $datos['nombreNormalizado'], $datos['unidadBaseId']])) programasFallar('Ya existe un ingrediente con el mismo grupo, nombre y unidad base', 409, 'ingrediente_duplicado');
    $resultado = ingredientesEjecutar('INSERT INTO PlaneacionIngredientes (codigo,nombre,nombreNormalizado,grupoProductoId,unidadBaseId,descripcion,estado,createdBy,updatedBy,createdAt,updatedAt) VALUES (?,?,?,?,?,?,1,?,?,NOW(),NOW())', 'sssiisii', [$datos['codigo'], $datos['nombre'], $datos['nombreNormalizado'], $datos['grupoProductoId'], $datos['unidadBaseId'], $datos['descripcion'] !== '' ? $datos['descripcion'] : null, $usuario, $usuario]);
    return (int)$resultado['insertId'];
}

function integralResolverPresentacion(array $entrada, int $usuario): int
{
    $entrada['codigo'] = integralSiguienteCodigo('PRE', 'PlaneacionPresentaciones');
    $datos = presentacionesValidarDatos($entrada);
    presentacionesBloquearUnidades([$datos['unidadMedidaId']]); presentacionesValidarUnidad($datos['unidadMedidaId'], true);
    $existente = programasFila('SELECT id,estado FROM PlaneacionPresentaciones WHERE cantidadContenido=? AND unidadMedidaId=? AND nombreNormalizado=? FOR UPDATE', 'sis', [$datos['cantidadContenido'], $datos['unidadMedidaId'], $datos['nombreNormalizado']]);
    if ($existente) { if ((int)$existente['estado'] !== 1) programasFallar('Existe una presentación idéntica inactiva; debe reactivarse expresamente antes de reutilizarla', 409, 'presentacion_inactiva'); return (int)$existente['id']; }
    $resultado = presentacionesEjecutar('INSERT INTO PlaneacionPresentaciones (codigo,nombre,nombreNormalizado,cantidadContenido,unidadMedidaId,estado,createdBy,updatedBy,createdAt,updatedAt) VALUES (?,?,?,?,?,1,?,?,NOW(),NOW())', 'ssssiii', [$datos['codigo'], $datos['nombre'], $datos['nombreNormalizado'], $datos['cantidadContenido'], $datos['unidadMedidaId'], $usuario, $usuario]);
    return (int)$resultado['insertId'];
}

function integralDatosEquivalencia(array $entrada, int $ingredienteId, int $presentacionId, int $productoId): array
{
    $entrada['ingredienteId'] = $ingredienteId; $entrada['presentacionId'] = $presentacionId; $entrada['productoId'] = $productoId;
    return eqDatos($entrada);
}
?>
