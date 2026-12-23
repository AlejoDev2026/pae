<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionGruposBeneficiariosHelper.php';

function gruposConfiguracionFecha(string $valor, string $campo): string { return programasFechaValida($valor, $campo); }

function gruposConfiguracionFechaFuncional(?string $fechaEntrada = null): string
{
    $fecha = programasTexto($fechaEntrada ?? '');
    if ($fecha !== '') return gruposConfiguracionFecha($fecha, 'fecha de consulta');
    return (new DateTimeImmutable('now', new DateTimeZone('America/Bogota')))->format('Y-m-d');
}

function gruposConfiguracionHoy(): string { return gruposConfiguracionFechaFuncional(); }

function gruposConfiguracionEstadoAplicacion(array $configuracion, array $contexto, string $fechaHoy): string
{
    if ((int)($configuracion['cancelada'] ?? 0) === 1) return 'CANCELADA';
    if ($fechaHoy < $contexto['fechaInicio'] || $fechaHoy > $contexto['fechaFin']) return $fechaHoy < $contexto['fechaInicio'] ? 'FUTURA' : 'HISTORICA';
    if ($fechaHoy < $configuracion['vigenciaDesde']) return 'FUTURA';
    if ($configuracion['vigenciaHasta'] !== null && $fechaHoy > $configuracion['vigenciaHasta']) return 'HISTORICA';
    return 'ACTUAL';
}

function gruposConfiguracionResolverAplicable(array $contexto, string $fechaConsulta, ?int $idGrupo = null): array
{
    if ($fechaConsulta < $contexto['fechaInicio'] || $fechaConsulta > $contexto['fechaFin']) return [];
    $sql = 'SELECT id, grupoBeneficiarioId FROM PlaneacionProgramaModalidadGruposBeneficiarios WHERE programaModalidadId = ? AND cancelada = 0 AND vigenciaDesde <= ? AND (vigenciaHasta IS NULL OR vigenciaHasta >= ?)';
    $tipos = 'iss'; $valores = [$contexto['programaModalidadId'], $fechaConsulta, $fechaConsulta];
    if ($idGrupo !== null) { $sql .= ' AND grupoBeneficiarioId = ?'; $tipos .= 'i'; $valores[] = $idGrupo; }
    $filas = programasConsultar($sql . ' ORDER BY grupoBeneficiarioId ASC, vigenciaDesde DESC, id DESC', $tipos, $valores);
    $porGrupo = [];
    foreach ($filas as $fila) {
        $grupo = (int)$fila['grupoBeneficiarioId'];
        if (isset($porGrupo[$grupo])) programasFallar('Existen versiones contradictorias aplicables para la fecha consultada', 409, 'configuraciones_temporales_contradictorias');
        $porGrupo[$grupo] = gruposConfiguracionDetalle((int)$fila['id']);
    }
    return array_values($porGrupo);
}

function gruposConfiguracionContexto(int $idPrograma, int $idModalidad, bool $bloquear = false): array
{
    $sql = 'SELECT ppm.id AS programaModalidadId, p.id AS programaId, p.fechaInicio, p.fechaFin, m.id AS modalidadId
        FROM PlaneacionProgramaModalidades ppm
        INNER JOIN PlaneacionProgramas p ON p.id = ppm.programaId AND p.estado = 1
        INNER JOIN PlaneacionModalidadesAlimentarias m ON m.id = ppm.modalidadId AND m.estado = 1
        WHERE ppm.programaId = ? AND ppm.modalidadId = ? AND ppm.estado = 1 AND ppm.vigente = 1 LIMIT 1' . ($bloquear ? ' FOR UPDATE' : '');
    $contexto = programasFila($sql, 'ii', [$idPrograma, $idModalidad]);
    if (!$contexto) programasFallar('El programa y la modalidad no tienen un ciclo activo disponible', 409, 'ciclo_programa_modalidad_no_disponible');
    return ['programaModalidadId' => (int)$contexto['programaModalidadId'], 'programaId' => (int)$contexto['programaId'], 'modalidadId' => (int)$contexto['modalidadId'], 'fechaInicio' => $contexto['fechaInicio'], 'fechaFin' => $contexto['fechaFin']];
}

function gruposConfiguracionValidarRangos($rangos): array
{
    if (!is_array($rangos) || count($rangos) === 0) programasFallar('Debes registrar al menos un rango de edad', 422, 'rangos_requeridos');
    $normalizados = [];
    foreach ($rangos as $rango) {
        if (!is_array($rango)) programasFallar('Los rangos de edad no son validos', 422, 'rangos_invalidos');
        $minimo = programasTexto($rango['edadMinima'] ?? ''); $maximo = programasTexto($rango['edadMaxima'] ?? '');
        if (!preg_match('/^(0|[1-9][0-9]*)$/', $minimo) || !preg_match('/^(0|[1-9][0-9]*)$/', $maximo)) programasFallar('Las edades deben ser enteros validos', 422, 'edad_invalida');
        $minimo = (int)$minimo; $maximo = (int)$maximo;
        if ($minimo > 120 || $maximo > 120 || $minimo > $maximo) programasFallar('Cada rango debe tener edades entre 0 y 120 y un limite inicial menor o igual al final', 422, 'rango_edad_invalido');
        $normalizados[] = ['edadMinima' => $minimo, 'edadMaxima' => $maximo];
    }
    usort($normalizados, static function (array $a, array $b): int { return $a['edadMinima'] <=> $b['edadMinima'] ?: $a['edadMaxima'] <=> $b['edadMaxima']; });
    foreach ($normalizados as $indice => $rango) if ($indice > 0 && $rango['edadMinima'] <= $normalizados[$indice - 1]['edadMaxima']) programasFallar('No se permiten rangos de edad superpuestos en una misma configuracion', 409, 'rangos_superpuestos');
    return $normalizados;
}

function gruposConfiguracionValidarVigencia(array $contexto, array $entrada): array
{
    $desde = gruposConfiguracionFecha(programasTexto($entrada['vigenciaDesde'] ?? ''), 'vigencia inicial');
    $hastaTexto = programasTexto($entrada['vigenciaHasta'] ?? ''); $hasta = $hastaTexto === '' ? null : gruposConfiguracionFecha($hastaTexto, 'vigencia final');
    if ($desde < $contexto['fechaInicio'] || $desde > $contexto['fechaFin'] || ($hasta !== null && ($hasta < $contexto['fechaInicio'] || $hasta > $contexto['fechaFin'] || $hasta < $desde))) programasFallar('La vigencia debe estar dentro del periodo del programa y la fecha final no puede ser anterior a la inicial', 422, 'vigencia_invalida');
    $hoy = gruposConfiguracionHoy();
    if ($hasta !== null && $hasta < $hoy) programasFallar('No es posible crear una configuracion con vigencia final vencida', 422, 'vigencia_vencida');
    return ['vigenciaDesde' => $desde, 'vigenciaHasta' => $hasta, 'vigente' => $desde > $hoy ? 0 : 1];
}

function gruposConfiguracionValidarSolapamiento(array $contexto, int $idGrupo, array $rangos, array $vigencia, ?int $excluirId = null): void
{
    $sql = 'SELECT c.id, r.edadMinima, r.edadMaxima FROM PlaneacionProgramaModalidadGruposBeneficiarios c
        INNER JOIN PlaneacionProgramaModalidadGrupoRangosEdad r ON r.programaModalidadGrupoId = c.id
        WHERE c.programaModalidadId = ? AND c.cancelada = 0
        AND c.grupoBeneficiarioId <> ? AND c.vigenciaDesde <= ? AND COALESCE(c.vigenciaHasta, ?) >= ?';
    $valores = [$contexto['programaModalidadId'], $idGrupo, $vigencia['vigenciaHasta'] ?? $contexto['fechaFin'], $contexto['fechaFin'], $vigencia['vigenciaDesde']];
    $tipos = 'iisss';
    if ($excluirId !== null) { $sql .= ' AND c.id <> ?'; $tipos .= 'i'; $valores[] = $excluirId; }
    $filas = programasConsultar($sql . ' FOR UPDATE', $tipos, $valores);
    foreach ($filas as $fila) foreach ($rangos as $rango) if ($rango['edadMinima'] <= (int)$fila['edadMaxima'] && $rango['edadMaxima'] >= (int)$fila['edadMinima']) programasFallar('El rango de edad se superpone con otro grupo vigente para esta modalidad', 409, 'edades_superpuestas_entre_grupos');
}

function gruposConfiguracionValidarVersionMismoGrupo(array $contexto, int $idGrupo, array $vigencia, ?int $excluirId = null): void
{
    $sql = 'SELECT id FROM PlaneacionProgramaModalidadGruposBeneficiarios WHERE programaModalidadId = ? AND grupoBeneficiarioId = ? AND cancelada = 0 AND vigenciaDesde <= ? AND COALESCE(vigenciaHasta, ?) >= ?';
    $valores = [$contexto['programaModalidadId'], $idGrupo, $vigencia['vigenciaHasta'] ?? $contexto['fechaFin'], $contexto['fechaFin'], $vigencia['vigenciaDesde']]; $tipos = 'iisss';
    if ($excluirId !== null) { $sql .= ' AND id <> ?'; $tipos .= 'i'; $valores[] = $excluirId; }
    if (programasFila($sql . ' FOR UPDATE', $tipos, $valores)) programasFallar('El grupo ya tiene una versión no cancelada con vigencia coincidente', 409, 'version_temporal_superpuesta');
}

function gruposConfiguracionCrearVersion(array $contexto, array $grupo, array $rangos, array $vigencia, int $usuarioId): int
{
    $resultado = gruposBeneficiariosEjecutar('INSERT INTO PlaneacionProgramaModalidadGruposBeneficiarios (programaModalidadId, programaId, modalidadId, grupoBeneficiarioId, grupoCodigo, grupoNombre, vigenciaDesde, vigenciaHasta, fechaReferenciaEdad, estado, vigente, configuradoAt, cerradoAt, createdBy, updatedBy, createdAt, updatedAt) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 1, ?, NOW(), NULL, ?, ?, NOW(), NOW())', 'iiiisssssiii', [$contexto['programaModalidadId'], $contexto['programaId'], $contexto['modalidadId'], $grupo['id'], $grupo['codigo'], $grupo['nombre'], $vigencia['vigenciaDesde'], $vigencia['vigenciaHasta'], $contexto['fechaInicio'], $vigencia['vigente'], $usuarioId, $usuarioId]);
    $idConfiguracion = $resultado['insertId'];
    foreach ($rangos as $rango) gruposBeneficiariosEjecutar('INSERT INTO PlaneacionProgramaModalidadGrupoRangosEdad (programaModalidadGrupoId, edadMinima, edadMaxima, createdBy, updatedBy, createdAt, updatedAt) VALUES (?, ?, ?, ?, ?, NOW(), NOW())', 'iiiii', [$idConfiguracion, $rango['edadMinima'], $rango['edadMaxima'], $usuarioId, $usuarioId]);
    return $idConfiguracion;
}

function gruposConfiguracionCerrar(int $idConfiguracion, string $vigenciaHasta, int $usuarioId): void
{
    gruposBeneficiariosEjecutar('UPDATE PlaneacionProgramaModalidadGruposBeneficiarios SET vigenciaHasta = ?, estado = 0, vigente = NULL, cancelada = 0, canceladaAt = NULL, cerradoAt = NOW(), updatedBy = ?, updatedAt = NOW() WHERE id = ? AND cancelada = 0', 'sii', [$vigenciaHasta, $usuarioId, $idConfiguracion]);
}

function gruposConfiguracionCancelar(int $idConfiguracion, int $usuarioId): void
{
    gruposBeneficiariosEjecutar('UPDATE PlaneacionProgramaModalidadGruposBeneficiarios SET estado = 0, vigente = NULL, cancelada = 1, canceladaAt = NOW(), cerradoAt = NOW(), updatedBy = ?, updatedAt = NOW() WHERE id = ? AND cancelada = 0', 'ii', [$usuarioId, $idConfiguracion]);
}

function gruposConfiguracionDetalle(int $idConfiguracion): ?array
{
    $fila = programasFila('SELECT c.id, c.programaModalidadId, c.programaId, c.modalidadId, c.grupoBeneficiarioId, c.grupoCodigo, c.grupoNombre, c.vigenciaDesde, c.vigenciaHasta, c.fechaReferenciaEdad, c.estado, c.cancelada, c.vigente, c.configuradoAt, c.cerradoAt, c.canceladaAt, c.createdAt, c.updatedAt FROM PlaneacionProgramaModalidadGruposBeneficiarios c WHERE c.id = ? LIMIT 1', 'i', [$idConfiguracion]);
    if (!$fila) return null;
    $rangos = programasConsultar('SELECT id, edadMinima, edadMaxima FROM PlaneacionProgramaModalidadGrupoRangosEdad WHERE programaModalidadGrupoId = ? ORDER BY edadMinima ASC, edadMaxima ASC, id ASC', 'i', [$idConfiguracion]);
    $fila['id'] = (int)$fila['id']; $fila['programaModalidadId'] = (int)$fila['programaModalidadId']; $fila['programaId'] = (int)$fila['programaId']; $fila['modalidadId'] = (int)$fila['modalidadId']; $fila['grupoBeneficiarioId'] = (int)$fila['grupoBeneficiarioId']; $fila['estado'] = (int)$fila['estado']; $fila['cancelada'] = (int)$fila['cancelada']; $fila['vigente'] = $fila['vigente'] === null ? null : (int)$fila['vigente'];
    $fila['rangos'] = array_map(static function (array $rango): array { return ['id' => (int)$rango['id'], 'edadMinima' => (int)$rango['edadMinima'], 'edadMaxima' => (int)$rango['edadMaxima']]; }, $rangos);
    return $fila;
}
?>
