<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramaModalidadGruposHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada();
    $idConfiguracion = gruposBeneficiariosIdEntrada($entrada['idConfiguracion'] ?? '', 'configuracion');
    global $conexion; $conexion->begin_transaction();
    $anterior = programasFila('SELECT id, programaModalidadId, programaId, modalidadId, grupoBeneficiarioId, vigenciaDesde, vigenciaHasta, estado, cancelada, vigente, cerradoAt FROM PlaneacionProgramaModalidadGruposBeneficiarios WHERE id = ? FOR UPDATE', 'i', [$idConfiguracion]);
    if (!$anterior) programasFallar('La configuracion no existe', 404, 'configuracion_no_encontrada');
    if ((int)$anterior['cancelada'] === 1) programasFallar('No es posible modificar una configuracion cancelada', 409, 'configuracion_cancelada');
    if ($anterior['cerradoAt'] !== null) programasFallar('No es posible modificar una configuracion ya retirada', 409, 'configuracion_ya_retirada');
    if ($anterior['vigenciaHasta'] !== null && $anterior['vigenciaHasta'] < gruposConfiguracionHoy()) programasFallar('No es posible modificar una configuracion historica', 409, 'configuracion_historica');
    $contexto = gruposConfiguracionContexto((int)$anterior['programaId'], (int)$anterior['modalidadId'], true);
    if ($contexto['programaModalidadId'] !== (int)$anterior['programaModalidadId']) programasFallar('La configuracion no corresponde al ciclo vigente del programa y modalidad', 409, 'ciclo_programa_modalidad_no_disponible');
    $grupo = programasFila('SELECT id, codigo, nombre, estado FROM PlaneacionGruposBeneficiarios WHERE id = ? FOR UPDATE', 'i', [(int)$anterior['grupoBeneficiarioId']]);
    if (!$grupo || !(int)$grupo['estado']) programasFallar('El grupo de beneficiarios ya no se encuentra activo', 409, 'grupo_inactivo');
    $rangos = gruposConfiguracionValidarRangos($entrada['rangos'] ?? null); $vigencia = gruposConfiguracionValidarVigencia($contexto, $entrada);
    $hoy = gruposConfiguracionHoy();
    $nuevaEsFutura = $vigencia['vigenciaDesde'] > $hoy;
    if ($anterior['vigenciaDesde'] > $hoy) {
        if (!$nuevaEsFutura) programasFallar('Una configuracion futura debe conservar una vigencia futura mientras exista una configuracion actual', 409, 'transicion_programada_invalida');
        gruposConfiguracionCancelar($idConfiguracion, $usuario['id']);
    } elseif ($nuevaEsFutura) {
        if (programasFila('SELECT id FROM PlaneacionProgramaModalidadGruposBeneficiarios WHERE programaModalidadId = ? AND grupoBeneficiarioId = ? AND cancelada = 0 AND vigenciaDesde > ? FOR UPDATE', 'iis', [$contexto['programaModalidadId'], (int)$anterior['grupoBeneficiarioId'], $hoy])) programasFallar('Ya existe una configuracion futura programada para este grupo', 409, 'configuracion_futura_existente');
        $finAnterior = date('Y-m-d', strtotime($vigencia['vigenciaDesde'] . ' -1 day'));
        if ($finAnterior < $anterior['vigenciaDesde']) programasFallar('La nueva vigencia debe iniciar despues de la configuracion actual', 422, 'vigencia_modificacion_invalida');
        gruposBeneficiariosEjecutar('UPDATE PlaneacionProgramaModalidadGruposBeneficiarios SET vigenciaHasta = ?, updatedBy = ?, updatedAt = NOW() WHERE id = ?', 'sii', [$finAnterior, $usuario['id'], $idConfiguracion]);
    } else {
        if ($vigencia['vigenciaDesde'] <= $anterior['vigenciaDesde'] || $vigencia['vigenciaDesde'] > $hoy) programasFallar('La modificacion inmediata debe iniciar despues de la vigencia anterior y no puede ser futura', 422, 'vigencia_modificacion_invalida');
        $finAnterior = date('Y-m-d', strtotime($vigencia['vigenciaDesde'] . ' -1 day'));
        gruposConfiguracionCerrar($idConfiguracion, $finAnterior, $usuario['id']);
    }
    gruposConfiguracionValidarVersionMismoGrupo($contexto, (int)$anterior['grupoBeneficiarioId'], $vigencia);
    gruposConfiguracionValidarSolapamiento($contexto, (int)$anterior['grupoBeneficiarioId'], $rangos, $vigencia);
    $idNuevo = gruposConfiguracionCrearVersion($contexto, $grupo, $rangos, $vigencia, $usuario['id']);
    $conexion->commit(); programasResponder('si', 'Configuracion versionada correctamente', ['anteriorId' => $idConfiguracion, 'configuracion' => gruposConfiguracionDetalle($idNuevo)]);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible modificar la configuracion del grupo'); }
?>
