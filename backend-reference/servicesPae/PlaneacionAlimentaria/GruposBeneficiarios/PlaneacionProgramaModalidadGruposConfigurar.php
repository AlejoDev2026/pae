<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramaModalidadGruposHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada();
    $idPrograma = gruposBeneficiariosIdEntrada($entrada['idPrograma'] ?? '', 'programa'); $idModalidad = gruposBeneficiariosIdEntrada($entrada['idModalidad'] ?? '', 'modalidad'); $idGrupo = gruposBeneficiariosIdEntrada($entrada['idGrupo'] ?? '', 'grupo');
    global $conexion; $conexion->begin_transaction();
    $contexto = gruposConfiguracionContexto($idPrograma, $idModalidad, true);
    $grupo = programasFila('SELECT id, codigo, nombre, estado FROM PlaneacionGruposBeneficiarios WHERE id = ? FOR UPDATE', 'i', [$idGrupo]);
    if (!$grupo) programasFallar('El grupo de beneficiarios no existe', 404, 'grupo_no_encontrado');
    if (!(int)$grupo['estado']) programasFallar('El grupo de beneficiarios se encuentra inactivo', 409, 'grupo_inactivo');
    $rangos = gruposConfiguracionValidarRangos($entrada['rangos'] ?? null); $vigencia = gruposConfiguracionValidarVigencia($contexto, $entrada);
    gruposConfiguracionValidarVersionMismoGrupo($contexto, $idGrupo, $vigencia);
    $hoy = gruposConfiguracionHoy();
    if ($vigencia['vigenciaDesde'] > $hoy) {
        $actual = programasFila('SELECT id, vigenciaDesde FROM PlaneacionProgramaModalidadGruposBeneficiarios WHERE programaModalidadId = ? AND grupoBeneficiarioId = ? AND cancelada = 0 AND vigenciaDesde <= ? AND (vigenciaHasta IS NULL OR vigenciaHasta >= ?) FOR UPDATE', 'iiss', [$contexto['programaModalidadId'], $idGrupo, $hoy, $hoy]);
        if ($actual) {
            $finActual = date('Y-m-d', strtotime($vigencia['vigenciaDesde'] . ' -1 day'));
            if ($finActual < $actual['vigenciaDesde']) programasFallar('La vigencia futura debe iniciar despues de la configuracion actual', 422, 'vigencia_configuracion_invalida');
            gruposBeneficiariosEjecutar('UPDATE PlaneacionProgramaModalidadGruposBeneficiarios SET vigenciaHasta = ?, updatedBy = ?, updatedAt = NOW() WHERE id = ?', 'sii', [$finActual, $usuario['id'], (int)$actual['id']]);
        }
    }
    gruposConfiguracionValidarSolapamiento($contexto, $idGrupo, $rangos, $vigencia);
    $idConfiguracion = gruposConfiguracionCrearVersion($contexto, $grupo, $rangos, $vigencia, $usuario['id']);
    $conexion->commit(); programasResponder('si', 'Grupo configurado correctamente', gruposConfiguracionDetalle($idConfiguracion), [], 201);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible configurar el grupo de beneficiarios'); }
?>
