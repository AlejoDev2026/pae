<?php
require_once __DIR__ . '/PlaneacionTerritoriosHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado();
    $idPrograma = territoriosId('idPrograma'); $idMunicipio = territoriosId('idMunicipio'); $estado = territoriosEstado(); territoriosProgramaActivo($idPrograma);
    global $conexion; $conexion->begin_transaction();
    $municipio = programasFila('SELECT id, departamentoId FROM PlaneacionMunicipios WHERE id = ? AND estado = 1 FOR UPDATE', 'i', [$idMunicipio]);
    if (!$municipio) programasFallar('El municipio no existe o no esta disponible', 404, 'municipio_no_encontrado');
    if ($estado === 1 && !programasFila('SELECT id FROM PlaneacionProgramaDepartamentos WHERE programaId = ? AND departamentoId = ? AND estado = 1 FOR UPDATE', 'ii', [$idPrograma, $municipio['departamentoId']])) programasFallar('Primero debes habilitar el departamento para este programa', 409, 'departamento_no_habilitado');
    $relacion = programasFila('SELECT id FROM PlaneacionProgramaMunicipios WHERE programaId = ? AND municipioId = ? FOR UPDATE', 'ii', [$idPrograma, $idMunicipio]);
    if ($relacion) programasEjecutar('UPDATE PlaneacionProgramaMunicipios SET estado = ?, updatedBy = ?, updatedAt = NOW() WHERE id = ?', 'iii', [$estado, $usuario['id'], $relacion['id']]);
    else programasEjecutar('INSERT INTO PlaneacionProgramaMunicipios (programaId, municipioId, estado, createdBy, updatedBy) VALUES (?, ?, ?, ?, ?)', 'iiiii', [$idPrograma, $idMunicipio, $estado, $usuario['id'], $usuario['id']]);
    $conexion->commit(); programasResponder('si', $estado ? 'Municipio habilitado correctamente' : 'Municipio deshabilitado correctamente');
} catch (Throwable $error) { territoriosResponderError($error, 'No fue posible actualizar el municipio'); }
?>
