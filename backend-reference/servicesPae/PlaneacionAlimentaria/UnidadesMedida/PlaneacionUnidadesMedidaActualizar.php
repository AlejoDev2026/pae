<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionUnidadesMedidaHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada(); $idUnidad = unidadesMedidaId($entrada['idUnidad'] ?? '');
    $datos = unidadesMedidaValidarDatos($entrada);
    global $conexion; $conexion->begin_transaction();
    $unidad = unidadesMedidaPorId($idUnidad, true);
    if (!$unidad) programasFallar('La unidad de medida no existe', 404, 'unidad_no_encontrada');
    if (array_key_exists('esUnidadBase', $entrada)) {
        $baseEntrada = programasTexto($entrada['esUnidadBase']);
        if (!in_array($baseEntrada, ['', '1'], true) || (($baseEntrada === '1') !== ($unidad['esUnidadBase'] === 1))) {
            programasFallar('El indicador de unidad base no puede modificarse', 409, 'unidad_base_protegida');
        }
    }
    $dependencias = unidadesMedidaDependencias($idUnidad, true);
    $esBase = $unidad['esUnidadBase'] === 1;
    $cambiaCuantitativo = $datos['codigo'] !== $unidad['codigo'] || $datos['dimension'] !== $unidad['dimension'] || $datos['factorBase'] !== $unidad['factorBase'];
    if ($cambiaCuantitativo && programasFila('SELECT pug.productoId FROM PlaneacionProductosUnidadesGramaje pug INNER JOIN PlaneacionProgramaGramajes pg ON pg.productoId=pug.productoId WHERE pug.unidadMedidaId=? LIMIT 1 FOR UPDATE', 'i', [$idUnidad])) programasFallar('No es posible modificar código, dimensión ni factor de una unidad utilizada por productos con gramajes', 409, 'unidad_con_gramajes');
    if ($esBase && $cambiaCuantitativo) programasFallar('No es posible modificar código, dimensión ni factor de una unidad base', 409, 'unidad_base_protegida');
    if ($esBase && $unidad['factorBase'] !== '1.000000000') programasFallar('La unidad base tiene una configuración inválida y no puede modificarse', 409, 'unidad_base_inconsistente');
    if (!$esBase && $cambiaCuantitativo && $dependencias['total'] > 0) programasFallar('No es posible modificar campos cuantitativos de una unidad con dependencias', 409, 'unidad_con_dependencias');
    if (!$esBase && $datos['dimension'] !== $unidad['dimension'] && !unidadesMedidaBaseActiva($datos['dimension'], true)) programasFallar('No existe una unidad base activa para la nueva dimensión', 409, 'unidad_base_no_disponible');
    if (programasFila('SELECT id FROM PlaneacionUnidadesMedida WHERE codigo = ? AND id <> ? FOR UPDATE', 'si', [$datos['codigo'], $idUnidad])) programasFallar('El código de unidad de medida ya se encuentra registrado', 409, 'codigo_duplicado');
    unidadesMedidaEjecutar('UPDATE PlaneacionUnidadesMedida SET codigo=?, nombre=?, simbolo=?, dimension=?, factorBase=?, updatedBy=?, updatedAt=NOW() WHERE id=?', 'sssssii', [$datos['codigo'], $datos['nombre'], $datos['simbolo'], $datos['dimension'], $datos['factorBase'], $usuario['id'], $idUnidad]);
    $conexion->commit(); programasResponder('si', 'Unidad de medida actualizada correctamente', unidadesMedidaFormatear(unidadesMedidaPorId($idUnidad), unidadesMedidaDependencias($idUnidad)));
} catch (Throwable $error) { programasManejarError($error, 'No fue posible actualizar la unidad de medida'); }
?>
