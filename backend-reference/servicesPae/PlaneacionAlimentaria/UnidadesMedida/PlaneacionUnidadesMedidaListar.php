<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionUnidadesMedidaHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $q = unidadesMedidaTextoNormalizado(programasParametro('q', ''));
    $dimension = programasTexto(programasParametro('dimension', ''));
    $estado = programasTexto(programasParametro('estado', ''));
    $unidadBase = programasTexto(programasParametro('esUnidadBase', ''));
    if ((array_key_exists('pagina', $_GET) && programasTexto($_GET['pagina']) === '') || (array_key_exists('limite', $_GET) && programasTexto($_GET['limite']) === '')) {
        programasFallar('La página y el límite deben ser enteros positivos válidos', 422, 'paginacion_invalida');
    }
    $pagina = unidadesMedidaEnteroPositivo(programasParametro('pagina', 1), 'página', 1);
    $limite = min(100, unidadesMedidaEnteroPositivo(programasParametro('limite', 50), 'límite', 50));
    if ($dimension !== '') $dimension = unidadesMedidaDimension($dimension);
    if ($estado !== '' && !in_array($estado, ['0', '1'], true)) programasFallar('El estado no es válido', 422, 'estado_invalido');
    if ($unidadBase !== '' && !in_array($unidadBase, ['0', '1'], true)) programasFallar('El filtro de unidad base no es válido', 422, 'unidad_base_invalida');
    if ($pagina > intdiv(PHP_INT_MAX, $limite) + 1) programasFallar('La página supera el rango permitido', 422, 'pagina_fuera_de_rango');
    $where = []; $tipos = ''; $valores = [];
    if ($q !== '') { $where[] = '(u.codigo LIKE ? OR u.nombre LIKE ? OR u.simbolo LIKE ?)'; $like = '%' . $q . '%'; $tipos .= 'sss'; array_push($valores, $like, $like, $like); }
    if ($dimension !== '') { $where[] = 'u.dimension = ?'; $tipos .= 's'; $valores[] = $dimension; }
    if ($estado !== '') { $where[] = 'u.estado = ?'; $tipos .= 'i'; $valores[] = (int)$estado; }
    if ($unidadBase === '1') $where[] = 'u.esUnidadBase = 1';
    if ($unidadBase === '0') $where[] = 'u.esUnidadBase IS NULL';
    $whereSql = $where ? ' WHERE ' . implode(' AND ', $where) : '';
    $total = (int)(programasFila('SELECT COUNT(*) total FROM PlaneacionUnidadesMedida u' . $whereSql, $tipos, $valores)['total'] ?? 0);
    $listaValores = $valores; $listaValores[] = $limite; $listaValores[] = ($pagina - 1) * $limite;
    $filas = programasConsultar('SELECT u.id,u.codigo,u.nombre,u.simbolo,u.dimension,u.factorBase,u.esUnidadBase,u.estado,u.createdBy,u.updatedBy,u.createdAt,u.updatedAt FROM PlaneacionUnidadesMedida u' . $whereSql . ' ORDER BY u.dimension ASC, u.esUnidadBase DESC, u.nombre ASC, u.id ASC LIMIT ? OFFSET ?', $tipos . 'ii', $listaValores);
    $data = array_map(static function (array $fila): array { return unidadesMedidaFormatear($fila, unidadesMedidaDependencias((int)$fila['id'])); }, $filas);
    programasResponder('si', 'Unidades de medida consultadas correctamente', $data, ['total' => $total, 'pagina' => $pagina, 'limite' => $limite, 'totalPaginas' => max(1, (int)ceil($total / $limite))]);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible consultar las unidades de medida'); }
?>
