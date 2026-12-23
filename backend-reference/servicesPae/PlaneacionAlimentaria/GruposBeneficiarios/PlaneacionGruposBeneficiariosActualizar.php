<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionGruposBeneficiariosHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada(); $idGrupo = gruposBeneficiariosIdEntrada($entrada['idGrupo'] ?? '');
    $datos = gruposBeneficiariosValidarDatos($entrada);
    global $conexion; $conexion->begin_transaction();
    if (!programasFila('SELECT id FROM PlaneacionGruposBeneficiarios WHERE id = ? FOR UPDATE', 'i', [$idGrupo])) programasFallar('El grupo de beneficiarios no existe', 404, 'grupo_no_encontrado');
    if (programasFila('SELECT id FROM PlaneacionGruposBeneficiarios WHERE codigo = ? AND id <> ? LIMIT 1', 'si', [$datos['codigo'], $idGrupo])) programasFallar('El codigo de grupo ya se encuentra registrado', 409, 'codigo_duplicado');
    gruposBeneficiariosEjecutar('UPDATE PlaneacionGruposBeneficiarios SET codigo = ?, nombre = ?, descripcion = ?, updatedBy = ?, updatedAt = NOW() WHERE id = ?', 'sssii', [$datos['codigo'], $datos['nombre'], $datos['descripcion'] !== '' ? $datos['descripcion'] : null, $usuario['id'], $idGrupo]);
    $conexion->commit(); programasResponder('si', 'Grupo de beneficiarios actualizado correctamente', gruposBeneficiariosPorId($idGrupo));
} catch (Throwable $error) { programasManejarError($error, 'No fue posible actualizar el grupo de beneficiarios'); }
?>
