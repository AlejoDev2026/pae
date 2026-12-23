<?php
declare(strict_types=1);
require_once __DIR__ . '/../Programas/PlaneacionProgramasHelper.php';

function unidadesMedidaId($valor): int
{
    $texto = programasTexto($valor);
    if (!preg_match('/^[1-9][0-9]*$/', $texto) || strlen($texto) > 10 || (strlen($texto) === 10 && strcmp($texto, '4294967295') > 0)) {
        programasFallar('La unidad de medida es obligatoria y debe ser válida', 422, 'unidad_invalida');
    }
    return (int)$texto;
}

function unidadesMedidaEnteroPositivo($valor, string $campo, int $predeterminado): int
{
    $texto = programasTexto($valor);
    if ($texto === '') return $predeterminado;
    if (!preg_match('/^[1-9][0-9]*$/', $texto) || strlen($texto) > 9 || (strlen($texto) === 9 && strcmp($texto, '2147483647') > 0)) {
        programasFallar('El ' . $campo . ' debe ser un entero positivo válido', 422, $campo . '_invalido');
    }
    return (int)$texto;
}

function unidadesMedidaTextoNormalizado($valor): string
{
    return preg_replace('/\s+/u', ' ', programasTexto($valor));
}

function unidadesMedidaCodigo($valor): string
{
    $codigo = strtoupper(unidadesMedidaTextoNormalizado($valor));
    if ($codigo === '' || mb_strlen($codigo, 'UTF-8') > 20 || !preg_match('/^[A-Z0-9][A-Z0-9_-]*$/', $codigo)) {
        programasFallar('El código debe tener máximo 20 caracteres alfanuméricos, guiones o guiones bajos', 422, 'codigo_invalido');
    }
    return $codigo;
}

function unidadesMedidaDimension($valor): string
{
    $dimension = strtoupper(programasTexto($valor));
    if (!in_array($dimension, ['MASA', 'VOLUMEN', 'CANTIDAD'], true)) {
        programasFallar('La dimensión debe ser MASA, VOLUMEN o CANTIDAD', 422, 'dimension_invalida');
    }
    return $dimension;
}

function unidadesMedidaDecimalPositivo($valor, string $campo = 'factor base'): string
{
    if (!is_string($valor)) {
        programasFallar('El ' . $campo . ' debe enviarse como cadena decimal para conservar su precisión', 422, 'decimal_invalido');
    }
    $texto = programasTexto($valor);
    if (!preg_match('/^(0|[1-9][0-9]{0,10})(?:\.([0-9]{1,9}))?$/', $texto, $coincidencias)) {
        programasFallar('El ' . $campo . ' debe ser decimal positivo, con máximo 11 enteros y 9 decimales', 422, 'decimal_invalido');
    }
    $entero = $coincidencias[1];
    $decimal = $coincidencias[2] ?? '';
    if ($entero === '0' && trim($decimal, '0') === '') {
        programasFallar('El ' . $campo . ' debe ser mayor que cero', 422, 'decimal_no_positivo');
    }
    return $entero . '.' . str_pad($decimal, 9, '0');
}

function unidadesMedidaValidarDatos(array $entrada): array
{
    $codigo = unidadesMedidaCodigo($entrada['codigo'] ?? '');
    $nombre = unidadesMedidaTextoNormalizado($entrada['nombre'] ?? '');
    $simbolo = unidadesMedidaTextoNormalizado($entrada['simbolo'] ?? '');
    $dimension = unidadesMedidaDimension($entrada['dimension'] ?? '');
    $factorBase = unidadesMedidaDecimalPositivo($entrada['factorBase'] ?? '');
    if ($nombre === '' || mb_strlen($nombre, 'UTF-8') > 100) programasFallar('El nombre es obligatorio y debe tener máximo 100 caracteres', 422, 'nombre_invalido');
    if ($simbolo === '' || mb_strlen($simbolo, 'UTF-8') > 20) programasFallar('El símbolo es obligatorio y debe tener máximo 20 caracteres', 422, 'simbolo_invalido');
    return compact('codigo', 'nombre', 'simbolo', 'dimension', 'factorBase');
}

function unidadesMedidaPorId(int $idUnidad, bool $bloquear = false): ?array
{
    $fila = programasFila(
        'SELECT id, codigo, nombre, simbolo, dimension, factorBase, esUnidadBase, estado, createdBy, updatedBy, createdAt, updatedAt FROM PlaneacionUnidadesMedida WHERE id = ? LIMIT 1' . ($bloquear ? ' FOR UPDATE' : ''),
        'i',
        [$idUnidad]
    );
    return $fila ? unidadesMedidaFormatear($fila) : null;
}

function unidadesMedidaDependencias(int $idUnidad, bool $bloquear = false): array
{
    $sufijo = $bloquear ? ' FOR UPDATE' : '';
    $ingredientesActivos = programasConsultar('SELECT id FROM PlaneacionIngredientes WHERE unidadBaseId = ? AND estado = 1' . $sufijo, 'i', [$idUnidad]);
    $ingredientesHistoricos = programasConsultar('SELECT id FROM PlaneacionIngredientes WHERE unidadBaseId = ? AND estado = 0' . $sufijo, 'i', [$idUnidad]);
    $presentacionesActivas = programasConsultar('SELECT id FROM PlaneacionPresentaciones WHERE unidadMedidaId = ? AND estado = 1' . $sufijo, 'i', [$idUnidad]);
    $presentacionesHistoricas = programasConsultar('SELECT id FROM PlaneacionPresentaciones WHERE unidadMedidaId = ? AND estado = 0' . $sufijo, 'i', [$idUnidad]);
    $fecha = date('Y-m-d');
    $equivalenciasActivasOFuturas = programasConsultar('SELECT id FROM PlaneacionIngredientesEquivalencias WHERE unidadSalidaId = ? AND estado = 1 AND cancelada = 0 AND (vigenciaHasta IS NULL OR vigenciaHasta >= ?)' . $sufijo, 'is', [$idUnidad, $fecha]);
    $equivalenciasHistoricas = programasConsultar('SELECT id FROM PlaneacionIngredientesEquivalencias WHERE unidadSalidaId = ? AND (estado = 0 OR cancelada = 1 OR vigenciaHasta < ?)' . $sufijo, 'is', [$idUnidad, $fecha]);
    $activasOFuturas = count($ingredientesActivos) + count($presentacionesActivas) + count($equivalenciasActivasOFuturas);
    $historicas = count($ingredientesHistoricos) + count($presentacionesHistoricas) + count($equivalenciasHistoricas);
    return [
        'ingredientesActivos' => count($ingredientesActivos),
        'ingredientesHistoricos' => count($ingredientesHistoricos),
        'presentacionesActivas' => count($presentacionesActivas),
        'presentacionesHistoricas' => count($presentacionesHistoricas),
        'equivalenciasActivasOFuturas' => count($equivalenciasActivasOFuturas),
        'equivalenciasHistoricas' => count($equivalenciasHistoricas),
        'totalActivasOFuturas' => $activasOFuturas,
        'totalHistoricas' => $historicas,
        'total' => $activasOFuturas + $historicas,
    ];
}

function unidadesMedidaFormatear(array $fila, ?array $dependencias = null): array
{
    $base = $fila['esUnidadBase'] === null ? null : (int)$fila['esUnidadBase'];
    $resultado = [
        'id' => (int)$fila['id'],
        'codigo' => $fila['codigo'],
        'nombre' => $fila['nombre'],
        'simbolo' => $fila['simbolo'],
        'dimension' => $fila['dimension'],
        'factorBase' => (string)$fila['factorBase'],
        'esUnidadBase' => $base,
        'estado' => (int)$fila['estado'],
        'createdBy' => $fila['createdBy'] === null ? null : (int)$fila['createdBy'],
        'updatedBy' => $fila['updatedBy'] === null ? null : (int)$fila['updatedBy'],
        'createdAt' => $fila['createdAt'],
        'updatedAt' => $fila['updatedAt'],
    ];
    if ($dependencias !== null) {
        $resultado['dependencias'] = $dependencias;
        $resultado['puedeEditarCamposCuantitativos'] = $base !== 1 && $dependencias['total'] === 0;
        $resultado['puedeDesactivar'] = $base !== 1 && $dependencias['totalActivasOFuturas'] === 0;
    }
    return $resultado;
}

function unidadesMedidaBaseActiva(string $dimension, bool $bloquear = false): ?array
{
    $fila = programasFila('SELECT id, codigo, nombre, simbolo, dimension, factorBase, esUnidadBase, estado, createdBy, updatedBy, createdAt, updatedAt FROM PlaneacionUnidadesMedida WHERE dimension = ? AND esUnidadBase = 1 AND estado = 1 LIMIT 1' . ($bloquear ? ' FOR UPDATE' : ''), 's', [$dimension]);
    return $fila ? unidadesMedidaFormatear($fila) : null;
}

function unidadesMedidaEjecutar(string $sql, string $tipos, array $valores): array
{
    global $conexion;
    $stmt = $conexion->prepare($sql);
    if (!$stmt) throw new RuntimeException('No fue posible preparar la operación');
    try {
        programasVincular($stmt, $tipos, $valores);
        try {
            $ejecutado = $stmt->execute();
        } catch (mysqli_sql_exception $error) {
            if ((int)$error->getCode() === 1062) programasFallar('El código de unidad de medida ya se encuentra registrado', 409, 'codigo_duplicado');
            throw $error;
        }
        if (!$ejecutado) {
            if ((int)$stmt->errno === 1062) programasFallar('El código de unidad de medida ya se encuentra registrado', 409, 'codigo_duplicado');
            throw new RuntimeException('No fue posible ejecutar la operación');
        }
        return ['insertId' => (int)$stmt->insert_id, 'affectedRows' => (int)$stmt->affected_rows];
    } finally {
        $stmt->close();
    }
}
?>
