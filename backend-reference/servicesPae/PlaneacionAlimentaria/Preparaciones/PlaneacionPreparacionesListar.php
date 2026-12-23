<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionPreparacionesHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $q = programasTexto(programasParametro('q', '')); $estadoTexto = programasTexto(programasParametro('estado', ''));
    $pagina = preparacionesEnteroPositivo(programasParametro('pagina', 1), 'página', 1); $limite = min(100, preparacionesEnteroPositivo(programasParametro('limite', 50), 'límite', 50));
    if ($estadoTexto !== '' && !in_array($estadoTexto, ['0', '1'], true)) programasFallar('El estado no es válido', 422, 'estado_invalido');
    $where = []; $tipos = ''; $valores = [];
    if ($q !== '') { $where[] = '(p.nombre LIKE ? OR p.nombreNormalizado LIKE ? OR p.descripcion LIKE ?)'; $like = '%' . $q . '%'; $tipos .= 'sss'; array_push($valores, $like, $like, $like); }
    if ($estadoTexto !== '') { $where[] = 'p.estado=?'; $tipos .= 'i'; $valores[] = (int)$estadoTexto; }
    $whereSql = $where ? ' WHERE ' . implode(' AND ', $where) : '';
    $total = (int)(programasFila('SELECT COUNT(*) total FROM PlaneacionPreparaciones p' . $whereSql, $tipos, $valores)['total'] ?? 0);
    $lista = array_merge($valores, [$limite, ($pagina - 1) * $limite]);
    $filas = programasConsultar(preparacionesSeleccion() . $whereSql . ' GROUP BY p.id,p.nombre,p.nombreNormalizado,p.descripcion,p.estado,p.createdBy,p.updatedBy,p.createdAt,p.updatedAt ORDER BY p.nombre ASC,p.id ASC LIMIT ? OFFSET ?', $tipos . 'ii', $lista);
    $data = []; foreach ($filas as $fila) $data[] = preparacionesFormatear($fila);
    programasResponder('si', 'Preparaciones consultadas correctamente', $data, ['total' => $total, 'pagina' => $pagina, 'limite' => $limite, 'totalPaginas' => max(1, (int)ceil($total / $limite))]);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible consultar las preparaciones'); }
?>
