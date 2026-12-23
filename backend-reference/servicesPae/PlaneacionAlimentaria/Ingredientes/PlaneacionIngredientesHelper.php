<?php
declare(strict_types=1);
require_once __DIR__ . '/../Programas/PlaneacionProgramasHelper.php';

function ingredientesId($valor, string $campo = 'ingrediente', int $maximo = 4294967295): int
{
    $texto = programasTexto($valor);
    if (!preg_match('/^[1-9][0-9]*$/', $texto) || strlen($texto) > strlen((string)$maximo) || (strlen($texto) === strlen((string)$maximo) && strcmp($texto, (string)$maximo) > 0)) {
        programasFallar('El ' . $campo . ' es obligatorio y debe ser válido', 422, $campo . '_invalido');
    }
    return (int)$texto;
}

function ingredientesEnteroPositivo($valor, string $campo, int $predeterminado): int
{
    $texto = programasTexto($valor);
    if ($texto === '') return $predeterminado;
    return ingredientesId($texto, $campo, PHP_INT_MAX);
}

function ingredientesTextoNormalizado($valor): string
{
    return preg_replace('/\s+/u', ' ', programasTexto($valor));
}

function ingredientesNombreNormalizado(string $nombre): string
{
    return mb_strtoupper(ingredientesTextoNormalizado($nombre), 'UTF-8');
}

function ingredientesCodigo($valor): string
{
    $codigo = strtoupper(ingredientesTextoNormalizado($valor));
    if ($codigo === '' || mb_strlen($codigo, 'UTF-8') > 40 || !preg_match('/^[A-Z0-9][A-Z0-9_-]*$/', $codigo)) {
        programasFallar('El código debe tener máximo 40 caracteres alfanuméricos, guiones o guiones bajos', 422, 'codigo_invalido');
    }
    return $codigo;
}

function ingredientesValidarDatos(array $entrada): array
{
    $codigo = ingredientesCodigo($entrada['codigo'] ?? '');
    $nombre = ingredientesTextoNormalizado($entrada['nombre'] ?? '');
    $nombreNormalizado = ingredientesNombreNormalizado($nombre);
    $grupoProductoId = ingredientesId($entrada['grupoProductoId'] ?? '', 'grupo de producto', 2147483647);
    $unidadBaseId = ingredientesId($entrada['unidadBaseId'] ?? '', 'unidad base');
    $descripcion = programasTexto($entrada['descripcion'] ?? '');
    if ($nombre === '' || mb_strlen($nombre, 'UTF-8') > 180) programasFallar('El nombre es obligatorio y debe tener máximo 180 caracteres', 422, 'nombre_invalido');
    if (strlen($descripcion) > 65535) programasFallar('La descripción supera el límite permitido', 422, 'descripcion_invalida');
    return compact('codigo', 'nombre', 'nombreNormalizado', 'grupoProductoId', 'unidadBaseId', 'descripcion');
}

function ingredientesGrupoProducto(int $idGrupo, bool $bloquear = false): ?array
{
    return programasFila('SELECT id, codigo, idCategoria, estado FROM GruposProducto WHERE id = ? LIMIT 1' . ($bloquear ? ' FOR UPDATE' : ''), 'i', [$idGrupo]);
}

function ingredientesUnidadBase(int $idUnidad, bool $bloquear = false): ?array
{
    return programasFila('SELECT id, codigo, nombre, simbolo, dimension, factorBase, esUnidadBase, estado FROM PlaneacionUnidadesMedida WHERE id = ? LIMIT 1' . ($bloquear ? ' FOR UPDATE' : ''), 'i', [$idUnidad]);
}

function ingredientesBloquearUnidades(array $idsUnidades): void
{
    $ids = array_values(array_unique(array_map('intval', $idsUnidades)));
    sort($ids, SORT_NUMERIC);
    foreach ($ids as $idUnidad) {
        if ($idUnidad > 0) ingredientesUnidadBase($idUnidad, true);
    }
}

function ingredientesValidarRelaciones(array $datos, bool $bloquear = false): void
{
    $grupo = ingredientesGrupoProducto($datos['grupoProductoId'], $bloquear);
    if (!$grupo) programasFallar('El grupo de producto no existe', 404, 'grupo_producto_no_encontrado');
    if ((int)$grupo['estado'] !== 1) programasFallar('El grupo de producto se encuentra inactivo', 409, 'grupo_producto_inactivo');
    $categoria = programasFila('SELECT c.id, c.nombre, c.idEstado, e.codigo estadoCodigo, e.nombre estadoNombre, e.estado estadoCatalogoActivo FROM CategoriasProducto c LEFT JOIN Estados e ON e.id = c.idEstado WHERE c.id = ? LIMIT 1' . ($bloquear ? ' FOR UPDATE' : ''), 'i', [(int)$grupo['idCategoria']]);
    if (!$categoria || $categoria['idEstado'] === null || $categoria['estadoCodigo'] === null) programasFallar('La categoría relacionada con el grupo no tiene un estado operativo válido', 409, 'categoria_no_operativa');
    if ((int)$categoria['estadoCatalogoActivo'] !== 1 || mb_strtoupper((string)$categoria['estadoCodigo'], 'UTF-8') !== 'ACTIVO') programasFallar('La categoría relacionada con el grupo se encuentra inactiva', 409, 'categoria_inactiva');
    $unidad = ingredientesUnidadBase($datos['unidadBaseId'], $bloquear);
    if (!$unidad) programasFallar('La unidad de medida no existe', 404, 'unidad_no_encontrada');
    if ((int)$unidad['estado'] !== 1) programasFallar('La unidad de medida se encuentra inactiva', 409, 'unidad_inactiva');
    if (!preg_match('/^(0|[1-9][0-9]{0,10})\.[0-9]{9}$/', (string)$unidad['factorBase']) || (string)$unidad['factorBase'] === '0.000000000') programasFallar('La unidad de medida no tiene un factor de conversión válido', 409, 'factor_conversion_invalido');
    $canonica = programasFila('SELECT id FROM PlaneacionUnidadesMedida WHERE dimension = ? AND esUnidadBase = 1 AND estado = 1 AND factorBase = 1.000000000 LIMIT 1' . ($bloquear ? ' FOR UPDATE' : ''), 's', [$unidad['dimension']]);
    if (!$canonica) programasFallar('No existe una unidad canónica activa para la dimensión de la unidad seleccionada', 409, 'unidad_canonica_no_disponible');
}

function ingredientesDependencias(int $idIngrediente, bool $bloquear = false): array
{
    $sufijo = $bloquear ? ' FOR UPDATE' : '';
    $fecha = date('Y-m-d');
    $activasOFuturas = programasConsultar('SELECT id FROM PlaneacionIngredientesEquivalencias WHERE ingredienteId = ? AND estado = 1 AND cancelada = 0 AND (vigenciaHasta IS NULL OR vigenciaHasta >= ?)' . $sufijo, 'is', [$idIngrediente, $fecha]);
    $historicas = programasConsultar('SELECT id FROM PlaneacionIngredientesEquivalencias WHERE ingredienteId = ? AND (estado = 0 OR cancelada = 1 OR vigenciaHasta < ?)' . $sufijo, 'is', [$idIngrediente, $fecha]);
    $productos = programasConsultar('SELECT DISTINCT productoId FROM PlaneacionIngredientesEquivalencias WHERE ingredienteId = ?' . $sufijo, 'i', [$idIngrediente]);
    $aplicables = programasConsultar('SELECT id FROM PlaneacionIngredientesEquivalencias WHERE ingredienteId = ? AND estado = 1 AND cancelada = 0 AND vigenciaDesde <= ? AND (vigenciaHasta IS NULL OR vigenciaHasta >= ?)' . $sufijo, 'iss', [$idIngrediente, $fecha, $fecha]);
    return ['equivalenciasActivasOFuturas' => count($activasOFuturas), 'equivalenciasHistoricas' => count($historicas), 'totalActivasOFuturas' => count($activasOFuturas), 'totalHistoricas' => count($historicas), 'total' => count($activasOFuturas) + count($historicas), 'productosComerciales' => count($productos), 'equivalenciasAplicables' => count($aplicables), 'configuracionComercialDisponible' => count($aplicables) > 0];
}

function ingredientesFormatear(array $fila, ?array $dependencias = null): array
{
    $resultado = [
        'id' => (int)$fila['id'], 'codigo' => $fila['codigo'], 'nombre' => $fila['nombre'],
        'nombreNormalizado' => $fila['nombreNormalizado'], 'grupoProductoId' => (int)$fila['grupoProductoId'],
        'grupoProductoCodigo' => $fila['grupoProductoCodigo'] ?? null, 'grupoProductoEstado' => isset($fila['grupoProductoEstado']) ? (int)$fila['grupoProductoEstado'] : null,
        'categoriaId' => isset($fila['categoriaId']) && $fila['categoriaId'] !== null ? (int)$fila['categoriaId'] : null,
        'categoriaNombre' => $fila['categoriaNombre'] ?? null, 'categoriaEstadoId' => isset($fila['categoriaEstadoId']) && $fila['categoriaEstadoId'] !== null ? (int)$fila['categoriaEstadoId'] : null,
        'categoriaEstadoCodigo' => $fila['categoriaEstadoCodigo'] ?? null, 'categoriaEstadoNombre' => $fila['categoriaEstadoNombre'] ?? null,
        'categoriaEstadoCatalogoActivo' => isset($fila['categoriaEstadoCatalogoActivo']) && $fila['categoriaEstadoCatalogoActivo'] !== null ? (int)$fila['categoriaEstadoCatalogoActivo'] : null,
        'relacionesOperativas' => isset($fila['relacionesOperativas']) ? (bool)$fila['relacionesOperativas'] : null,
        'unidadBaseId' => (int)$fila['unidadBaseId'],
        'unidadBaseCodigo' => $fila['unidadBaseCodigo'] ?? null, 'unidadBaseNombre' => $fila['unidadBaseNombre'] ?? null,
        'unidadBaseSimbolo' => $fila['unidadBaseSimbolo'] ?? null, 'unidadBaseDimension' => $fila['unidadBaseDimension'] ?? null, 'unidadBaseFactorBase' => (string)($fila['unidadBaseFactorBase'] ?? ''),
        'descripcion' => $fila['descripcion'], 'estado' => (int)$fila['estado'],
        'createdBy' => $fila['createdBy'] === null ? null : (int)$fila['createdBy'],
        'updatedBy' => $fila['updatedBy'] === null ? null : (int)$fila['updatedBy'],
        'createdAt' => $fila['createdAt'], 'updatedAt' => $fila['updatedAt'],
    ];
    if ($dependencias !== null) {
        $resultado['dependencias'] = $dependencias;
        $resultado['puedeEditarIdentidad'] = $dependencias['total'] === 0;
        $resultado['puedeDesactivar'] = $dependencias['totalActivasOFuturas'] === 0;
    }
    return $resultado;
}

function ingredientesSeleccion(): string
{
    return "SELECT i.id,i.codigo,i.nombre,i.nombreNormalizado,i.grupoProductoId,g.codigo grupoProductoCodigo,g.estado grupoProductoEstado,c.id categoriaId,c.nombre categoriaNombre,c.idEstado categoriaEstadoId,e.codigo categoriaEstadoCodigo,e.nombre categoriaEstadoNombre,e.estado categoriaEstadoCatalogoActivo,CASE WHEN g.estado=1 AND e.estado=1 AND UPPER(e.codigo)='ACTIVO' THEN 1 ELSE 0 END relacionesOperativas,i.unidadBaseId,u.codigo unidadBaseCodigo,u.nombre unidadBaseNombre,u.simbolo unidadBaseSimbolo,u.dimension unidadBaseDimension,u.factorBase unidadBaseFactorBase,i.descripcion,i.estado,i.createdBy,i.updatedBy,i.createdAt,i.updatedAt FROM PlaneacionIngredientes i INNER JOIN GruposProducto g ON g.id=i.grupoProductoId LEFT JOIN CategoriasProducto c ON c.id=g.idCategoria LEFT JOIN Estados e ON e.id=c.idEstado INNER JOIN PlaneacionUnidadesMedida u ON u.id=i.unidadBaseId";
}

function ingredientesPorId(int $idIngrediente, bool $bloquear = false): ?array
{
    $fila = programasFila(ingredientesSeleccion() . ' WHERE i.id = ? LIMIT 1' . ($bloquear ? ' FOR UPDATE' : ''), 'i', [$idIngrediente]);
    return $fila ? ingredientesFormatear($fila) : null;
}

function ingredientesEjecutar(string $sql, string $tipos, array $valores): array
{
    global $conexion;
    $stmt = $conexion->prepare($sql);
    if (!$stmt) throw new RuntimeException('No fue posible preparar la operación');
    try {
        programasVincular($stmt, $tipos, $valores);
        try { $ejecutado = $stmt->execute(); } catch (mysqli_sql_exception $error) {
            if ((int)$error->getCode() === 1062) programasFallar('El código o la combinación de grupo, nombre y unidad ya se encuentra registrada', 409, 'ingrediente_duplicado');
            throw $error;
        }
        if (!$ejecutado) {
            if ((int)$stmt->errno === 1062) programasFallar('El código o la combinación de grupo, nombre y unidad ya se encuentra registrada', 409, 'ingrediente_duplicado');
            throw new RuntimeException('No fue posible ejecutar la operación');
        }
        return ['insertId' => (int)$stmt->insert_id, 'affectedRows' => (int)$stmt->affected_rows];
    } finally { $stmt->close(); }
}
?>
