<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramaDespachosHelper.php';

try {
    programasValidarMetodo('GET');
    $usuario = programasUsuarioAutenticado();
    programasExigirPermiso($usuario, 'PLANEACION_ALIMENTARIA_GESTIONAR');
    $programaId = despachosId(programasParametro('programaId', ''), 'programa');
    $programa = despachosProgramaOperativo($programaId);
    $modalidades = despachosModalidades($programaId);
    $modalidadId = null;
    $rutas = [];
    $sedes = [];
    $sedesSinRuta = [];
    $asociacionesAmbiguas = [];
    $configuracionesSede = [];
    $calendario = [];

    if (array_key_exists('modalidadId', $_GET) || array_key_exists('modalidadId', programasEntrada())) {
        $modalidadId = despachosId(programasParametro('modalidadId'), 'modalidad');
        $modalidad = despachosContextoModalidad($programaId, $modalidadId);
        $rutas = despachosRutas($programaId);
        $sedes = despachosSedes($programaId);
        $asignaciones = despachosAsignacionesRuta($programaId);
        $porSede = [];
        foreach ($asignaciones as $asignacion) $porSede[$asignacion['programaSedeId'] . ':' . $asignacion['sedeId']][] = $asignacion;
        foreach ($sedes as &$sede) {
            $rutasSede = $porSede[$sede['programaSedeId'] . ':' . $sede['sedeId']] ?? [];
            $sede['rutasAsignadas'] = array_map(function ($ruta) { return ['rutaSedeId'=>$ruta['rutaSedeId'],'rutaId'=>$ruta['rutaId']]; }, $rutasSede);
            $sede['estadoRuta'] = count($rutasSede) === 0 ? 'SIN_RUTA' : (count($rutasSede) === 1 ? 'ASIGNADA' : 'AMBIGUA');
            if (count($rutasSede) === 0) $sedesSinRuta[] = $sede['sedeId'];
            if (count($rutasSede) > 1) $asociacionesAmbiguas[] = ['sedeId'=>$sede['sedeId'],'programaSedeId'=>$sede['programaSedeId'],'rutas'=>$sede['rutasAsignadas']];
        }
        unset($sede);
        $configuracionesSede = despachosConfiguracionSedes($programaId, $modalidad['programaModalidadId'], $modalidadId);
        $calendario = despachosCalendario($programaId, $modalidad['programaModalidadId'], $modalidadId);
    }

    programasResponder('si', 'Datos iniciales para generar despacho consultados correctamente', [
        'programa'=>$programa,
        'modalidadSeleccionadaId'=>$modalidadId,
        'modalidades'=>$modalidades,
        'rutas'=>$rutas,
        'sedes'=>$sedes,
        'sedesSinRutaIds'=>$sedesSinRuta,
        'asociacionesRutaAmbiguas'=>$asociacionesAmbiguas,
        'configuracionesSede'=>$configuracionesSede,
        'calendario'=>$calendario,
        'advertencias'=>['La configuración por sede es informativa para selección. La vigencia de consumo por fecha se validará durante el cálculo del despacho.']
    ]);
} catch (Throwable $error) {
    programasManejarError($error, 'No fue posible consultar los datos iniciales para generar el despacho');
}
?>
