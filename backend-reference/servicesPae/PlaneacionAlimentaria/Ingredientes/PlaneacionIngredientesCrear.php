<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionIngredientesHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $datos = ingredientesValidarDatos(programasEntrada());
    global $conexion; $conexion->begin_transaction();
    ingredientesBloquearUnidades([$datos['unidadBaseId']]);
    ingredientesValidarRelaciones($datos, true);
    if (programasFila('SELECT id FROM PlaneacionIngredientes WHERE codigo = ? FOR UPDATE', 's', [$datos['codigo']])) programasFallar('El código de ingrediente ya se encuentra registrado', 409, 'codigo_duplicado');
    if (programasFila('SELECT id FROM PlaneacionIngredientes WHERE grupoProductoId = ? AND nombreNormalizado = ? AND unidadBaseId = ? FOR UPDATE', 'isi', [$datos['grupoProductoId'], $datos['nombreNormalizado'], $datos['unidadBaseId']])) programasFallar('Ya existe un ingrediente con el mismo grupo, nombre y unidad base', 409, 'ingrediente_duplicado');
    $resultado = ingredientesEjecutar('INSERT INTO PlaneacionIngredientes (codigo,nombre,nombreNormalizado,grupoProductoId,unidadBaseId,descripcion,estado,createdBy,updatedBy,createdAt,updatedAt) VALUES (?, ?, ?, ?, ?, ?, 1, ?, ?, NOW(), NOW())', 'sssiisii', [$datos['codigo'], $datos['nombre'], $datos['nombreNormalizado'], $datos['grupoProductoId'], $datos['unidadBaseId'], $datos['descripcion'] !== '' ? $datos['descripcion'] : null, $usuario['id'], $usuario['id']]);
    $conexion->commit(); $ingrediente = ingredientesPorId($resultado['insertId']); programasResponder('si', 'Ingrediente creado correctamente', ingredientesFormatear($ingrediente, ingredientesDependencias($resultado['insertId'])), [], 201);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible crear el ingrediente'); }
?>
