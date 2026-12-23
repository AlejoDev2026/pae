<?php
require_once __DIR__ . '/PlaneacionProgramasHelper.php';
try {
    programasValidarMetodo('GET');
    programasUsuarioAutenticado();
    $busqueda = programasTexto(programasParametro('q', ''));
    $anioEscolar = (int)programasParametro('anioEscolar', 0);
    $estadoRaw = programasParametro('estado', '');
    $pagina = max(1, (int)programasParametro('pagina', 1));
    $limite = min(100, max(1, (int)programasParametro('limite', 10)));
    if ($estadoRaw !== '' && !in_array((int)$estadoRaw, [0, 1], true)) programasFallar('El estado no es valido', 422, 'estado_invalido');
    if ($anioEscolar !== 0 && ($anioEscolar < 2000 || $anioEscolar > 9999)) programasFallar('El ano escolar no es valido', 422, 'anio_escolar_invalido');

    $where = [];
    $tipos = '';
    $valores = [];
    if ($busqueda !== '') { $where[] = '(codigo LIKE ? OR nombre LIKE ?)'; $like = '%' . $busqueda . '%'; $tipos .= 'ss'; array_push($valores, $like, $like); }
    if ($anioEscolar > 0) { $where[] = 'anioEscolar = ?'; $tipos .= 'i'; $valores[] = $anioEscolar; }
    if ($estadoRaw !== '') { $where[] = 'estado = ?'; $tipos .= 'i'; $valores[] = (int)$estadoRaw; }
    $whereSql = $where ? ' WHERE ' . implode(' AND ', $where) : '';
    $total = (int)(programasFila('SELECT COUNT(*) AS total FROM PlaneacionProgramas' . $whereSql, $tipos, $valores)['total'] ?? 0);
    $offset = ($pagina - 1) * $limite;
    $listaValores = $valores; $listaValores[] = $limite; $listaValores[] = $offset;
    $filas = programasConsultar('SELECT id, codigo, nombre, anioEscolar, fechaInicio, fechaFin, descripcion, estado, createdAt, updatedAt FROM PlaneacionProgramas' . $whereSql . ' ORDER BY anioEscolar DESC, nombre ASC, id DESC LIMIT ? OFFSET ?', $tipos . 'ii', $listaValores);
    programasResponder('si', 'Programas consultados correctamente', array_map('programasFormatear', $filas), ['total' => $total, 'pagina' => $pagina, 'limite' => $limite, 'totalPaginas' => max(1, (int)ceil($total / $limite))]);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible consultar los programas'); }
?>
