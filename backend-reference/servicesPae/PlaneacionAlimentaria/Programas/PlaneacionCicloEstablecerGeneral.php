<?php
declare(strict_types=1);

require_once __DIR__ . '/PlaneacionMenusCiclosHelper.php';

try {
    programasValidarMetodo('POST');
    programasUsuarioAutenticado();
    pmcAutorizar();

    programasFallar('La clasificación de ciclos de menús ya no está disponible', 410, 'ciclo_general_retirado');
} catch (Throwable $e) {
    programasManejarError($e, 'No fue posible procesar la operación de ciclo');
}
?>
