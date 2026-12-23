<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionMenuConfirmacionesHelper.php';

try {
    programasValidarMetodo('POST');
    $usuario = programasUsuarioAutenticado();
    $entrada = programasEntrada();
    $programaId = pmcId($entrada['programaId'] ?? '', 'programa');
    $menuId = pmcId($entrada['menuId'] ?? '', 'menú');
    $menuPreparacionId = pmcId($entrada['menuPreparacionId'] ?? '', 'asociación de preparación');

    global $conexion;
    if (!$conexion->begin_transaction()) programasFallar('No fue posible iniciar la transacción', 500, 'transaccion_no_iniciada');

    pmcProgramaOperable($programaId, true);
    pmcMenuOperativoConModalidad($menuId, $programaId, true);
    $preparacion = pmcMenuPreparacionDelMenu($menuPreparacionId, $menuId, true, true);
    

    $existente = programasFila('SELECT id FROM PlaneacionProgramaMenusPreparacionesProductos WHERE menuPreparacionId=? AND menuId=? LIMIT 1 FOR UPDATE', 'ii', [$menuPreparacionId, $menuId]);
    if ($existente) {
        if (!$conexion->commit()) programasFallar('No fue posible confirmar la transacción', 500, 'transaccion_no_confirmada');
        programasResponder('si', 'La preparación ya tiene ingredientes independientes registrados', ['menuId' => $menuId, 'menuPreparacionId' => $menuPreparacionId, 'inicializada' => false, 'ingredientesCopiados' => 0]);
    }

    $productos = programasConsultar('SELECT productoId FROM PlaneacionPreparacionesProductos WHERE preparacionId=? ORDER BY productoId FOR UPDATE', 'i', [(int)$preparacion['preparacionId']]);
    foreach ($productos as $producto) {
        pmcEjecutar('INSERT INTO PlaneacionProgramaMenusPreparacionesProductos(menuPreparacionId,menuId,productoId,estado,vigente,origenMigracion,agregadoAt,retiradoAt,createdBy,updatedBy,createdAt,updatedAt) VALUES(?,?,?,1,1,0,NOW(),NULL,?,?,NOW(),NOW())', 'iiiii', [$menuPreparacionId, $menuId, (int)$producto['productoId'], $usuario['id'], $usuario['id']], 'ingrediente_menu_duplicado');
    }

    pmcfInvalidar($menuPreparacionId, null, (int)$usuario['id'], 'Invalidación automática por inicialización de ingredientes');
    if (!$conexion->commit()) programasFallar('No fue posible confirmar la transacción', 500, 'transaccion_no_confirmada');
    programasResponder('si', 'Ingredientes base inicializados correctamente', ['menuId' => $menuId, 'menuPreparacionId' => $menuPreparacionId, 'inicializada' => true, 'ingredientesCopiados' => count($productos)], [], 201);
} catch (Throwable $e) {
    pmcManejarError($e, 'No fue posible inicializar los ingredientes de la preparación');
}
?>
