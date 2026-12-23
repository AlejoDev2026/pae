<?php
declare(strict_types=1);

/** Funciones puras: no cargan configuración, HTTP ni conexión MySQL. */
function coberturasReferenciaCrearFirmada(string $secreto, int $programaId, int $usuarioId, int $filas, int $emitidaEn, int $venceEn): string
{
    $datos = ['programaId' => $programaId, 'usuarioId' => $usuarioId, 'emitidaEn' => $emitidaEn, 'venceEn' => $venceEn, 'filas' => $filas];
    $json = json_encode($datos, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    if (!is_string($json)) throw new RuntimeException('plantilla_incompatible');
    $cuerpo = rtrim(strtr(base64_encode($json), '+/', '-_'), '=');
    return $cuerpo . '.' . hash_hmac('sha256', $cuerpo, $secreto);
}

function coberturasReferenciaValidarFirmada(string $referencia, string $secreto, int $programaId, int $usuarioId, int $ahora): array
{
    $partes = explode('.', $referencia, 2);
    if (count($partes) !== 2 || !hash_equals(hash_hmac('sha256', $partes[0], $secreto), $partes[1])) throw new RuntimeException('plantilla_incompatible');
    $cuerpo = strtr($partes[0], '-_', '+/');
    $cuerpo .= str_repeat('=', (4 - strlen($cuerpo) % 4) % 4);
    $json = base64_decode($cuerpo, true); $datos = is_string($json) ? json_decode($json, true) : null;
    if (!is_array($datos) || (int)($datos['programaId'] ?? 0) !== $programaId || (int)($datos['usuarioId'] ?? 0) !== $usuarioId || !isset($datos['filas'], $datos['emitidaEn'], $datos['venceEn'])) throw new RuntimeException('plantilla_incompatible');
    // venceEn es exclusivo: en ese mismo segundo el formato deja de ser válido.
    if ((int)$datos['venceEn'] <= $ahora) throw new RuntimeException('plantilla_vencida');
    return $datos;
}
?>
