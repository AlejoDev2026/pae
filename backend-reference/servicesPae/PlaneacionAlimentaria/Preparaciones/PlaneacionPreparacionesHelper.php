<?php
declare(strict_types=1);
require_once __DIR__ . '/../Programas/PlaneacionProgramasHelper.php';

function preparacionesId($valor, string $campo = 'preparación', int $maximo = 4294967295): int
{
    if (!is_scalar($valor)) programasFallar('La ' . $campo . ' es obligatoria y debe ser válida', 422, str_replace(' ', '_', $campo) . '_invalida');
    $texto = programasTexto($valor);
    if (!preg_match('/^[1-9][0-9]*$/', $texto) || strlen($texto) > strlen((string)$maximo) || (strlen($texto) === strlen((string)$maximo) && strcmp($texto, (string)$maximo) > 0)) {
        programasFallar('La ' . $campo . ' es obligatoria y debe ser válida', 422, str_replace(' ', '_', $campo) . '_invalida');
    }
    return (int)$texto;
}

function preparacionesEnteroPositivo($valor, string $campo, int $predeterminado): int
{
    if (!is_scalar($valor)) programasFallar('El ' . $campo . ' debe ser un entero positivo válido', 422, $campo . '_invalido');
    $texto = programasTexto($valor);
    if ($texto === '') return $predeterminado;
    if (!preg_match('/^[1-9][0-9]*$/', $texto) || strlen($texto) > strlen((string)PHP_INT_MAX) || (strlen($texto) === strlen((string)PHP_INT_MAX) && strcmp($texto, (string)PHP_INT_MAX) > 0)) {
        programasFallar('El ' . $campo . ' debe ser un entero positivo válido', 422, $campo . '_invalido');
    }
    return (int)$texto;
}

function preparacionesNormalizarNombre($valor): array
{
    if (!is_string($valor) && !is_numeric($valor)) programasFallar('El nombre debe ser texto válido', 422, 'nombre_invalido');
    $nombre = preg_replace('/\s+/u', ' ', trim((string)$valor));
    if ($nombre === '' || mb_strlen($nombre, 'UTF-8') > 180) programasFallar('El nombre es obligatorio y debe tener máximo 180 caracteres', 422, 'nombre_invalido');
    return ['nombre' => $nombre, 'nombreNormalizado' => mb_strtoupper($nombre, 'UTF-8')];
}

function preparacionesValidarDatos(array $entrada): array
{
    $nombre = preparacionesNormalizarNombre($entrada['nombre'] ?? '');
    $descripcionEntrada = $entrada['descripcion'] ?? '';
    if ($descripcionEntrada !== null && !is_string($descripcionEntrada)) programasFallar('La descripción debe ser texto válido', 422, 'descripcion_invalida');
    $descripcion = trim((string)($descripcionEntrada ?? ''));
    if (strlen($descripcion) > 65535) programasFallar('La descripción supera el límite permitido', 422, 'descripcion_invalida');
    return ['nombre' => $nombre['nombre'], 'nombreNormalizado' => $nombre['nombreNormalizado'], 'descripcion' => $descripcion];
}

function preparacionesValidarProductos(array $entrada): array
{
    if (!array_key_exists('productos', $entrada) || !is_array($entrada['productos'])) programasFallar('Debes enviar una lista válida de productos', 422, 'productos_invalidos');
    if (count($entrada['productos']) === 0) programasFallar('La preparación debe contener al menos un producto', 422, 'productos_requeridos');
    $productos = [];
    foreach ($entrada['productos'] as $producto) {
        if (!is_int($producto) && !(is_string($producto) && preg_match('/^[1-9][0-9]*$/', $producto))) programasFallar('Cada producto debe ser un identificador entero positivo válido', 422, 'producto_invalido');
        $id = preparacionesId($producto, 'producto', 2147483647);
        if (isset($productos[$id])) programasFallar('No es posible repetir un producto dentro de la preparación', 422, 'producto_repetido');
        $productos[$id] = $id;
    }
    ksort($productos, SORT_NUMERIC);
    return array_values($productos);
}

function preparacionesSeleccion(): string
{
    return 'SELECT p.id,p.nombre,p.nombreNormalizado,p.descripcion,p.estado,p.createdBy,p.updatedBy,p.createdAt,p.updatedAt,COUNT(pp.id) cantidadProductos FROM PlaneacionPreparaciones p LEFT JOIN PlaneacionPreparacionesProductos pp ON pp.preparacionId=p.id';
}

function preparacionesFormatear(array $fila): array
{
    return ['id' => (int)$fila['id'], 'nombre' => $fila['nombre'], 'nombreNormalizado' => $fila['nombreNormalizado'], 'descripcion' => $fila['descripcion'], 'estado' => (int)$fila['estado'], 'cantidadProductos' => (int)($fila['cantidadProductos'] ?? 0), 'createdBy' => $fila['createdBy'] === null ? null : (int)$fila['createdBy'], 'updatedBy' => $fila['updatedBy'] === null ? null : (int)$fila['updatedBy'], 'createdAt' => $fila['createdAt'], 'updatedAt' => $fila['updatedAt']];
}

function preparacionesPorId(int $idPreparacion, bool $bloquear = false): ?array
{
    $fila = programasFila(preparacionesSeleccion() . ' WHERE p.id=? GROUP BY p.id,p.nombre,p.nombreNormalizado,p.descripcion,p.estado,p.createdBy,p.updatedBy,p.createdAt,p.updatedAt LIMIT 1' . ($bloquear ? ' FOR UPDATE' : ''), 'i', [$idPreparacion]);
    return $fila ? preparacionesFormatear($fila) : null;
}

function preparacionesComposicion(int $idPreparacion, bool $bloquear = false): array
{
    $sql = "SELECT pp.id relacionId,pp.productoId,pp.createdBy relacionCreatedBy,pp.createdAt relacionCreatedAt,pr.codigo,pr.descripcion nombre,pr.estado productoEstado,pr.idGrupo grupoProductoId,g.codigo grupoProductoCodigo,g.estado grupoProductoEstado,c.id categoriaId,c.nombre categoriaNombre,e.codigo categoriaEstadoCodigo,e.estado categoriaEstadoActivo FROM PlaneacionPreparacionesProductos pp INNER JOIN ProductosCatalogo pr ON pr.id=pp.productoId LEFT JOIN GruposProducto g ON g.id=pr.idGrupo LEFT JOIN CategoriasProducto c ON c.id=g.idCategoria LEFT JOIN Estados e ON e.id=c.idEstado WHERE pp.preparacionId=? ORDER BY pr.descripcion ASC,pr.id ASC" . ($bloquear ? ' FOR UPDATE' : '');
    $filas = programasConsultar($sql, 'i', [$idPreparacion]);
    $resultado = [];
    foreach ($filas as $fila) {
        $operativo = (int)$fila['productoEstado'] === 1 && (int)$fila['grupoProductoEstado'] === 1 && $fila['categoriaId'] !== null && (int)$fila['categoriaEstadoActivo'] === 1 && mb_strtoupper((string)$fila['categoriaEstadoCodigo'], 'UTF-8') === 'ACTIVO';
        $resultado[] = ['id' => (int)$fila['relacionId'], 'productoId' => (int)$fila['productoId'], 'codigo' => $fila['codigo'], 'nombre' => $fila['nombre'], 'estado' => (int)$fila['productoEstado'], 'grupoProductoId' => $fila['grupoProductoId'] === null ? null : (int)$fila['grupoProductoId'], 'grupoProductoCodigo' => $fila['grupoProductoCodigo'], 'categoriaId' => $fila['categoriaId'] === null ? null : (int)$fila['categoriaId'], 'categoriaNombre' => $fila['categoriaNombre'], 'operativo' => $operativo, 'createdBy' => $fila['relacionCreatedBy'] === null ? null : (int)$fila['relacionCreatedBy'], 'createdAt' => $fila['relacionCreatedAt']];
    }
    return $resultado;
}

function preparacionesValidarProductosOperativos(array $productoIds): void
{
    foreach ($productoIds as $productoId) {
        $fila = programasFila("SELECT pr.id,pr.estado productoEstado,g.estado grupoEstado,c.id categoriaId,e.codigo categoriaEstadoCodigo,e.estado categoriaEstadoActivo FROM ProductosCatalogo pr LEFT JOIN GruposProducto g ON g.id=pr.idGrupo LEFT JOIN CategoriasProducto c ON c.id=g.idCategoria LEFT JOIN Estados e ON e.id=c.idEstado WHERE pr.id=? LIMIT 1 FOR UPDATE", 'i', [$productoId]);
        if (!$fila) programasFallar('Uno de los productos seleccionados no existe', 404, 'producto_no_encontrado');
        $operativo = (int)$fila['productoEstado'] === 1 && (int)$fila['grupoEstado'] === 1 && $fila['categoriaId'] !== null && (int)$fila['categoriaEstadoActivo'] === 1 && mb_strtoupper((string)$fila['categoriaEstadoCodigo'], 'UTF-8') === 'ACTIVO';
        if (!$operativo) programasFallar('Uno de los productos seleccionados no se encuentra operativo', 409, 'producto_no_operativo');
    }
}

function preparacionesEjecutar(string $sql, string $tipos, array $valores): array
{
    global $conexion;
    $stmt = $conexion->prepare($sql);
    if (!$stmt) throw new RuntimeException('No fue posible preparar la operación');
    try {
        programasVincular($stmt, $tipos, $valores);
        try { $ejecutado = $stmt->execute(); } catch (mysqli_sql_exception $error) {
            if ((int)$error->getCode() === 1062) programasFallar('La preparación o uno de sus productos ya existe en la composición', 409, 'registro_duplicado');
            throw $error;
        }
        if (!$ejecutado) {
            if ((int)$stmt->errno === 1062) programasFallar('La preparación o uno de sus productos ya existe en la composición', 409, 'registro_duplicado');
            throw new RuntimeException('No fue posible ejecutar la operación');
        }
        return ['insertId' => (int)$stmt->insert_id, 'affectedRows' => (int)$stmt->affected_rows];
    } finally { $stmt->close(); }
}
?>
