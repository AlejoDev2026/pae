<?php
require_once __DIR__ . '/PlaneacionTerritoriosHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $idPrograma = territoriosId('idPrograma'); $idDepartamento = territoriosId('idDepartamento'); territoriosProgramaActivo($idPrograma);
    if (!programasFila('SELECT id FROM PlaneacionProgramaDepartamentos WHERE programaId = ? AND departamentoId = ? AND estado = 1 LIMIT 1', 'ii', [$idPrograma, $idDepartamento])) programasFallar('El departamento no esta habilitado para el programa seleccionado', 409, 'departamento_no_habilitado');
    $q = programasTexto(programasParametro('q', '')); $estado = territoriosEstadoFiltro();
    $where = ['m.departamentoId = ?', 'm.estado = 1']; $tipos = 'ii'; $valores = [$idPrograma, $idDepartamento];
    if ($q !== '') { $where[] = '(m.codigoDane LIKE ? OR m.nombre LIKE ?)'; $tipos .= 'ss'; $like = '%' . $q . '%'; array_push($valores, $like, $like); }
    if ($estado !== '') { $where[] = 'COALESCE(pm.estado, 0) = ?'; $tipos .= 'i'; $valores[] = (int)$estado; }
    $filas = programasConsultar('SELECT m.id, m.codigoDane, m.nombre, COALESCE(pm.estado, 0) AS estado FROM PlaneacionMunicipios m LEFT JOIN PlaneacionProgramaMunicipios pm ON pm.municipioId = m.id AND pm.programaId = ? WHERE ' . implode(' AND ', $where) . ' ORDER BY m.nombre', $tipos, $valores);
    programasResponder('si', 'Municipios consultados correctamente', array_map('territoriosFormatearMunicipio', $filas));
} catch (Throwable $error) { territoriosResponderError($error, 'No fue posible consultar los municipios'); }
?>
