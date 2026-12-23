<?php
declare(strict_types=1);

require_once __DIR__ . '/PlaneacionCoberturasHelper.php';

try {
    programasValidarMetodo('POST');
    $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada();
    $programaId = coberturasId($entrada['programaId'] ?? '', 'programa');
    coberturasProgramaOperativo($programaId);
    $resultado = coberturasValidarFilasImportacion($entrada, $programaId, (int)$usuario['id']);
    unset($resultado['filas']);
    programasResponder('si', 'Validación de formato completada', $resultado);
} catch (Throwable $error) {
    programasManejarError($error, 'No fue posible validar el formato de coberturas');
}
?>
