<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionModalidadesHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $datos = modalidadesValidarDatos(programasEntrada());
    if (programasFila('SELECT id FROM PlaneacionModalidadesAlimentarias WHERE codigo = ? LIMIT 1', 's', [$datos['codigo']])) programasFallar('El codigo de modalidad ya se encuentra registrado', 409, 'codigo_duplicado');
    global $conexion; $conexion->begin_transaction();
    $resultado = modalidadesEjecutar('INSERT INTO PlaneacionModalidadesAlimentarias (codigo, nombre, descripcion, estado, createdBy, updatedBy, createdAt, updatedAt) VALUES (?, ?, ?, 1, ?, ?, NOW(), NOW())', 'sssii', [$datos['codigo'], $datos['nombre'], $datos['descripcion'] !== '' ? $datos['descripcion'] : null, $usuario['id'], $usuario['id']]);
    $conexion->commit(); programasResponder('si', 'Modalidad creada correctamente', modalidadesPorId($resultado['insertId']), [], 201);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible crear la modalidad'); }
?>
