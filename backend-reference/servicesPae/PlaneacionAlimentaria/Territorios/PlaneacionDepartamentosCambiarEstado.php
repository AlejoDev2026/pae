<?php
require_once __DIR__ . '/PlaneacionTerritoriosHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado();
    $idPrograma = territoriosId('idPrograma'); $idDepartamento = territoriosId('idDepartamento'); $estado = territoriosEstado(); territoriosProgramaActivo($idPrograma);
    global $conexion; $conexion->begin_transaction();
    $departamento = programasFila('SELECT id FROM PlaneacionDepartamentos WHERE id = ? AND estado = 1 FOR UPDATE', 'i', [$idDepartamento]);
    if (!$departamento) programasFallar('El departamento no existe o no esta disponible', 404, 'departamento_no_encontrado');
    if ($estado === 0 && programasFila('SELECT pm.id FROM PlaneacionProgramaMunicipios pm INNER JOIN PlaneacionMunicipios m ON m.id = pm.municipioId WHERE pm.programaId = ? AND pm.estado = 1 AND m.departamentoId = ? LIMIT 1', 'ii', [$idPrograma, $idDepartamento])) programasFallar('No puedes deshabilitar el departamento porque tiene municipios habilitados para este programa', 409, 'municipios_habilitados');
    $relacion = programasFila('SELECT id FROM PlaneacionProgramaDepartamentos WHERE programaId = ? AND departamentoId = ? FOR UPDATE', 'ii', [$idPrograma, $idDepartamento]);
    if ($relacion) programasEjecutar('UPDATE PlaneacionProgramaDepartamentos SET estado = ?, updatedBy = ?, updatedAt = NOW() WHERE id = ?', 'iii', [$estado, $usuario['id'], $relacion['id']]);
    else programasEjecutar('INSERT INTO PlaneacionProgramaDepartamentos (programaId, departamentoId, estado, createdBy, updatedBy) VALUES (?, ?, ?, ?, ?)', 'iiiii', [$idPrograma, $idDepartamento, $estado, $usuario['id'], $usuario['id']]);
    $conexion->commit(); programasResponder('si', $estado ? 'Departamento habilitado correctamente' : 'Departamento deshabilitado correctamente');
} catch (Throwable $error) { territoriosResponderError($error, 'No fue posible actualizar el departamento'); }
?>
