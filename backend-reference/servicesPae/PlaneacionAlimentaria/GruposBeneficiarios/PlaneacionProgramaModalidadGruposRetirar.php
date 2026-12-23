<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramaModalidadGruposHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada(); $idConfiguracion = gruposBeneficiariosIdEntrada($entrada['idConfiguracion'] ?? '', 'configuracion');
    global $conexion; $conexion->begin_transaction();
    $configuracion = programasFila('SELECT id, programaModalidadId, programaId, modalidadId, vigenciaDesde, vigenciaHasta, estado, cancelada, vigente, cerradoAt FROM PlaneacionProgramaModalidadGruposBeneficiarios WHERE id = ? FOR UPDATE', 'i', [$idConfiguracion]);
    if (!$configuracion) programasFallar('La configuracion no existe', 404, 'configuracion_no_encontrada');
    if ((int)$configuracion['cancelada'] === 1) programasFallar('La configuracion ya fue cancelada', 409, 'configuracion_cancelada');
    $hoy = gruposConfiguracionHoy();
    if ($configuracion['vigenciaHasta'] !== null && $configuracion['vigenciaHasta'] < $hoy) programasFallar('No es posible retirar una configuracion historica', 409, 'configuracion_historica');
    if ($configuracion['cerradoAt'] !== null) programasFallar('La configuracion ya fue retirada', 409, 'configuracion_ya_retirada');
    $contexto = gruposConfiguracionContexto((int)$configuracion['programaId'], (int)$configuracion['modalidadId'], true);
    $fechaRetiroTexto = programasTexto($entrada['vigenciaHasta'] ?? ''); $fechaRetiro = $fechaRetiroTexto === '' ? ($configuracion['vigenciaDesde'] > $hoy ? $configuracion['vigenciaDesde'] : $hoy) : gruposConfiguracionFecha($fechaRetiroTexto, 'fecha de retiro');
    if ($fechaRetiro < $configuracion['vigenciaDesde'] || $fechaRetiro < $contexto['fechaInicio'] || $fechaRetiro > $contexto['fechaFin']) programasFallar('La fecha de retiro no es valida para esta configuracion', 422, 'fecha_retiro_invalida');
    if ($configuracion['vigenciaDesde'] > $hoy) gruposConfiguracionCancelar($idConfiguracion, $usuario['id']); else gruposConfiguracionCerrar($idConfiguracion, $fechaRetiro, $usuario['id']);
    $conexion->commit(); programasResponder('si', 'Configuracion de grupo retirada correctamente', gruposConfiguracionDetalle($idConfiguracion));
} catch (Throwable $error) { programasManejarError($error, 'No fue posible retirar la configuracion del grupo'); }
?>
