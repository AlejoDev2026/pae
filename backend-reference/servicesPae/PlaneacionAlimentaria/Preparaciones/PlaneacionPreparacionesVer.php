<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionPreparacionesHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $idPreparacion = preparacionesId(programasParametro('idPreparacion', ''));
    $preparacion = preparacionesPorId($idPreparacion);
    if (!$preparacion) programasFallar('La preparación no existe', 404, 'preparacion_no_encontrada');
    $preparacion['productos'] = preparacionesComposicion($idPreparacion);
    programasResponder('si', 'Preparación consultada correctamente', $preparacion);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible consultar la preparación'); }
?>
