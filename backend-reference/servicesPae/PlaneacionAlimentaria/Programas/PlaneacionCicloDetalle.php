<?php
declare(strict_types=1);

require_once __DIR__ . '/PlaneacionMenusCiclosHelper.php';

try {
    programasValidarMetodo('GET');
    programasUsuarioAutenticado();

    $id = pmcId(programasParametro('cicloId', ''), 'ciclo');
    $referencia = pmcCiclo($id);
    $contexto = pmcContexto((int)$referencia['programaId'], (int)$referencia['modalidadId']);

    $ciclo = programasFila(
        'SELECT id,programaModalidadId,programaId,modalidadId,codigo,nombre,descripcion,duracion,estado,createdBy,updatedBy,createdAt,updatedAt FROM PlaneacionProgramaCiclos WHERE id=? LIMIT 1',
        'i',
        [$id]
    );
    if (!$ciclo) programasFallar('El ciclo no existe', 404, 'ciclo_no_encontrado');

    $posiciones = programasConsultar(
        'SELECT cm.posicion,m.id menuId,m.codigo,m.nombre,m.estado FROM PlaneacionProgramaCiclosMenus cm LEFT JOIN PlaneacionProgramaMenus m ON m.id=cm.menuId WHERE cm.cicloId=? AND cm.estado=1 AND cm.vigente=1 ORDER BY cm.posicion',
        'i',
        [$id]
    );

    $indicadores = pmcIndicadoresMenus($contexto);
    foreach ($posiciones as &$posicion) {
        $posicion['indicadores'] = $indicadores[(int)$posicion['menuId']] ?? ['estadoConfiguracion' => 'NO_DISPONIBLE'];
    }

    programasResponder('si', 'Detalle del ciclo consultado correctamente', ['ciclo' => $ciclo, 'posiciones' => $posiciones], ['contexto' => $contexto]);
} catch (Throwable $e) {
    programasManejarError($e, 'No fue posible consultar el detalle del ciclo');
}
?>
