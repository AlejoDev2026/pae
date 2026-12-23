<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionMenuConfirmacionesHelper.php';

try {
    programasValidarMetodo('GET');
    programasUsuarioAutenticado();

    $p = pmcId(programasParametro('programaId', ''), 'programa');
    $m = pmcId(programasParametro('menuId', ''), 'menú');
    $f = pmgFecha(programasParametro('fechaReferencia', ''));

    pmcProgramaOperable($p);
    pmcMenuDelPrograma($m, $p);

    $preparaciones = programasConsultar('SELECT id FROM PlaneacionProgramaMenusPreparaciones WHERE menuId=? AND estado=1 AND vigente=1 ORDER BY id', 'i', array($m));
    $modalidades = programasConsultar('SELECT id,estado,vigente FROM PlaneacionProgramaMenusModalidades WHERE menuId=? AND programaId=? AND estado=1 AND vigente=1 ORDER BY id', 'ii', array($m, $p));

    $estados = array(
        'NO_DISPONIBLE' => 0,
        'SIN_CONFIGURAR' => 0,
        'CONFIGURACION_INCOMPLETA' => 0,
        'PENDIENTE_CONFIRMACION' => 0,
        'CONFIRMADA' => 0,
        'REQUIERE_RECONFIRMACION' => 0,
    );
    $desglose = array();
    $operativas = 0;

    foreach ($modalidades as $mm) {
        $modalidad = array('menuModalidadId' => (int)$mm['id'], 'preparaciones' => array());
        foreach ($preparaciones as $mp) {
            try {
                $c = pmgContexto($p, $m, (int)$mp['id'], (int)$mm['id']);
                $r = pmcfRevision($c, $f);
                $conf = programasFila(
                    'SELECT id, estado, vigente, configuracionHash
                     FROM PlaneacionProgramaMenusPreparacionesConfirmaciones
                     WHERE menuPreparacionId = ?
                       AND menuModalidadId = ?
                     ORDER BY id DESC
                     LIMIT 1',
                    'ii',
                    array((int)$mp['id'], (int)$mm['id'])
                );
                $estado = pmcfEstado($r, $conf);
                $operativas++;
            } catch (Throwable $e) {
                $estado = 'NO_DISPONIBLE';
            }

            $estados[$estado]++;
            $modalidad['preparaciones'][] = array(
                'menuPreparacionId' => (int)$mp['id'],
                'estadoFuncional' => $estado,
            );
        }
        $desglose[] = $modalidad;
    }

    $esperadas = count($preparaciones) * count($modalidades);
    $confirmadas = $estados['CONFIRMADA'];
    $menuConfirmado = $esperadas > 0 && $operativas === $esperadas && $confirmadas === $esperadas;

    programasResponder('si', 'Indicadores consolidados del menú consultados correctamente', array(
        'preparacionesVigentes' => count($preparaciones),
        'modalidadesVigentes' => count($modalidades),
        'modalidadesOperativas' => $operativas,
        'configuracionesEsperadas' => $esperadas,
        'estados' => $estados,
        'porcentajeConfirmadas' => $esperadas ? round($confirmadas * 100 / $esperadas, 2) : 0,
        'menuConfirmado' => $menuConfirmado,
        'desglosePorModalidad' => $desglose,
    ));
} catch (Throwable $e) {
    pmcManejarError($e, 'No fue posible consultar los indicadores del menú');
}
?>
