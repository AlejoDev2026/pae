<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionIngredientesHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $q = ingredientesTextoNormalizado(programasParametro('q', ''));
    $grupoProductoId = programasTexto(programasParametro('grupoProductoId', ''));
    $categoriaId = programasTexto(programasParametro('categoriaId', ''));
    $unidadBaseId = programasTexto(programasParametro('unidadBaseId', ''));
    $dimension = strtoupper(programasTexto(programasParametro('dimension', '')));
    $estado = programasTexto(programasParametro('estado', ''));
    if ((array_key_exists('pagina', $_GET) && programasTexto($_GET['pagina']) === '') || (array_key_exists('limite', $_GET) && programasTexto($_GET['limite']) === '')) programasFallar('La página y el límite deben ser enteros positivos válidos', 422, 'paginacion_invalida');
    $pagina = ingredientesEnteroPositivo(programasParametro('pagina', 1), 'página', 1);
    $limite = min(100, ingredientesEnteroPositivo(programasParametro('limite', 50), 'límite', 50));
    if ($grupoProductoId !== '') $grupoProductoId = ingredientesId($grupoProductoId, 'grupo de producto', 2147483647);
    if ($categoriaId !== '') $categoriaId = ingredientesId($categoriaId, 'categoría', 2147483647);
    if ($unidadBaseId !== '') $unidadBaseId = ingredientesId($unidadBaseId, 'unidad base');
    if ($dimension !== '' && !in_array($dimension, ['MASA', 'VOLUMEN', 'CANTIDAD'], true)) programasFallar('La dimensión no es válida', 422, 'dimension_invalida');
    if ($estado !== '' && !in_array($estado, ['0', '1'], true)) programasFallar('El estado no es válido', 422, 'estado_invalido');
    if ($pagina > intdiv(PHP_INT_MAX, $limite) + 1) programasFallar('La página supera el rango permitido', 422, 'pagina_fuera_de_rango');
    $where = []; $tipos = ''; $valores = [];
    if ($q !== '') { $where[] = '(i.codigo LIKE ? OR i.nombre LIKE ? OR i.nombreNormalizado LIKE ? OR i.descripcion LIKE ? OR g.codigo LIKE ? OR u.codigo LIKE ? OR u.nombre LIKE ?)'; $like = '%' . $q . '%'; $tipos .= 'sssssss'; array_push($valores, $like, $like, $like, $like, $like, $like, $like); }
    if ($grupoProductoId !== '') { $where[] = 'i.grupoProductoId = ?'; $tipos .= 'i'; $valores[] = $grupoProductoId; }
    if ($categoriaId !== '') { $where[] = 'g.idCategoria = ?'; $tipos .= 'i'; $valores[] = $categoriaId; }
    if ($unidadBaseId !== '') { $where[] = 'i.unidadBaseId = ?'; $tipos .= 'i'; $valores[] = $unidadBaseId; }
    if ($dimension !== '') { $where[] = 'u.dimension = ?'; $tipos .= 's'; $valores[] = $dimension; }
    if ($estado !== '') { $where[] = 'i.estado = ?'; $tipos .= 'i'; $valores[] = (int)$estado; }
    $whereSql = $where ? ' WHERE ' . implode(' AND ', $where) : '';
    $total = (int)(programasFila('SELECT COUNT(*) total FROM PlaneacionIngredientes i INNER JOIN GruposProducto g ON g.id=i.grupoProductoId INNER JOIN PlaneacionUnidadesMedida u ON u.id=i.unidadBaseId' . $whereSql, $tipos, $valores)['total'] ?? 0);
    $listaValores = $valores; $listaValores[] = $limite; $listaValores[] = ($pagina - 1) * $limite;
    $filas = programasConsultar(ingredientesSeleccion() . $whereSql . ' ORDER BY i.nombre ASC, i.id ASC LIMIT ? OFFSET ?', $tipos . 'ii', $listaValores);
    $data = array_map(static function (array $fila): array { return ingredientesFormatear($fila, ingredientesDependencias((int)$fila['id'])); }, $filas);
    programasResponder('si', 'Ingredientes consultados correctamente', $data, ['total' => $total, 'pagina' => $pagina, 'limite' => $limite, 'totalPaginas' => max(1, (int)ceil($total / $limite))]);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible consultar los ingredientes'); }
?>
