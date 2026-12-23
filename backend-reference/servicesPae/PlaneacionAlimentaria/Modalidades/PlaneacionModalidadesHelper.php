<?php
declare(strict_types=1);
require_once __DIR__ . '/../Programas/PlaneacionProgramasHelper.php';

function modalidadesIdEntrada($valor, string $campo = 'modalidad'): int
{
    $texto = programasTexto($valor);
    if (!preg_match('/^[1-9][0-9]*$/', $texto)) programasFallar('La ' . $campo . ' es obligatoria y debe ser valida', 422, $campo . '_invalida');
    if (strlen($texto) > 10 || (strlen($texto) === 10 && strcmp($texto, '4294967295') > 0)) programasFallar('La ' . $campo . ' supera el rango permitido', 422, $campo . '_fuera_de_rango');
    return (int)$texto;
}

function modalidadesEnteroPositivo($valor, string $campo, int $predeterminado): int
{
    $texto = programasTexto($valor);
    if ($texto === '') return $predeterminado;
    $maximo = (string)PHP_INT_MAX;
    if (!preg_match('/^[1-9][0-9]*$/', $texto) || strlen($texto) > strlen($maximo) || (strlen($texto) === strlen($maximo) && strcmp($texto, $maximo) > 0)) programasFallar('El ' . $campo . ' debe ser un entero positivo valido', 422, $campo . '_invalido');
    return (int)$texto;
}

function modalidadesTextoNormalizado($valor): string
{
    return preg_replace('/\s+/u', ' ', programasTexto($valor));
}

function modalidadesValidarDatos(array $entrada): array
{
    $codigo = modalidadesTextoNormalizado($entrada['codigo'] ?? '');
    $nombre = modalidadesTextoNormalizado($entrada['nombre'] ?? '');
    $descripcion = programasTexto($entrada['descripcion'] ?? '');
    if ($codigo === '' || mb_strlen($codigo, 'UTF-8') > 40) programasFallar('El codigo es obligatorio y debe tener maximo 40 caracteres', 422, 'codigo_invalido');
    if ($nombre === '' || mb_strlen($nombre, 'UTF-8') > 160) programasFallar('El nombre es obligatorio y debe tener maximo 160 caracteres', 422, 'nombre_invalido');
    if (strlen($descripcion) > 65535) programasFallar('La descripcion supera el limite permitido', 422, 'descripcion_invalida');
    return compact('codigo', 'nombre', 'descripcion');
}

function modalidadesPorId(int $idModalidad): ?array
{
    if ($idModalidad <= 0) programasFallar('La modalidad es obligatoria', 422, 'modalidad_invalida');
    $fila = programasFila('SELECT id, codigo, nombre, descripcion, estado, createdAt, updatedAt FROM PlaneacionModalidadesAlimentarias WHERE id = ? LIMIT 1', 'i', [$idModalidad]);
    return $fila ? modalidadesFormatear($fila) : null;
}

function modalidadesFormatear(array $fila): array
{
    return ['id' => (int)$fila['id'], 'codigo' => $fila['codigo'], 'nombre' => $fila['nombre'], 'descripcion' => $fila['descripcion'], 'estado' => (int)$fila['estado'], 'createdAt' => $fila['createdAt'], 'updatedAt' => $fila['updatedAt']];
}

function modalidadesEjecutar(string $sql, string $tipos, array $valores): array
{
    global $conexion;
    $stmt = $conexion->prepare($sql);
    if (!$stmt) throw new RuntimeException('No fue posible preparar la operacion');
    try {
        programasVincular($stmt, $tipos, $valores);
        try { $ejecutado = $stmt->execute(); } catch (mysqli_sql_exception $error) {
            if ((int)$error->getCode() === 1062) programasFallar('El codigo de modalidad ya se encuentra registrado', 409, 'codigo_duplicado');
            throw $error;
        }
        if (!$ejecutado) {
            if ((int)$stmt->errno === 1062) programasFallar('El codigo de modalidad ya se encuentra registrado', 409, 'codigo_duplicado');
            throw new RuntimeException('No fue posible ejecutar la operacion');
        }
        return ['insertId' => (int)$stmt->insert_id, 'affectedRows' => (int)$stmt->affected_rows];
    } finally { $stmt->close(); }
}

function modalidadesEjecutarVinculo(string $sql, string $tipos, array $valores): array
{
    global $conexion;
    $stmt = $conexion->prepare($sql);
    if (!$stmt) throw new RuntimeException('No fue posible preparar la operacion');
    try {
        programasVincular($stmt, $tipos, $valores);
        try { $ejecutado = $stmt->execute(); } catch (mysqli_sql_exception $error) {
            if ((int)$error->getCode() === 1062) programasFallar('La modalidad ya se encuentra vinculada activamente al programa', 409, 'modalidad_ya_vinculada');
            throw $error;
        }
        if (!$ejecutado) {
            if ((int)$stmt->errno === 1062) programasFallar('La modalidad ya se encuentra vinculada activamente al programa', 409, 'modalidad_ya_vinculada');
            throw new RuntimeException('No fue posible ejecutar la operacion');
        }
        return ['insertId' => (int)$stmt->insert_id, 'affectedRows' => (int)$stmt->affected_rows];
    } finally { $stmt->close(); }
}
?>
