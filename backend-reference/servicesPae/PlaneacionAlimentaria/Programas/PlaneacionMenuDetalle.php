<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionMenusCiclosHelper.php';
try {
    programasValidarMetodo('GET');
    programasUsuarioAutenticado();
    $programaId = pmcId(programasParametro('programaId', ''), 'programa');
    $menuId = pmcId(programasParametro('menuId', ''), 'menú');
    pmcProgramaOperable($programaId);
    $menu = pmcMenuDelPrograma($menuId, $programaId);
    foreach (array('id', 'programaId', 'estado') as $campo) $menu[$campo] = (int)$menu[$campo];
    $menu['modalidades'] = pmcModalidadesMenu($menuId);
    $menu['cantidadModalidadesVigentes'] = 0;
    foreach ($menu['modalidades'] as $modalidad) {
        if ($modalidad['estado'] === 1 && $modalidad['vigente'] === 1) $menu['cantidadModalidadesVigentes']++;
    }
    programasResponder('si', 'Detalle del menú consultado correctamente', $menu);
} catch (Throwable $e) {
    programasManejarError($e, 'No fue posible consultar el detalle del menú');
}
?>
