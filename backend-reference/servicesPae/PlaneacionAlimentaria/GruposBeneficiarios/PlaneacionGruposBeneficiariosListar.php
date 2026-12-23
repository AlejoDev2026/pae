<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionGruposBeneficiariosHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $q = programasTexto(programasParametro('q', '')); $estado = programasTexto(programasParametro('estado', ''));
    $paginaEntrada = programasParametro('pagina', 1); $limiteEntrada = programasParametro('limite', 50);
    if ((array_key_exists('pagina', $_GET) && programasTexto($paginaEntrada) === '') || (array_key_exists('limite', $_GET) && programasTexto($limiteEntrada) === '')) programasFallar('La pagina y el limite deben ser enteros positivos validos', 422, 'paginacion_invalida');
    $pagina = gruposBeneficiariosEnteroPositivo($paginaEntrada, 'pagina', 1); $limite = min(100, gruposBeneficiariosEnteroPositivo($limiteEntrada, 'limite', 50));
    if ($pagina > intdiv(PHP_INT_MAX, $limite) + 1) programasFallar('La pagina supera el rango permitido', 422, 'pagina_fuera_de_rango');
    if ($estado !== '' && !in_array($estado, ['0', '1'], true)) programasFallar('El estado no es valido', 422, 'estado_invalido');
    $where = []; $tipos = ''; $valores = [];
    if ($q !== '') { $where[] = '(codigo LIKE ? OR nombre LIKE ?)'; $like = '%' . $q . '%'; $tipos .= 'ss'; array_push($valores, $like, $like); }
    if ($estado !== '') { $where[] = 'estado = ?'; $tipos .= 'i'; $valores[] = (int)$estado; }
    $whereSql = $where ? ' WHERE ' . implode(' AND ', $where) : '';
    $total = (int)(programasFila('SELECT COUNT(*) AS total FROM PlaneacionGruposBeneficiarios' . $whereSql, $tipos, $valores)['total'] ?? 0);
    $listaValores = $valores; $listaValores[] = $limite; $listaValores[] = ($pagina - 1) * $limite;
    $filas = programasConsultar('SELECT id, codigo, nombre, descripcion, estado, createdAt, updatedAt FROM PlaneacionGruposBeneficiarios' . $whereSql . ' ORDER BY nombre ASC, id ASC LIMIT ? OFFSET ?', $tipos . 'ii', $listaValores);
    programasResponder('si', 'Grupos de beneficiarios consultados correctamente', array_map('gruposBeneficiariosFormatear', $filas), ['total' => $total, 'pagina' => $pagina, 'limite' => $limite, 'totalPaginas' => max(1, (int)ceil($total / $limite))]);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible consultar los grupos de beneficiarios'); }
?>
