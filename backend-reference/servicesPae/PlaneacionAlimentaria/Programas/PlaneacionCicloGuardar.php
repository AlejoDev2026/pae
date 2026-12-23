<?php
declare(strict_types=1);

require_once __DIR__ . '/PlaneacionMenusCiclosHelper.php';

try {
    programasValidarMetodo('POST');
    $usuario = programasUsuarioAutenticado();
    $entrada = programasEntrada();

    $programaId = pmcId($entrada['programaId'] ?? '', 'programa');
    $modalidadId = pmcId($entrada['modalidadId'] ?? '', 'modalidad');
    $nombre = pmcTexto($entrada['nombre'] ?? '', 'nombre', true, 160);
    $descripcion = pmcDescripcion($entrada['descripcion'] ?? '');
    $duracion = pmcId($entrada['duracion'] ?? '', 'duración');
    if ($duracion > 366) programasFallar('La duración supera el límite técnico permitido', 422, 'duracion_demasiado_alta');

    $cicloId = ($entrada['cicloId'] ?? '') === '' ? 0 : pmcId($entrada['cicloId'], 'ciclo');
    $posiciones = pmcArreglo($entrada['posiciones'] ?? null, 'posiciones');

    global $conexion;
    if (!$conexion->begin_transaction()) programasFallar('No fue posible iniciar la transacción', 500, 'transaccion_no_iniciada');

    $contexto = pmcContexto($programaId, $modalidadId, true);
    pmcNombreDisponible('PlaneacionProgramaCiclos', $contexto, $nombre, $cicloId);

    $existente = $cicloId ? pmcCiclo($cicloId, true) : null;
    if ($existente) pmcContextoActual($existente, $contexto, 'ciclo');

    if ($existente) {
        programasEjecutar(
            'UPDATE PlaneacionProgramaCiclos SET nombre=?,descripcion=?,duracion=?,updatedBy=?,updatedAt=NOW() WHERE id=?',
            'ssiii',
            [$nombre, $descripcion, $duracion, $usuario['id'], $cicloId]
        );
        $ciclo = pmcCiclo($cicloId, true);
        $actuales = programasConsultar(
            'SELECT posicion,menuId FROM PlaneacionProgramaCiclosMenus WHERE cicloId=? AND estado=1 AND vigente=1 FOR UPDATE',
            'i',
            [$cicloId]
        );
    } else {
        $resultado = programasEjecutar(
            "INSERT INTO PlaneacionProgramaCiclos(programaModalidadId,programaId,modalidadId,codigo,nombre,descripcion,duracion,estado,createdBy,updatedBy,createdAt,updatedAt) VALUES(?,?,?,'PENDIENTE',?,?,?,1,?,?,NOW(),NOW())",
            'iiissiii',
            [$contexto['programaModalidadId'], $programaId, $modalidadId, $nombre, $descripcion, $duracion, $usuario['id'], $usuario['id']]
        );
        $cicloId = $resultado['insertId'];
        programasEjecutar('UPDATE PlaneacionProgramaCiclos SET codigo=? WHERE id=?', 'si', [pmcCodigo('CIC', $cicloId), $cicloId]);
        $ciclo = pmcCiclo($cicloId, true);
        $actuales = [];
    }

    $nuevas = pmcValidarMenus($posiciones, $ciclo, $contexto);
    $mapa = [];
    foreach ($actuales as $actual) $mapa[(int)$actual['posicion']] = (int)$actual['menuId'];

    foreach ($mapa as $posicion => $menuId) {
        if (!isset($nuevas[$posicion]) || $nuevas[$posicion] !== $menuId) {
            programasEjecutar(
                'UPDATE PlaneacionProgramaCiclosMenus SET estado=0,vigente=NULL,updatedBy=?,updatedAt=NOW(),retiradoAt=NOW() WHERE cicloId=? AND posicion=? AND vigente=1',
                'iii',
                [$usuario['id'], $cicloId, $posicion]
            );
        }
    }

    foreach ($nuevas as $posicion => $menuId) {
        if (!isset($mapa[$posicion]) || $mapa[$posicion] !== $menuId) {
            $menuModalidad = programasFila(
                'SELECT id FROM PlaneacionProgramaMenusModalidades WHERE menuId=? AND programaModalidadId=? AND estado=1 AND vigente=1 LIMIT 1 FOR UPDATE',
                'ii',
                [$menuId, $contexto['programaModalidadId']]
            );
            if (!$menuModalidad) programasFallar('La modalidad vigente del menú no está disponible para el ciclo', 409, 'menu_modalidad_no_operativa');
            programasEjecutar(
                'INSERT INTO PlaneacionProgramaCiclosMenus(cicloId,programaModalidadId,posicion,menuId,menuModalidadId,estado,vigente,createdBy,updatedBy,createdAt,updatedAt) VALUES(?,?,?,?,?,1,1,?,?,NOW(),NOW())',
                'iiiiiii',
                [$cicloId, $contexto['programaModalidadId'], $posicion, $menuId, (int)$menuModalidad['id'], $usuario['id'], $usuario['id']]
            );
        }
    }

    if (!$conexion->commit()) programasFallar('No fue posible confirmar la transacción', 500, 'transaccion_no_confirmada');
    programasResponder('si', 'Ciclo guardado correctamente', ['cicloId' => $cicloId]);
} catch (Throwable $e) {
    programasManejarError($e, 'No fue posible guardar el ciclo');
}
?>
