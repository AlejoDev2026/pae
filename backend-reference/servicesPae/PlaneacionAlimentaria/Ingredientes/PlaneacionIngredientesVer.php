<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionIngredientesHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $idIngrediente = ingredientesId(programasParametro('idIngrediente', ''));
    $ingrediente = ingredientesPorId($idIngrediente);
    if (!$ingrediente) programasFallar('El ingrediente no existe', 404, 'ingrediente_no_encontrado');
    programasResponder('si', 'Ingrediente consultado correctamente', ingredientesFormatear($ingrediente, ingredientesDependencias($idIngrediente)));
} catch (Throwable $error) { programasManejarError($error, 'No fue posible consultar el ingrediente'); }
?>
