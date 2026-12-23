<?php
require_once __DIR__ . '/PlaneacionTerritoriosHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado(); $idPrograma = territoriosId('idPrograma'); territoriosProgramaActivo($idPrograma);
    $filas = programasConsultar('SELECT d.id, d.codigoDane, d.nombre FROM PlaneacionProgramaDepartamentos pd INNER JOIN PlaneacionDepartamentos d ON d.id = pd.departamentoId WHERE pd.programaId = ? AND pd.estado = 1 AND d.estado = 1 ORDER BY d.nombre', 'i', [$idPrograma]);
    programasResponder('si', 'Departamentos habilitados consultados correctamente', array_map('territoriosFormatearDepartamentoHabilitado', $filas));
} catch (Throwable $error) { territoriosResponderError($error, 'No fue posible consultar los departamentos habilitados'); }
?>
