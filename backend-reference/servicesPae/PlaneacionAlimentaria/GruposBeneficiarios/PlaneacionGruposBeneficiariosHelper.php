<?php
declare(strict_types=1);
require_once __DIR__ . '/../Programas/PlaneacionProgramasHelper.php';

function gruposBeneficiariosIdEntrada($valor, string $campo = 'grupo'): int
{
    $texto = programasTexto($valor);
    if (!preg_match('/^[1-9][0-9]*$/', $texto)) programasFallar('El ' . $campo . ' es obligatorio y debe ser valido', 422, $campo . '_invalido');
    if (strlen($texto) > 10 || (strlen($texto) === 10 && strcmp($texto, '4294967295') > 0)) programasFallar('El ' . $campo . ' supera el rango permitido', 422, $campo . '_fuera_de_rango');
    return (int)$texto;
}

function gruposBeneficiariosEnteroPositivo($valor, string $campo, int $predeterminado): int
{
    $texto = programasTexto($valor);
    if ($texto === '') return $predeterminado;
    $maximo = (string)PHP_INT_MAX;
    if (!preg_match('/^[1-9][0-9]*$/', $texto) || strlen($texto) > strlen($maximo) || (strlen($texto) === strlen($maximo) && strcmp($texto, $maximo) > 0)) programasFallar('El ' . $campo . ' debe ser un entero positivo valido', 422, $campo . '_invalido');
    return (int)$texto;
}

function gruposBeneficiariosTextoNormalizado($valor): string
{
    return preg_replace('/\s+/u', ' ', programasTexto($valor));
}

function gruposBeneficiariosValidarDatos(array $entrada): array
{
    $codigo = gruposBeneficiariosTextoNormalizado($entrada['codigo'] ?? '');
    $nombre = gruposBeneficiariosTextoNormalizado($entrada['nombre'] ?? '');
    $descripcion = programasTexto($entrada['descripcion'] ?? '');
    if ($codigo === '' || mb_strlen($codigo, 'UTF-8') > 40) programasFallar('El codigo es obligatorio y debe tener maximo 40 caracteres', 422, 'codigo_invalido');
    if ($nombre === '' || mb_strlen($nombre, 'UTF-8') > 160) programasFallar('El nombre es obligatorio y debe tener maximo 160 caracteres', 422, 'nombre_invalido');
    if (strlen($descripcion) > 65535) programasFallar('La descripcion supera el limite permitido', 422, 'descripcion_invalida');
    return compact('codigo', 'nombre', 'descripcion');
}

function gruposBeneficiariosFormatear(array $fila): array
{
    return [
        'id' => (int)$fila['id'], 'codigo' => $fila['codigo'], 'nombre' => $fila['nombre'],
        'descripcion' => $fila['descripcion'], 'estado' => (int)$fila['estado'],
        'createdAt' => $fila['createdAt'], 'updatedAt' => $fila['updatedAt']
    ];
}

function gruposBeneficiariosPorId(int $idGrupo): ?array
{
    $fila = programasFila('SELECT id, codigo, nombre, descripcion, estado, createdAt, updatedAt FROM PlaneacionGruposBeneficiarios WHERE id = ? LIMIT 1', 'i', [$idGrupo]);
    return $fila ? gruposBeneficiariosFormatear($fila) : null;
}

function gruposBeneficiariosEjecutar(string $sql, string $tipos, array $valores): array
{
    global $conexion;
    $stmt = $conexion->prepare($sql);
    if (!$stmt) throw new RuntimeException('No fue posible preparar la operacion');
    try {
        programasVincular($stmt, $tipos, $valores);
        try {
            $ejecutado = $stmt->execute();
        } catch (mysqli_sql_exception $error) {
            if ((int)$error->getCode() === 1062) programasFallar('El codigo de grupo ya se encuentra registrado', 409, 'codigo_duplicado');
            throw $error;
        }
        if (!$ejecutado) {
            if ((int)$stmt->errno === 1062) programasFallar('El codigo de grupo ya se encuentra registrado', 409, 'codigo_duplicado');
            throw new RuntimeException('No fue posible ejecutar la operacion');
        }
        return ['insertId' => (int)$stmt->insert_id, 'affectedRows' => (int)$stmt->affected_rows];
    } finally {
        $stmt->close();
    }
}
?>
