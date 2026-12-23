<?php
date_default_timezone_set("America/Bogota");


$modoPruebas = getenv('PAE_TESTING') === '1';

if ($modoPruebas) {
    $DB_HOST = getenv('PAE_TEST_DB_HOST');
    $DB_NAME = getenv('PAE_TEST_DB_NAME');
    $DB_USER = getenv('PAE_TEST_DB_USER');
    $DB_PASS = getenv('PAE_TEST_DB_PASS');
    $puertoPruebas = getenv('PAE_TEST_DB_PORT');

    if ($DB_HOST !== 'localhost' || $DB_NAME !== 'accionpo_pae' || $DB_USER !== 'pae_local' || $DB_PASS === false || $DB_PASS === '' || ($puertoPruebas !== false && $puertoPruebas !== '3306')) {
        http_response_code(500);
        echo json_encode(['rpta' => false, 'mensaje' => 'Configuración local de pruebas incompleta o no autorizada'], JSON_UNESCAPED_UNICODE);
        exit;
    }
    $DB_PORT = 3306;
} else {
    $DB_HOST = "localhost";
    $DB_NAME = "accionpo_pae";
    $DB_USER = "accionpo_pae";
    $DB_PASS = "o#Ao0?ZEEec0s).i";
    $DB_PORT = 3306;
}

$conexion = new mysqli($DB_HOST, $DB_USER, $DB_PASS, $DB_NAME, $DB_PORT);

if ($conexion->connect_errno) {
    http_response_code(500);

    echo json_encode([
        "rpta" => false,
        "mensaje" => "Error de conexión a la base de datos",
        "error" => $conexion->connect_error
    ], JSON_UNESCAPED_UNICODE);

    exit;
}

$conexion->set_charset("utf8mb4");

/*
|--------------------------------------------------------------------------
| Alias de conexión
|--------------------------------------------------------------------------
| Se dejan varios alias para mantener compatibilidad con servicios anteriores.
| Así cualquier servicio puede usar $conexion, $mysqli, $conn o $con.
|--------------------------------------------------------------------------
*/

$mysqli = $conexion;
$conn = $conexion;
$con = $conexion;
?>
