<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionIngredientesHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada();
    $idIngrediente = ingredientesId($entrada['idIngrediente'] ?? ''); $estadoTexto = programasTexto($entrada['estado'] ?? '');
    if (!in_array($estadoTexto, ['0', '1'], true)) programasFallar('El estado no es válido', 422, 'estado_invalido');
    $estado = (int)$estadoTexto;
    global $conexion; $conexion->begin_transaction();
    $ingredienteInicial = ingredientesPorId($idIngrediente);
    if (!$ingredienteInicial) programasFallar('El ingrediente no existe', 404, 'ingrediente_no_encontrado');
    ingredientesBloquearUnidades([$ingredienteInicial['unidadBaseId']]);
    $ingrediente = ingredientesPorId($idIngrediente, true);
    if (!$ingrediente) programasFallar('El ingrediente no existe', 404, 'ingrediente_no_encontrado');
    $dependencias = ingredientesDependencias($idIngrediente, true);
    if ($estado === 0 && $dependencias['totalActivasOFuturas'] > 0) programasFallar('No es posible inactivar el ingrediente porque tiene equivalencias activas o futuras', 409, 'ingrediente_con_dependencias_activas');
    if ($estado === 1) ingredientesValidarRelaciones($ingrediente, true);
    ingredientesEjecutar('UPDATE PlaneacionIngredientes SET estado=?, updatedBy=?, updatedAt=NOW() WHERE id=?', 'iii', [$estado, $usuario['id'], $idIngrediente]);
    $conexion->commit(); $actualizado = ingredientesPorId($idIngrediente); programasResponder('si', $estado === 1 ? 'Ingrediente activado correctamente' : 'Ingrediente inactivado correctamente', ingredientesFormatear($actualizado, ingredientesDependencias($idIngrediente)));
} catch (Throwable $error) { programasManejarError($error, 'No fue posible cambiar el estado del ingrediente'); }
?>
