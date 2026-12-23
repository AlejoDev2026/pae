<?php

function exigirPermiso(mysqli $conexion, string $codigoPermiso): array
{
    $correo = trim((string)($_POST['correoSesion'] ?? $_GET['correoSesion'] ?? ''));
    $token = trim((string)($_POST['tokenSesion'] ?? $_GET['tokenSesion'] ?? ''));

    if ($correo === '' || $token === '') {
        http_response_code(401);
        echo json_encode(['rpta' => 'no', 'mensaje' => 'La sesión no está disponible', 'error' => 'Missing session']);
        exit;
    }

    $sql = "SELECT u.id, u.rol, r.esAdministrador
            FROM usuarios u
            INNER JOIN Roles r ON r.id = u.rol AND r.estado = 1
            WHERE u.correo = ? AND u.tokenSesion = ? AND u.estado = 1
            LIMIT 1";
    $stmt = $conexion->prepare($sql);
    if (!$stmt) {
        http_response_code(500);
        echo json_encode(['rpta' => 'no', 'mensaje' => 'No fue posible validar los permisos', 'error' => 'Permission query failed']);
        exit;
    }

    $stmt->bind_param('ss', $correo, $token);
    $stmt->execute();
    $stmt->bind_result($idUsuario, $idRol, $esAdministrador);
    if (!$stmt->fetch()) {
        $stmt->close();
        http_response_code(403);
        echo json_encode(['rpta' => 'no', 'mensaje' => 'No tienes permisos para realizar esta acción', 'error' => 'Forbidden']);
        exit;
    }
    $stmt->close();

    if ((int)$esAdministrador !== 1) {
        $sqlPermiso = "SELECT p.id
                       FROM Permisos p
                       LEFT JOIN UsuariosPermisos up
                         ON up.idUsuario = ? AND up.idPermiso = p.id
                       LEFT JOIN RolesPermisos rp
                         ON rp.idRol = ? AND rp.idPermiso = p.id
                       WHERE p.codigo = ? AND p.estado = 1
                         AND (up.permitido = 1 OR (up.idPermiso IS NULL AND rp.idPermiso IS NOT NULL))
                       LIMIT 1";
        $stmtPermiso = $conexion->prepare($sqlPermiso);
        if (!$stmtPermiso) {
            http_response_code(500);
            echo json_encode(['rpta' => 'no', 'mensaje' => 'No fue posible validar los permisos', 'error' => $conexion->error]);
            exit;
        }
        $stmtPermiso->bind_param('iis', $idUsuario, $idRol, $codigoPermiso);
        if (!$stmtPermiso->execute()) {
            $stmtPermiso->close();
            http_response_code(500);
            echo json_encode(['rpta' => 'no', 'mensaje' => 'No fue posible validar los permisos', 'error' => 'Permission execution failed']);
            exit;
        }
        $stmtPermiso->store_result();
        $permitido = $stmtPermiso->num_rows > 0;
        $stmtPermiso->close();
        if (!$permitido) {
            http_response_code(403);
            echo json_encode(['rpta' => 'no', 'mensaje' => 'No tienes permisos para realizar esta acción', 'error' => 'Forbidden']);
            exit;
        }
    }

    return ['id' => (int)$idUsuario, 'rol' => (int)$idRol, 'esAdministrador' => (int)$esAdministrador === 1];
}

function obtenerPermisosUsuario(mysqli $conexion, int $idUsuario, int $idRol, bool $esAdministrador = false): array
{
    if ($esAdministrador) {
        $sql = 'SELECT codigo FROM Permisos WHERE estado = 1 ORDER BY codigo';
        $stmt = $conexion->prepare($sql);
    } else {
        $sql = "SELECT p.codigo
                FROM Permisos p
                LEFT JOIN UsuariosPermisos up
                  ON up.idUsuario = ? AND up.idPermiso = p.id
                LEFT JOIN RolesPermisos rp
                  ON rp.idRol = ? AND rp.idPermiso = p.id
                WHERE p.estado = 1
                  AND COALESCE(up.permitido, IF(rp.idPermiso IS NULL, 0, 1)) = 1
                ORDER BY p.codigo";
        $stmt = $conexion->prepare($sql);
    }

    if (!$stmt) return [];
    if (!$esAdministrador) $stmt->bind_param('ii', $idUsuario, $idRol);
    if (!$stmt->execute()) { $stmt->close(); return []; }
    $stmt->bind_result($codigo);
    $permisos = [];
    while ($stmt->fetch()) $permisos[] = $codigo;
    $stmt->close();
    return $permisos;
}

