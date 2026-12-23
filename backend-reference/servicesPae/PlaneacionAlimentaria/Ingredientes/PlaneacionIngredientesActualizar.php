<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionIngredientesHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada(); $idIngrediente = ingredientesId($entrada['idIngrediente'] ?? ''); $datos = ingredientesValidarDatos($entrada);
    global $conexion; $conexion->begin_transaction();
    $ingredienteInicial = ingredientesPorId($idIngrediente);
    if (!$ingredienteInicial) programasFallar('El ingrediente no existe', 404, 'ingrediente_no_encontrado');
    ingredientesBloquearUnidades([$ingredienteInicial['unidadBaseId'], $datos['unidadBaseId']]);
    $ingrediente = ingredientesPorId($idIngrediente, true);
    if (!$ingrediente) programasFallar('El ingrediente no existe', 404, 'ingrediente_no_encontrado');
    if ($datos['codigo'] !== $ingrediente['codigo']) programasFallar('El código funcional del ingrediente no puede modificarse', 409, 'codigo_inmutable');
    $dependencias = ingredientesDependencias($idIngrediente, true);
    $cambiaIdentidad = $datos['nombreNormalizado'] !== $ingrediente['nombreNormalizado'] || $datos['grupoProductoId'] !== $ingrediente['grupoProductoId'] || $datos['unidadBaseId'] !== $ingrediente['unidadBaseId'];
    if ($cambiaIdentidad && $dependencias['total'] > 0) programasFallar('No es posible modificar grupo, nombre o unidad base de un ingrediente con equivalencias', 409, 'ingrediente_con_dependencias');
    ingredientesValidarRelaciones($datos, true);
    if (programasFila('SELECT id FROM PlaneacionIngredientes WHERE codigo = ? AND id <> ? FOR UPDATE', 'si', [$datos['codigo'], $idIngrediente])) programasFallar('El código de ingrediente ya se encuentra registrado', 409, 'codigo_duplicado');
    if (programasFila('SELECT id FROM PlaneacionIngredientes WHERE grupoProductoId = ? AND nombreNormalizado = ? AND unidadBaseId = ? AND id <> ? FOR UPDATE', 'isii', [$datos['grupoProductoId'], $datos['nombreNormalizado'], $datos['unidadBaseId'], $idIngrediente])) programasFallar('Ya existe un ingrediente con el mismo grupo, nombre y unidad base', 409, 'ingrediente_duplicado');
    ingredientesEjecutar('UPDATE PlaneacionIngredientes SET codigo=?, nombre=?, nombreNormalizado=?, grupoProductoId=?, unidadBaseId=?, descripcion=?, updatedBy=?, updatedAt=NOW() WHERE id=?', 'sssiisii', [$datos['codigo'], $datos['nombre'], $datos['nombreNormalizado'], $datos['grupoProductoId'], $datos['unidadBaseId'], $datos['descripcion'] !== '' ? $datos['descripcion'] : null, $usuario['id'], $idIngrediente]);
    $conexion->commit(); $actualizado = ingredientesPorId($idIngrediente); programasResponder('si', 'Ingrediente actualizado correctamente', ingredientesFormatear($actualizado, ingredientesDependencias($idIngrediente)));
} catch (Throwable $error) { programasManejarError($error, 'No fue posible actualizar el ingrediente'); }
?>
