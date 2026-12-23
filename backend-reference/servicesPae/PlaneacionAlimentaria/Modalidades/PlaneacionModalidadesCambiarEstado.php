<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionModalidadesHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada(); $idModalidad = modalidadesIdEntrada($entrada['idModalidad'] ?? ''); $estadoTexto = programasTexto($entrada['estado'] ?? '');
    if (!in_array($estadoTexto, ['0', '1'], true)) programasFallar('El estado no es valido', 422, 'estado_invalido');
    global $conexion; $conexion->begin_transaction();
    if (!programasFila('SELECT id FROM PlaneacionModalidadesAlimentarias WHERE id = ? FOR UPDATE', 'i', [$idModalidad])) programasFallar('La modalidad no existe', 404, 'modalidad_no_encontrada');
    $estado = (int)$estadoTexto;
    if ($estado === 0 && programasFila('SELECT id FROM PlaneacionProgramaModalidades WHERE modalidadId = ? AND estado = 1 AND vigente = 1 FOR UPDATE', 'i', [$idModalidad])) programasFallar('No es posible inactivar la modalidad porque tiene asignaciones activas a programas', 409, 'modalidad_con_asignaciones_activas');
    modalidadesEjecutar('UPDATE PlaneacionModalidadesAlimentarias SET estado = ?, updatedBy = ?, updatedAt = NOW() WHERE id = ?', 'iii', [$estado, $usuario['id'], $idModalidad]);
    $conexion->commit(); programasResponder('si', $estado === 1 ? 'Modalidad activada correctamente' : 'Modalidad inactivada correctamente', modalidadesPorId($idModalidad));
} catch (Throwable $error) { programasManejarError($error, 'No fue posible cambiar el estado de la modalidad'); }
?>
