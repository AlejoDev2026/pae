<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionUnidadesMedidaHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $idUnidad = unidadesMedidaId(programasParametro('idUnidad', ''));
    $unidad = unidadesMedidaPorId($idUnidad);
    if (!$unidad) programasFallar('La unidad de medida no existe', 404, 'unidad_no_encontrada');
    programasResponder('si', 'Unidad de medida consultada correctamente', unidadesMedidaFormatear($unidad, unidadesMedidaDependencias($idUnidad)));
} catch (Throwable $error) { programasManejarError($error, 'No fue posible consultar la unidad de medida'); }
?>
