<?php
declare(strict_types=1);

if ($argc < 3 || $argc > 5) { fwrite(STDERR, "Uso: php ejecutar_endpoint_rm0305.php <endpoint> <json> [GET|POST] [token]\n"); exit(2); }
$entrada = json_decode(base64_decode($argv[2], true), true);
if (json_last_error() !== JSON_ERROR_NONE) { fwrite(STDERR, "JSON de entrada invalido\n"); exit(2); }
if (!is_array($entrada)) { fwrite(STDERR, "JSON de entrada invalido\n"); exit(2); }
$_SERVER['REQUEST_METHOD'] = $argv[3] ?? 'POST';
$_SERVER['HTTP_AUTHORIZATION'] = 'Bearer ' . ($argv[4] ?? 'TEST_RM0305_TOKEN');
$_SERVER['SCRIPT_FILENAME'] = $argv[1];
$_POST = $entrada;
if ($_SERVER['REQUEST_METHOD'] === 'GET') $_GET = $entrada;
require $argv[1];
