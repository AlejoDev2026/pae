<?php
require_once __DIR__ . '/PlaneacionProgramasHelper.php';
try {
    programasValidarMetodo('GET');
    programasUsuarioAutenticado();
    $programa = programasPorId((int)programasParametro('idPrograma', 0));
    if (!$programa) programasFallar('El programa no existe', 404, 'programa_no_encontrado');
    programasResponder('si', 'Programa consultado correctamente', $programa);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible consultar el programa'); }
?>
