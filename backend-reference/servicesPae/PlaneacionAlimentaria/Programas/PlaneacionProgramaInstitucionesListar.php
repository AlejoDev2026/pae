<?php
declare(strict_types=1);

require_once __DIR__ . '/PlaneacionProgramasHelper.php';

try {
    programasValidarMetodo('GET');
    programasUsuarioAutenticado();

    $idProgramaTexto = programasTexto(programasParametro('idPrograma', ''));
    if (!preg_match('/^[1-9][0-9]*$/', $idProgramaTexto)) {
        programasFallar('El programa es obligatorio y debe ser valido', 422, 'programa_invalido');
    }
    $idPrograma = (int)$idProgramaTexto;
    $programa = programasPorId($idPrograma);
    if (!$programa) programasFallar('El programa no existe', 404, 'programa_no_encontrado');

    $q = programasTexto(programasParametro('q', ''));
    $departamentoId = programasTexto(programasParametro('departamentoId', ''));
    $municipioId = programasTexto(programasParametro('municipioId', ''));
    foreach (['departamentoId' => $departamentoId, 'municipioId' => $municipioId] as $campo => $valor) {
        if ($valor !== '' && !preg_match('/^[1-9][0-9]*$/', $valor)) {
            programasFallar('El filtro ' . $campo . ' no es valido', 422, 'filtro_invalido');
        }
    }

    $where = ['i.estado = 1', 'm.estado = 1', 'pm.programaId = ?', 'pm.estado = 1', 'pd.estado = 1'];
    $tipos = 'i';
    $valores = [$idPrograma];
    if ($q !== '') {
        $where[] = '(i.nombre LIKE ? OR i.codigoDane LIKE ?)';
        $tipos .= 'ss'; $like = '%' . $q . '%'; array_push($valores, $like, $like);
    }
    if ($departamentoId !== '') {
        $where[] = 'd.id = ?'; $tipos .= 'i'; $valores[] = (int)$departamentoId;
    }
    if ($municipioId !== '') {
        $where[] = 'm.id = ?'; $tipos .= 'i'; $valores[] = (int)$municipioId;
    }

    $sql = 'SELECT i.id AS institucionId, i.nombre, i.codigoDane, i.tipoZona, '
        . 'm.id AS municipioId, m.nombre AS municipio, d.id AS departamentoId, d.nombre AS departamento, '
        . 'ppi.id AS programaInstitucionId, COALESCE(ppi.estado, 0) AS vinculada, '
        . 'COALESCE((SELECT COUNT(*) FROM PlaneacionProgramaSedes ps WHERE ps.programaId = pm.programaId AND ps.institucionId = i.id AND ps.programaInstitucionId = ppi.id AND ps.estado = 1 AND ps.vigente = 1), 0) AS totalSedesVinculadas '
        . 'FROM PlaneacionInstitucionesEducativas i '
        . 'INNER JOIN PlaneacionMunicipios m ON m.id = i.municipioId '
        . 'INNER JOIN PlaneacionDepartamentos d ON d.id = m.departamentoId '
        . 'INNER JOIN PlaneacionProgramaMunicipios pm ON pm.municipioId = m.id '
        . 'INNER JOIN PlaneacionProgramaDepartamentos pd ON pd.programaId = pm.programaId AND pd.departamentoId = m.departamentoId '
        . 'LEFT JOIN PlaneacionProgramaInstituciones ppi ON ppi.programaId = pm.programaId '
        . 'AND ppi.institucionId = i.id AND ppi.estado = 1 AND ppi.vigente = 1 '
        . 'WHERE ' . implode(' AND ', $where) . ' ORDER BY i.nombre ASC, i.id ASC';
    $filas = programasConsultar($sql, $tipos, $valores);
    $data = array_map(function (array $fila): array {
        $fila['institucionId'] = (int)$fila['institucionId'];
        $fila['municipioId'] = (int)$fila['municipioId'];
        $fila['departamentoId'] = (int)$fila['departamentoId'];
        $fila['programaInstitucionId'] = $fila['programaInstitucionId'] === null ? null : (int)$fila['programaInstitucionId'];
        $fila['vinculada'] = (bool)$fila['vinculada'];
        $fila['totalSedesVinculadas'] = (int)$fila['totalSedesVinculadas'];
        return $fila;
    }, $filas);

    programasResponder('si', 'Instituciones disponibles consultadas correctamente', $data, ['programa' => $programa]);
} catch (Throwable $error) {
    programasManejarError($error, 'No fue posible consultar las instituciones del programa');
}
?>
