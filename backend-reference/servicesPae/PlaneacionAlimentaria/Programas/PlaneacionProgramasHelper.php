<?php
declare(strict_types=1);

ini_set('display_errors', '0');
ini_set('display_startup_errors', '0');
error_reporting(E_ALL);
date_default_timezone_set('America/Bogota');

header('Expires: Tue, 01 Jan 2000 00:00:00 GMT');
header('Last-Modified: ' . gmdate('D, d M Y H:i:s') . ' GMT');
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');
header('Pragma: no-cache');
// Orígenes usados por el frontend local y el despliegue oficial. No reflejar
// orígenes arbitrarios: los servicios de Planeación reciben Bearer tokens.
$origen = (string)($_SERVER['HTTP_ORIGIN'] ?? '');
$origenesPermitidos = ['http://localhost:5173', 'https://app.accionporcolombia.com'];
if ($origen !== '' && in_array($origen, $origenesPermitidos, true)) {
    header('Access-Control-Allow-Origin: ' . $origen);
    header('Vary: Origin');
}
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization, Accept, Cache-Control, Pragma');

if (($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'OPTIONS') {
    http_response_code(204);
    exit;
}

require_once __DIR__ . '/../../Inventario/conexion.php';

if (!isset($conexion) || !$conexion instanceof mysqli) {
    http_response_code(500);
    echo json_encode([
        'rpta' => 'no',
        'mensaje' => 'No fue posible iniciar el servicio de programas',
        'error' => 'conexion_no_disponible',
        'data' => []
    ], JSON_UNESCAPED_UNICODE);
    exit;
}

$conexion->set_charset('utf8mb4');

final class PlaneacionProgramasException extends RuntimeException
{
    public $httpStatus;
    public $tipoError;

    public function __construct(string $mensaje, int $httpStatus = 400, string $tipoError = 'validacion_funcional')
    {
        parent::__construct($mensaje);
        $this->httpStatus = $httpStatus;
        $this->tipoError = $tipoError;
    }
}

function programasResponder(string $rpta, string $mensaje, $data = [], array $extra = [], int $httpStatus = 200): void
{
    http_response_code($httpStatus);
    echo json_encode(array_merge(['rpta' => $rpta, 'mensaje' => $mensaje, 'data' => $data], $extra), JSON_UNESCAPED_UNICODE);
    exit;
}

function programasFallar(string $mensaje, int $httpStatus = 400, string $tipoError = 'validacion_funcional'): void
{
    throw new PlaneacionProgramasException($mensaje, $httpStatus, $tipoError);
}

function programasManejarError(Throwable $error, string $mensaje = 'No fue posible procesar la solicitud'): void
{
    global $conexion;
    if ($conexion instanceof mysqli) {
        @$conexion->rollback();
    }

    if ($error instanceof PlaneacionProgramasException) {
        programasResponder('no', $error->getMessage(), [], ['tipoError' => $error->tipoError], $error->httpStatus);
    }

    error_log('[PlaneacionProgramas] ' . $error->getMessage());
    programasResponder('no', $mensaje, [], ['tipoError' => 'error_interno_controlado'], 500);
}

function programasValidarMetodo(string $metodo): void
{
    if (strtoupper($_SERVER['REQUEST_METHOD'] ?? 'GET') !== strtoupper($metodo)) {
        programasFallar('Metodo no permitido', 405, 'metodo_no_permitido');
    }

    // RM-03.05 agrega confirmaciones auditables y cambios de gramajes. El
    // permiso se exige solo en sus mutaciones para no alterar el contrato de
    // los demás servicios ya desplegados de Programas.
    $mutacionesRm0305 = [
        'PlaneacionMenuPreparacionGramajesGuardar.php',
        'PlaneacionMenuPreparacionConfirmar.php',
        'PlaneacionMenuPreparacionConfirmacionAnular.php',
        'PlaneacionMenuPreparacionIngredientesAgregar.php',
        'PlaneacionMenuPreparacionIngredientesRetirar.php',
        'PlaneacionProgramaSedesModalidadesGruposGuardar.php',
        'PlaneacionProgramaSedesModalidadesGruposRetirar.php',
        'PlaneacionProgramaModalidadGrupoRangosGuardar.php',
        'PlaneacionProgramaSedeConfiguracionGuardar.php',
    ];
    $archivo = basename((string)($_SERVER['SCRIPT_FILENAME'] ?? ''));
    if (strtoupper($metodo) === 'POST' && in_array($archivo, $mutacionesRm0305, true)) {
        programasExigirPermiso(programasUsuarioAutenticado(), 'PLANEACION_ALIMENTARIA_GESTIONAR');
    }
}

function programasEntrada(): array
{
    static $entrada = null;
    if ($entrada !== null) return $entrada;

    $raw = file_get_contents('php://input');
    $json = json_decode((string)$raw, true);
    if ($raw !== '' && !is_array($json)) {
        programasFallar('El cuerpo de la solicitud no contiene JSON valido', 400, 'json_invalido');
    }
    $entrada = is_array($json) ? array_merge($_POST, $json) : $_POST;
    return $entrada;
}

function programasParametro(string $nombre, $predeterminado = '')
{
    if (array_key_exists($nombre, $_GET)) return $_GET[$nombre];
    $entrada = programasEntrada();
    return $entrada[$nombre] ?? $predeterminado;
}

function programasVincular(mysqli_stmt $stmt, string $tipos, array &$valores): void
{
    if ($tipos === '') return;
    $referencias = [&$tipos];
    foreach ($valores as $indice => $valor) $referencias[] = &$valores[$indice];
    if (!call_user_func_array([$stmt, 'bind_param'], $referencias)) {
        throw new RuntimeException('No fue posible vincular los parametros de la consulta');
    }
}

function programasConsultar(string $sql, string $tipos = '', array $valores = []): array
{
    global $conexion;
    $stmt = $conexion->prepare($sql);
    if (!$stmt) throw new RuntimeException('No fue posible preparar la consulta');

    try {
        programasVincular($stmt, $tipos, $valores);
        if (!$stmt->execute()) throw new RuntimeException('No fue posible ejecutar la consulta');
        if (!$stmt->store_result()) throw new RuntimeException('No fue posible almacenar el resultado de la consulta');
        $metadata = $stmt->result_metadata();
        if (!$metadata) return [];

        $campos = [];
        $fila = [];
        $referencias = [];
        while ($campo = $metadata->fetch_field()) {
            $campos[] = $campo->name;
            $fila[$campo->name] = null;
            $referencias[] = &$fila[$campo->name];
        }
        call_user_func_array([$stmt, 'bind_result'], $referencias);

        $resultado = [];
        while ($stmt->fetch()) {
            $copia = [];
            foreach ($campos as $campo) $copia[$campo] = $fila[$campo];
            $resultado[] = $copia;
        }
        $metadata->free();
        return $resultado;
    } finally {
        $stmt->close();
    }
}

function programasFila(string $sql, string $tipos = '', array $valores = []): ?array
{
    return programasConsultar($sql, $tipos, $valores)[0] ?? null;
}

function programasEjecutar(string $sql, string $tipos = '', array $valores = []): array
{
    global $conexion;
    $stmt = $conexion->prepare($sql);
    if (!$stmt) throw new RuntimeException('No fue posible preparar la operacion');
    try {
        programasVincular($stmt, $tipos, $valores);
        if (!$stmt->execute()) throw new RuntimeException('No fue posible ejecutar la operacion');
        return ['insertId' => (int)$stmt->insert_id, 'affectedRows' => (int)$stmt->affected_rows];
    } finally {
        $stmt->close();
    }
}

function programasTokenBearer(): string
{
    $cabecera = (string)($_SERVER['HTTP_AUTHORIZATION'] ?? $_SERVER['REDIRECT_HTTP_AUTHORIZATION'] ?? '');
    if ($cabecera === '' && function_exists('getallheaders')) {
        $headers = getallheaders();
        $cabecera = (string)($headers['Authorization'] ?? $headers['authorization'] ?? '');
    }
    if (!preg_match('/^Bearer\s+(.+)$/i', trim($cabecera), $coincidencias)) {
        programasFallar('La sesion es obligatoria', 401, 'sesion_requerida');
    }
    return trim($coincidencias[1]);
}

function programasUsuarioAutenticado(): array
{
    static $usuario = null;
    if ($usuario !== null) return $usuario;

    $usuario = programasFila(
        'SELECT id, nombre, correo, rol FROM usuarios WHERE tokenSesion = ? AND estado = 1 LIMIT 1',
        's',
        [programasTokenBearer()]
    );
    if (!$usuario) programasFallar('La sesion no es valida o ya expiro', 401, 'sesion_invalida');
    $usuario = ['id' => (int)$usuario['id'], 'nombre' => $usuario['nombre'], 'correo' => $usuario['correo'], 'rol' => (int)$usuario['rol']];
    return $usuario;
}

/**
 * Autoriza las mutaciones de Planeación Alimentaria mediante el modelo formal
 * Roles/Permisos. La autenticación Bearer anterior solo demuestra identidad;
 * no concede por sí misma la facultad de modificar configuraciones.
 */
function programasExigirPermiso(array $usuario, string $codigoPermiso): void
{
    global $conexion;
    $rol = programasFila(
        'SELECT esAdministrador FROM Roles WHERE id=? AND estado=1 LIMIT 1',
        'i',
        [(int)$usuario['rol']]
    );
    if (!$rol) programasFallar('No tienes permisos para realizar esta acción', 403, 'permiso_denegado');
    if ((int)$rol['esAdministrador'] === 1) return;

    $permiso = programasFila(
        'SELECT p.id
         FROM Permisos p
         LEFT JOIN UsuariosPermisos up ON up.idUsuario=? AND up.idPermiso=p.id
         LEFT JOIN RolesPermisos rp ON rp.idRol=? AND rp.idPermiso=p.id
         WHERE p.codigo=? AND p.estado=1
           AND COALESCE(up.permitido, IF(rp.idPermiso IS NULL,0,1))=1
         LIMIT 1',
        'iis',
        [(int)$usuario['id'], (int)$usuario['rol'], $codigoPermiso]
    );
    if (!$permiso) programasFallar('No tienes permisos para realizar esta acción', 403, 'permiso_denegado');
}

function programasTexto($valor): string
{
    return trim((string)($valor ?? ''));
}

function programasFechaValida(string $fecha, string $campo): string
{
    $dateTime = DateTime::createFromFormat('Y-m-d', $fecha);
    if (!$dateTime || $dateTime->format('Y-m-d') !== $fecha) {
        programasFallar('La ' . $campo . ' no tiene un formato valido', 422, 'fecha_invalida');
    }
    return $fecha;
}

function programasValidarDatos(array $entrada): array
{
    $nombre = programasTexto($entrada['nombre'] ?? '');
    $anioEscolar = (int)($entrada['anioEscolar'] ?? 0);
    $fechaInicio = programasFechaValida(programasTexto($entrada['fechaInicio'] ?? ''), 'fecha inicial');
    $fechaFin = programasFechaValida(programasTexto($entrada['fechaFin'] ?? ''), 'fecha final');
    $descripcion = programasTexto($entrada['descripcion'] ?? '');
    $estado = isset($entrada['estado']) ? (int)$entrada['estado'] : 1;

    if ($nombre === '' || mb_strlen($nombre, 'UTF-8') > 160) programasFallar('El nombre es obligatorio y debe tener maximo 160 caracteres', 422, 'nombre_invalido');
    if ($anioEscolar < 2000 || $anioEscolar > 9999) programasFallar('El ano escolar no es valido', 422, 'anio_escolar_invalido');
    if ($fechaFin < $fechaInicio) programasFallar('La fecha final no puede ser anterior a la fecha inicial', 422, 'rango_fechas_invalido');
    if (mb_strlen($descripcion, 'UTF-8') > 5000) programasFallar('La descripcion supera el limite permitido', 422, 'descripcion_invalida');
    if (!in_array($estado, [0, 1], true)) programasFallar('El estado no es valido', 422, 'estado_invalido');

    return compact('nombre', 'anioEscolar', 'fechaInicio', 'fechaFin', 'descripcion', 'estado');
}

function programasFormatear(array $programa): array
{
    return [
        'id' => (int)$programa['id'], 'codigo' => $programa['codigo'], 'nombre' => $programa['nombre'],
        'anioEscolar' => (int)$programa['anioEscolar'], 'fechaInicio' => $programa['fechaInicio'], 'fechaFin' => $programa['fechaFin'],
        'descripcion' => $programa['descripcion'], 'estado' => (int)$programa['estado'], 'createdAt' => $programa['createdAt'], 'updatedAt' => $programa['updatedAt']
    ];
}

function programasPorId(int $idPrograma): ?array
{
    if ($idPrograma <= 0) programasFallar('El programa es obligatorio', 422, 'id_programa_invalido');
    $programa = programasFila('SELECT id, codigo, nombre, anioEscolar, fechaInicio, fechaFin, descripcion, estado, createdAt, updatedAt FROM PlaneacionProgramas WHERE id = ? LIMIT 1', 'i', [$idPrograma]);
    return $programa ? programasFormatear($programa) : null;
}

function programasCodigoNuevo(int $anioEscolar): string
{
    return 'PGR-' . $anioEscolar . '-' . strtoupper(bin2hex(random_bytes(4)));
}
?>
