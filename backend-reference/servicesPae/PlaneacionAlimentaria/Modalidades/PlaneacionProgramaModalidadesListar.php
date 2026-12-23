<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionModalidadesHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $idPrograma = modalidadesIdEntrada(programasParametro('idPrograma', ''), 'programa');
    $programa = programasPorId($idPrograma);
    if (!$programa) programasFallar('El programa no existe', 404, 'programa_no_encontrado');
    $q = programasTexto(programasParametro('q', '')); $estado = programasTexto(programasParametro('estado', ''));
    if ($estado !== '' && !in_array($estado, ['0', '1'], true)) programasFallar('El estado no es valido', 422, 'estado_invalido');
    $where = []; $tipos = 'i'; $valores = [$idPrograma];
    if ($q !== '') { $where[] = '(m.codigo LIKE ? OR m.nombre LIKE ?)'; $like = '%' . $q . '%'; $tipos .= 'ss'; array_push($valores, $like, $like); }
    if ($estado !== '') { $where[] = 'm.estado = ?'; $tipos .= 'i'; $valores[] = (int)$estado; }
    $whereSql = $where ? ' WHERE ' . implode(' AND ', $where) : '';
    $filas = programasConsultar('SELECT m.id, m.codigo, m.nombre, m.descripcion, m.estado, ppm.id AS programaModalidadId, COALESCE(ppm.estado, 0) AS vinculada FROM PlaneacionModalidadesAlimentarias m LEFT JOIN PlaneacionProgramaModalidades ppm ON ppm.modalidadId = m.id AND ppm.programaId = ? AND ppm.estado = 1 AND ppm.vigente = 1' . $whereSql . ' ORDER BY m.nombre ASC, m.id ASC', $tipos, $valores);
    $data = array_map(static function (array $fila): array { return ['id' => (int)$fila['id'], 'codigo' => $fila['codigo'], 'nombre' => $fila['nombre'], 'descripcion' => $fila['descripcion'], 'estado' => (int)$fila['estado'], 'vinculada' => (bool)$fila['vinculada'], 'programaModalidadId' => $fila['programaModalidadId'] === null ? null : (int)$fila['programaModalidadId']]; }, $filas);
    programasResponder('si', 'Modalidades del programa consultadas correctamente', $data, ['programa' => $programa]);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible consultar las modalidades del programa'); }
?>
