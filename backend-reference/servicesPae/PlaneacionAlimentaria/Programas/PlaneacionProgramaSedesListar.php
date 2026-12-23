<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramasHelper.php';

try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $idProgramaTexto = programasTexto(programasParametro('idPrograma', ''));
    $institucionTexto = programasTexto(programasParametro('institucionId', ''));
    foreach (['programa' => $idProgramaTexto, 'institucion' => $institucionTexto] as $campo => $valor) {
        if (!preg_match('/^[1-9][0-9]*$/', $valor)) programasFallar('La ' . $campo . ' es obligatoria y debe ser valida', 422, $campo . '_invalido');
    }
    $idPrograma = (int)$idProgramaTexto; $institucionId = (int)$institucionTexto;
    if (!programasPorId($idPrograma)) programasFallar('El programa no existe', 404, 'programa_no_encontrado');
    $institucion = programasFila('SELECT i.id, i.nombre, i.codigoDane, i.municipioId FROM PlaneacionInstitucionesEducativas i WHERE i.id = ? AND i.estado = 1 LIMIT 1', 'i', [$institucionId]);
    if (!$institucion) programasFallar('La institucion no existe o esta inactiva', 404, 'institucion_no_encontrada');
    if (!programasFila('SELECT pm.id FROM PlaneacionProgramaMunicipios pm INNER JOIN PlaneacionMunicipios m ON m.id=pm.municipioId INNER JOIN PlaneacionProgramaDepartamentos pd ON pd.programaId=pm.programaId AND pd.departamentoId=m.departamentoId AND pd.estado=1 WHERE pm.programaId=? AND pm.municipioId=? AND pm.estado=1 LIMIT 1', 'ii', [$idPrograma, (int)$institucion['municipioId']])) programasFallar('La institucion no pertenece a un territorio activo del programa', 409, 'institucion_fuera_territorio');

    $ciclo = programasFila('SELECT id FROM PlaneacionProgramaInstituciones WHERE programaId = ? AND institucionId = ? AND estado = 1 AND vigente = 1 LIMIT 1', 'ii', [$idPrograma, $institucionId]);
    $q = programasTexto(programasParametro('q', '')); $tipos = 'iiiii'; $valores = [$institucionId, $idPrograma, $idPrograma, $institucionId, $ciclo ? (int)$ciclo['id'] : 0];
    $where = ['s.estado = 1', 'si.fechaFin IS NULL'];
    if ($q !== '') { $where[] = '(s.nombre LIKE ? OR s.codigoDane LIKE ?)'; $tipos .= 'ss'; $like = '%' . $q . '%'; array_push($valores, $like, $like); }
    $sql = 'SELECT DISTINCT s.id AS sedeId, s.nombre, s.codigoDane, s.codigoInterface, s.tipoZona, s.municipioId, (SELECT COUNT(*) FROM PlaneacionSedesInstituciones siv WHERE siv.sedeId=s.id AND siv.fechaFin IS NULL) AS relacionesInstitucionalesVigentes, '
      . 'ps.id AS programaSedeId, ps.programaInstitucionId, COALESCE(ps.estado, 0) AS vinculada '
      . 'FROM PlaneacionSedesEducativas s '
      . 'INNER JOIN PlaneacionSedesInstituciones si ON si.sedeId = s.id AND si.institucionId = ? AND si.fechaFin IS NULL '
      . 'INNER JOIN PlaneacionProgramaMunicipios pms ON pms.municipioId = s.municipioId AND pms.programaId = ? AND pms.estado = 1 '
      . 'INNER JOIN PlaneacionMunicipios ms ON ms.id = s.municipioId '
      . 'INNER JOIN PlaneacionProgramaDepartamentos pds ON pds.programaId = pms.programaId AND pds.departamentoId = ms.departamentoId AND pds.estado = 1 '
      . 'LEFT JOIN PlaneacionProgramaSedes ps ON ps.sedeId = s.id AND ps.programaId = ? AND ps.institucionId = ? AND ps.programaInstitucionId = ? AND ps.estado = 1 AND ps.vigente = 1 '
      . 'WHERE ' . implode(' AND ', $where) . ' ORDER BY s.nombre ASC, s.id ASC';
    $filas = programasConsultar($sql, $tipos, $valores);
    $data = array_map(function (array $fila) use ($institucionId, $ciclo): array {
        $fila['sedeId'] = (int)$fila['sedeId']; $fila['municipioId'] = (int)$fila['municipioId'];
        $fila['relacionesInstitucionalesVigentes'] = (int)$fila['relacionesInstitucionalesVigentes'];
        $fila['relacionInstitucionalAmbigua'] = $fila['relacionesInstitucionalesVigentes'] !== 1;
        $fila['institucionId'] = $institucionId;
        $fila['programaInstitucionId'] = $ciclo ? (int)$ciclo['id'] : null;
        $fila['programaSedeId'] = $fila['programaSedeId'] === null ? null : (int)$fila['programaSedeId'];
        $fila['vinculada'] = (bool)$fila['vinculada'];
        return $fila;
    }, $filas);
    programasResponder('si', 'Sedes disponibles consultadas correctamente', $data, ['institucion' => ['id' => (int)$institucion['id'], 'nombre' => $institucion['nombre'], 'codigoDane' => $institucion['codigoDane']], 'programaInstitucionId' => $ciclo ? (int)$ciclo['id'] : null]);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible consultar las sedes del programa'); }
?>
