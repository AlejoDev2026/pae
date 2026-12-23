<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramaModalidadGruposHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $idPrograma = gruposBeneficiariosIdEntrada(programasParametro('idPrograma', ''), 'programa'); $idModalidad = gruposBeneficiariosIdEntrada(programasParametro('idModalidad', ''), 'modalidad'); $idGrupo = gruposBeneficiariosIdEntrada(programasParametro('idGrupo', ''), 'grupo');
    $contexto = gruposConfiguracionContexto($idPrograma, $idModalidad); $fechaConsulta = gruposConfiguracionFechaFuncional(programasParametro('fechaConsulta', '')); $fechaHoy = gruposConfiguracionFechaFuncional();
    $filas = programasConsultar('SELECT id FROM PlaneacionProgramaModalidadGruposBeneficiarios WHERE programaModalidadId = ? AND grupoBeneficiarioId = ? ORDER BY configuradoAt DESC, id DESC', 'ii', [$contexto['programaModalidadId'], $idGrupo]);
    $aplicables = gruposConfiguracionResolverAplicable($contexto, $fechaConsulta, $idGrupo); $aplicablesIds = array_flip(array_map(static function (array $configuracion): int { return $configuracion['id']; }, $aplicables));
    $historial = [];
    foreach ($filas as $fila) { $detalle = gruposConfiguracionDetalle((int)$fila['id']); if ($detalle) { $detalle['estadoAplicacion'] = gruposConfiguracionEstadoAplicacion($detalle, $contexto, $fechaHoy); $detalle['aplicableEnFechaConsulta'] = isset($aplicablesIds[$detalle['id']]); $detalle['fechaConsulta'] = $fechaConsulta; $historial[] = $detalle; } }
    programasResponder('si', 'Historial del grupo consultado correctamente', $historial, ['programaModalidadId' => $contexto['programaModalidadId'], 'fechaConsulta' => $fechaConsulta]);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible consultar el historial del grupo'); }
?>
