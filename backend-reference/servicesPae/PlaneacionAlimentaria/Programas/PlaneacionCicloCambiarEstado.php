<?php
declare(strict_types=1);

require_once __DIR__ . '/PlaneacionMenusCiclosHelper.php';

try {
    programasValidarMetodo('POST');
    $usuario = programasUsuarioAutenticado();
    $entrada = programasEntrada();
    $cicloId = pmcId($entrada['cicloId'] ?? '', 'ciclo');
    $estado = pmcEstado($entrada['estado'] ?? null);
    $referencia = pmcCiclo($cicloId);

    global $conexion;
    if (!$conexion->begin_transaction()) programasFallar('No fue posible iniciar la transacción', 500, 'transaccion_no_iniciada');

    $contexto = pmcContexto((int)$referencia['programaId'], (int)$referencia['modalidadId'], true);
    $ciclo = pmcCiclo($cicloId, true);
    pmcContextoActual($ciclo, $contexto, 'ciclo');

    if ($estado === 1) {
        $posiciones = programasConsultar(
            'SELECT cm.posicion,cm.menuId FROM PlaneacionProgramaCiclosMenus cm INNER JOIN PlaneacionProgramaMenus m ON m.id=cm.menuId AND m.programaModalidadId=? AND m.estado=1 WHERE cm.cicloId=? AND cm.programaModalidadId=? AND cm.estado=1 AND cm.vigente=1 ORDER BY cm.posicion FOR UPDATE',
            'iii',
            [$contexto['programaModalidadId'], $cicloId, $contexto['programaModalidadId']]
        );
        if (count($posiciones) !== (int)$ciclo['duracion']) {
            programasFallar('No es posible reactivar un ciclo con posiciones incompletas o menús no operativos', 409, 'ciclo_incompleto');
        }
        foreach ($posiciones as $indice => $posicion) {
            if ((int)$posicion['posicion'] !== $indice + 1) {
                programasFallar('No es posible reactivar un ciclo con posiciones no consecutivas', 409, 'ciclo_posiciones_no_consecutivas');
            }
        }
    }

    programasEjecutar(
        'UPDATE PlaneacionProgramaCiclos SET estado=?,updatedBy=?,updatedAt=NOW() WHERE id=?',
        'iii',
        [$estado, $usuario['id'], $cicloId]
    );

    if (!$conexion->commit()) programasFallar('No fue posible confirmar la transacción', 500, 'transaccion_no_confirmada');
    programasResponder('si', 'Estado del ciclo actualizado', ['cicloId' => $cicloId, 'estado' => $estado]);
} catch (Throwable $e) {
    programasManejarError($e, 'No fue posible actualizar el estado del ciclo');
}
?>
