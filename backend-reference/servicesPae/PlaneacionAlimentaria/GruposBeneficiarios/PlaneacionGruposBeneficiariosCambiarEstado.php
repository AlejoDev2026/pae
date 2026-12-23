<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramaModalidadGruposHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada();
    $idGrupo = gruposBeneficiariosIdEntrada($entrada['idGrupo'] ?? ''); $estadoTexto = programasTexto($entrada['estado'] ?? '');
    if (!in_array($estadoTexto, ['0', '1'], true)) programasFallar('El estado no es valido', 422, 'estado_invalido');
    global $conexion; $conexion->begin_transaction();
    if (!programasFila('SELECT id FROM PlaneacionGruposBeneficiarios WHERE id = ? FOR UPDATE', 'i', [$idGrupo])) programasFallar('El grupo de beneficiarios no existe', 404, 'grupo_no_encontrado');
    $estado = (int)$estadoTexto;
    $fechaHoy = gruposConfiguracionHoy();
    if ($estado === 0 && programasFila('SELECT id FROM PlaneacionProgramaModalidadGruposBeneficiarios WHERE grupoBeneficiarioId = ? AND cancelada = 0 AND (vigenciaHasta IS NULL OR vigenciaHasta >= ?) FOR UPDATE', 'is', [$idGrupo, $fechaHoy])) programasFallar('No es posible inactivar el grupo porque tiene configuraciones futuras o todavía aplicables', 409, 'grupo_con_configuraciones_activas');
    gruposBeneficiariosEjecutar('UPDATE PlaneacionGruposBeneficiarios SET estado = ?, updatedBy = ?, updatedAt = NOW() WHERE id = ?', 'iii', [$estado, $usuario['id'], $idGrupo]);
    $conexion->commit(); programasResponder('si', $estado === 1 ? 'Grupo de beneficiarios activado correctamente' : 'Grupo de beneficiarios inactivado correctamente', gruposBeneficiariosPorId($idGrupo));
} catch (Throwable $error) { programasManejarError($error, 'No fue posible cambiar el estado del grupo de beneficiarios'); }
?>
