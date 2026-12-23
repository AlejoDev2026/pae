<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionGruposBeneficiariosHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $datos = gruposBeneficiariosValidarDatos(programasEntrada());
    if (programasFila('SELECT id FROM PlaneacionGruposBeneficiarios WHERE codigo = ? LIMIT 1', 's', [$datos['codigo']])) programasFallar('El codigo de grupo ya se encuentra registrado', 409, 'codigo_duplicado');
    global $conexion; $conexion->begin_transaction();
    $resultado = gruposBeneficiariosEjecutar('INSERT INTO PlaneacionGruposBeneficiarios (codigo, nombre, descripcion, estado, createdBy, updatedBy, createdAt, updatedAt) VALUES (?, ?, ?, 1, ?, ?, NOW(), NOW())', 'sssii', [$datos['codigo'], $datos['nombre'], $datos['descripcion'] !== '' ? $datos['descripcion'] : null, $usuario['id'], $usuario['id']]);
    $conexion->commit(); programasResponder('si', 'Grupo de beneficiarios creado correctamente', gruposBeneficiariosPorId($resultado['insertId']), [], 201);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible crear el grupo de beneficiarios'); }
?>
