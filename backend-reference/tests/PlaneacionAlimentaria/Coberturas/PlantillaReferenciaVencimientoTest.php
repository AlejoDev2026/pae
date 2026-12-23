<?php
declare(strict_types=1);

if (PHP_SAPI !== 'cli') {
    http_response_code(404);
    exit(1);
}

require_once __DIR__ . '/../../../servicesPae/PlaneacionAlimentaria/Coberturas/PlaneacionCoberturasReferenciaImportacion.php';

// Clave exclusivamente de prueba; no corresponde a ningún secreto del hosting.
$secretoPrueba = 'clave-prueba-coberturas-hmac-32-caracteres-minimo-2026';
$ahora = 1800000000; $programa = 41; $usuario = 73; $filas = 12;
$resultados = [];

$probar = static function (string $nombre, string $esperado, callable $accion) use (&$resultados): void {
    try {
        $accion(); $resultado = 'APROBADA';
    } catch (Throwable $error) {
        $resultado = 'FALLIDA';
    }
    $resultados[] = [$nombre, $esperado, $resultado];
};
$debeRechazar = static function (string $nombre, callable $accion, string $motivo) use (&$resultados): void {
    try { $accion(); $resultado = 'FALLIDA'; }
    catch (RuntimeException $error) { $resultado = $error->getMessage() === $motivo ? 'APROBADA' : 'FALLIDA'; }
    $resultados[] = [$nombre, $motivo === 'plantilla_vencida' ? 'Rechazada por vencimiento' : 'Rechazada', $resultado];
};

$vigente = coberturasReferenciaCrearFirmada($secretoPrueba, $programa, $usuario, $filas, $ahora - 10, $ahora + 604800);
$probar('Referencia vigente', 'Aceptada', static function () use ($vigente, $secretoPrueba, $programa, $usuario, $ahora): void { coberturasReferenciaValidarFirmada($vigente, $secretoPrueba, $programa, $usuario, $ahora); });

$vencida = coberturasReferenciaCrearFirmada($secretoPrueba, $programa, $usuario, $filas, $ahora - 604801, $ahora - 1);
$debeRechazar('Referencia vencida', static function () use ($vencida, $secretoPrueba, $programa, $usuario, $ahora): void { coberturasReferenciaValidarFirmada($vencida, $secretoPrueba, $programa, $usuario, $ahora); }, 'plantilla_vencida');

$alterada = substr_replace($vigente, $vigente[0] === 'A' ? 'B' : 'A', 0, 1);
$debeRechazar('Referencia alterada', static function () use ($alterada, $secretoPrueba, $programa, $usuario, $ahora): void { coberturasReferenciaValidarFirmada($alterada, $secretoPrueba, $programa, $usuario, $ahora); }, 'plantilla_incompatible');

$debeRechazar('Clave incorrecta', static function () use ($vigente, $programa, $usuario, $ahora): void { coberturasReferenciaValidarFirmada($vigente, 'otra-clave-prueba-completamente-distinta-2026', $programa, $usuario, $ahora); }, 'plantilla_incompatible');

$enLimite = coberturasReferenciaCrearFirmada($secretoPrueba, $programa, $usuario, $filas, $ahora - 604800, $ahora);
$debeRechazar('Límite de vencimiento', static function () use ($enLimite, $secretoPrueba, $programa, $usuario, $ahora): void { coberturasReferenciaValidarFirmada($enLimite, $secretoPrueba, $programa, $usuario, $ahora); }, 'plantilla_vencida');

$debeRechazar('Programa incorrecto', static function () use ($vigente, $secretoPrueba, $usuario, $ahora): void { coberturasReferenciaValidarFirmada($vigente, $secretoPrueba, 999, $usuario, $ahora); }, 'plantilla_incompatible');

printf("%-30s | %-28s | %s\n", 'Prueba', 'Resultado esperado', 'Resultado');
printf("%s\n", str_repeat('-', 78));
foreach ($resultados as [$prueba, $esperado, $resultado]) printf("%-30s | %-28s | %s\n", $prueba, $esperado, $resultado);
exit(in_array('FALLIDA', array_column($resultados, 2), true) ? 1 : 0);
?>
