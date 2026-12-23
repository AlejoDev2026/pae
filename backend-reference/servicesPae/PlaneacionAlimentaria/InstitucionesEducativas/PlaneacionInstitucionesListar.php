<?php
require_once __DIR__ . '/PlaneacionInstitucionesHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $q = programasTexto(programasParametro('q', '')); $departamentoId = programasTexto(programasParametro('departamentoId', '')); $municipioId = programasTexto(programasParametro('municipioId', '')); $tipoZona = strtoupper(programasTexto(programasParametro('tipoZona', ''))); $estado = programasTexto(programasParametro('estado', ''));
    $pagina = max(1, (int)programasParametro('pagina', 1)); $limite = min(100, max(1, (int)programasParametro('limite', 10)));
    if ($departamentoId !== '' && !preg_match('/^[1-9][0-9]*$/', $departamentoId)) programasFallar('El departamento no es valido', 422, 'departamento_invalido');
    if ($municipioId !== '' && !preg_match('/^[1-9][0-9]*$/', $municipioId)) programasFallar('El municipio no es valido', 422, 'municipio_invalido');
    if ($tipoZona !== '' && !in_array($tipoZona, ['RURAL', 'URBANO'], true)) programasFallar('El tipo de zona no es valido', 422, 'tipo_zona_invalido');
    if ($estado !== '' && !in_array($estado, ['0', '1'], true)) programasFallar('El estado no es valido', 422, 'estado_invalido');
    $where = []; $tipos = ''; $valores = [];
    if ($q !== '') { $where[] = '(i.nombre LIKE ? OR i.codigoDane LIKE ? OR m.nombre LIKE ? OR d.nombre LIKE ?)'; $like = '%' . $q . '%'; $tipos .= 'ssss'; array_push($valores, $like, $like, $like, $like); }
    if ($departamentoId !== '') { $where[] = 'd.id = ?'; $tipos .= 'i'; $valores[] = (int)$departamentoId; }
    if ($municipioId !== '') { $where[] = 'm.id = ?'; $tipos .= 'i'; $valores[] = (int)$municipioId; }
    if ($tipoZona !== '') { $where[] = 'i.tipoZona = ?'; $tipos .= 's'; $valores[] = $tipoZona; }
    if ($estado !== '') { $where[] = 'i.estado = ?'; $tipos .= 'i'; $valores[] = (int)$estado; }
    $from = ' FROM PlaneacionInstitucionesEducativas i INNER JOIN PlaneacionMunicipios m ON m.id = i.municipioId INNER JOIN PlaneacionDepartamentos d ON d.id = m.departamentoId'; $whereSql = $where ? ' WHERE ' . implode(' AND ', $where) : '';
    $total = (int)(programasFila('SELECT COUNT(*) AS total' . $from . $whereSql, $tipos, $valores)['total'] ?? 0);
    $listaValores = $valores; $listaValores[] = $limite; $listaValores[] = ($pagina - 1) * $limite;
    $filas = programasConsultar('SELECT i.id, i.codigoDane, i.nombre, d.id AS departamentoId, d.nombre AS departamento, m.id AS municipioId, m.nombre AS municipio, i.tipoZona, i.direccion, i.telefono, i.correoInstitucional, i.observaciones, i.estado, i.createdAt, i.updatedAt' . $from . $whereSql . ' ORDER BY i.nombre ASC, i.id DESC LIMIT ? OFFSET ?', $tipos . 'ii', $listaValores);
    programasResponder('si', 'Instituciones consultadas correctamente', array_map('institucionesFormatear', $filas), ['total' => $total, 'pagina' => $pagina, 'limite' => $limite, 'totalPaginas' => max(1, (int)ceil($total / $limite))]);
} catch (Throwable $error) { institucionesResponderError($error, 'No fue posible consultar las instituciones'); }
?>
