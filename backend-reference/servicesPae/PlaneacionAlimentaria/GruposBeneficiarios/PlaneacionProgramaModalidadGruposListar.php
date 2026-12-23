<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramaModalidadGruposHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $idPrograma = gruposBeneficiariosIdEntrada(programasParametro('idPrograma', ''), 'programa');
    $idModalidad = gruposBeneficiariosIdEntrada(programasParametro('idModalidad', ''), 'modalidad');
    $historial = programasTexto(programasParametro('incluirHistorial', '0')); $fechaConsulta = gruposConfiguracionFechaFuncional(programasParametro('fechaConsulta', ''));
    if (!in_array($historial, ['0', '1'], true)) programasFallar('El parametro incluirHistorial no es valido', 422, 'historial_invalido');
    $contexto = gruposConfiguracionContexto($idPrograma, $idModalidad);
    $grupos = programasConsultar('SELECT id, codigo, nombre, descripcion, estado, createdAt, updatedAt FROM PlaneacionGruposBeneficiarios WHERE estado = 1 ORDER BY nombre ASC, id ASC');
    $sql = 'SELECT id FROM PlaneacionProgramaModalidadGruposBeneficiarios WHERE programaModalidadId = ?' . ($historial === '1' ? '' : ' AND estado = 1') . ' ORDER BY CASE vigente WHEN 1 THEN 0 WHEN 0 THEN 1 ELSE 2 END, vigenciaDesde ASC, id ASC';
    $ids = programasConsultar($sql, 'i', [$contexto['programaModalidadId']]);
    $fechaHoy = gruposConfiguracionFechaFuncional(); $aplicables = gruposConfiguracionResolverAplicable($contexto, $fechaConsulta); $aplicablesIds = array_flip(array_map(static function (array $configuracion): int { return $configuracion['id']; }, $aplicables));
    $configuraciones = [];
    foreach ($ids as $fila) { $detalle = gruposConfiguracionDetalle((int)$fila['id']); if ($detalle) { $detalle['estadoAplicacion'] = gruposConfiguracionEstadoAplicacion($detalle, $contexto, $fechaHoy); $detalle['aplicableEnFechaConsulta'] = isset($aplicablesIds[$detalle['id']]); $detalle['fechaConsulta'] = $fechaConsulta; $configuraciones[] = $detalle; } }
    programasResponder('si', 'Configuraciones de grupos consultadas correctamente', ['gruposDisponibles' => array_map('gruposBeneficiariosFormatear', $grupos), 'configuraciones' => $configuraciones], ['programaModalidadId' => $contexto['programaModalidadId'], 'fechaConsulta' => $fechaConsulta]);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible consultar las configuraciones de grupos'); }
?>
