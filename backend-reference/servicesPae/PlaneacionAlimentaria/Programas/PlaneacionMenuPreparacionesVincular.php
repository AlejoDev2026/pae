<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionMenusCiclosHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada();
    $programaId = pmcId($entrada['programaId'] ?? '', 'programa'); $menuId = pmcId($entrada['menuId'] ?? '', 'menú'); $ids = pmcPreparacionIds($entrada['preparacionIds'] ?? null);
    global $conexion; if (!$conexion->begin_transaction()) programasFallar('No fue posible iniciar la transacción', 500, 'transaccion_no_iniciada');
    pmcProgramaOperable($programaId, true); pmcMenuOperativoConModalidad($menuId, $programaId, true);
    $vinculadas = []; $omitidas = [];
    foreach ($ids as $preparacionId) {
        pmcPreparacionActiva($preparacionId, true);
        $actual = programasFila('SELECT id FROM PlaneacionProgramaMenusPreparaciones WHERE menuId=? AND preparacionId=? AND estado=1 AND vigente=1 LIMIT 1 FOR UPDATE', 'ii', [$menuId, $preparacionId]);
        if ($actual) { $omitidas[] = $preparacionId; continue; }
        $nueva = pmcEjecutar('INSERT INTO PlaneacionProgramaMenusPreparaciones(menuId,programaModalidadId,programaModalidadPreparacionId,preparacionId,estado,vigente,createdBy,updatedBy,createdAt,updatedAt,desvinculadoAt) VALUES(?,NULL,NULL,?,1,1,?,?,NOW(),NOW(),NULL)', 'iiii', [$menuId, $preparacionId, $usuario['id'], $usuario['id']], 'preparacion_menu_duplicada');
        $menuPreparacionId = $nueva['insertId']; $productos = programasConsultar('SELECT productoId FROM PlaneacionPreparacionesProductos WHERE preparacionId=? ORDER BY productoId FOR UPDATE', 'i', [$preparacionId]);
        foreach ($productos as $producto) pmcEjecutar('INSERT INTO PlaneacionProgramaMenusPreparacionesProductos(menuPreparacionId,menuId,productoId,estado,vigente,origenMigracion,agregadoAt,retiradoAt,createdBy,updatedBy,createdAt,updatedAt) VALUES(?,?,?,1,1,0,NOW(),NULL,?,?,NOW(),NOW())', 'iiiii', [$menuPreparacionId, $menuId, (int)$producto['productoId'], $usuario['id'], $usuario['id']], 'ingrediente_menu_duplicado');
        $vinculadas[] = ['preparacionId' => $preparacionId, 'menuPreparacionId' => $menuPreparacionId, 'ingredientesCopiados' => count($productos)];
    }
    if (!$conexion->commit()) programasFallar('No fue posible confirmar la transacción', 500, 'transaccion_no_confirmada');
    programasResponder('si', 'Preparaciones vinculadas correctamente', ['menuId' => $menuId, 'vinculadas' => $vinculadas, 'yaVinculadas' => $omitidas], [], 201);
} catch (Throwable $e) { pmcManejarError($e, 'No fue posible vincular las preparaciones'); }
?>
