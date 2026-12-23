<?php
require_once __DIR__ . '/PlaneacionTerritoriosHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $idPrograma = territoriosId('idPrograma'); territoriosProgramaActivo($idPrograma);
    $q = programasTexto(programasParametro('q', '')); $estado = territoriosEstadoFiltro();
    $where = ['d.estado = 1']; $tipos = 'i'; $valores = [$idPrograma];
    if ($q !== '') { $where[] = '(d.codigoDane LIKE ? OR d.nombre LIKE ?)'; $tipos .= 'ss'; $like = '%' . $q . '%'; array_push($valores, $like, $like); }
    if ($estado !== '') { $where[] = 'COALESCE(pd.estado, 0) = ?'; $tipos .= 'i'; $valores[] = (int)$estado; }
    $filas = programasConsultar('SELECT d.id, d.codigoDane, d.nombre, COALESCE(pd.estado, 0) AS estado FROM PlaneacionDepartamentos d LEFT JOIN PlaneacionProgramaDepartamentos pd ON pd.departamentoId = d.id AND pd.programaId = ? WHERE ' . implode(' AND ', $where) . ' ORDER BY d.nombre ASC', $tipos, $valores);
    programasResponder('si', 'Departamentos consultados correctamente', array_map('territoriosFormatearDepartamento', $filas));
} catch (Throwable $error) { territoriosResponderError($error, 'No fue posible consultar los departamentos'); }
?>
