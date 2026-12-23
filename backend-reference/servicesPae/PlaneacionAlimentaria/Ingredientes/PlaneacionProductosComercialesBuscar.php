<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionIngredientesIntegralesHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $q = programasTexto(programasParametro('q', '')); $pagina = ingredientesEnteroPositivo(programasParametro('pagina', 1), 'página', 1); $limite = min(100, ingredientesEnteroPositivo(programasParametro('limite', 50), 'límite', 50)); $incluirHistoricos = programasTexto(programasParametro('incluirHistoricos', '')) === '1';
    $where = []; $tipos = ''; $valores = [];
    if (!$incluirHistoricos) $where[] = "pr.estado=1 AND g.estado=1 AND e.estado=1 AND UPPER(e.codigo)='ACTIVO'";
    if ($q !== '') { $where[] = '(pr.codigo LIKE ? OR pr.descripcion LIKE ?)'; $like = '%' . $q . '%'; $tipos .= 'ss'; array_push($valores, $like, $like); }
    $sql = $where ? ' WHERE ' . implode(' AND ', $where) : ''; $total = (int)(programasFila('SELECT COUNT(*) total FROM ProductosCatalogo pr LEFT JOIN GruposProducto g ON g.id=pr.idGrupo LEFT JOIN CategoriasProducto c ON c.id=g.idCategoria LEFT JOIN Estados e ON e.id=c.idEstado' . $sql, $tipos, $valores)['total'] ?? 0);
    $filas = programasConsultar(integralProductoSeleccion() . $sql . ' ORDER BY pr.descripcion ASC,pr.id ASC LIMIT ? OFFSET ?', $tipos . 'ii', array_merge($valores, [$limite, ($pagina - 1) * $limite])); $data = []; foreach ($filas as $fila) $data[] = integralProductoFormatear($fila);
    programasResponder('si', 'Productos comerciales consultados correctamente', $data, ['total' => $total, 'pagina' => $pagina, 'limite' => $limite, 'totalPaginas' => max(1, (int)ceil($total / $limite))]);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible consultar los productos comerciales'); }
?>
