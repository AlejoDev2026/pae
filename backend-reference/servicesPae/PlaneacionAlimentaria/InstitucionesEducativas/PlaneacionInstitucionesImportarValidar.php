<?php
require_once __DIR__ . '/PlaneacionInstitucionesHelper.php';
try {
    programasValidarMetodo('POST'); programasUsuarioAutenticado();
    $filas = programasEntrada()['filas'] ?? [];
    if (!is_array($filas) || count($filas) < 1 || count($filas) > 500) programasFallar('El archivo no contiene una cantidad valida de filas', 422, 'archivo_invalido');
    programasResponder('si', 'Archivo validado correctamente', institucionesValidarFilasImportacion($filas));
} catch (Throwable $error) { institucionesResponderError($error, 'No fue posible validar el archivo de instituciones'); }
?>
