<?php
declare(strict_types=1);

require_once __DIR__ . '/../Programas/PlaneacionProgramasHelper.php';

function despachosId($valor, string $nombre): int
{
    $texto = is_scalar($valor) ? programasTexto($valor) : '';
    if (!preg_match('/^[1-9][0-9]*$/', $texto) || strlen($texto) > 10 || (strlen($texto) === 10 && strcmp($texto, '4294967295') > 0)) {
        programasFallar('El ' . $nombre . ' es inválido', 422, $nombre . '_invalido');
    }
    return (int)$texto;
}

function despachosProgramaOperativo(int $programaId): array
{
    $fila = programasFila('SELECT id,codigo,nombre,anioEscolar,fechaInicio,fechaFin,estado FROM PlaneacionProgramas WHERE id=? LIMIT 1', 'i', [$programaId]);
    if (!$fila) programasFallar('El programa no existe', 404, 'programa_no_encontrado');
    if ((int)$fila['estado'] !== 1) programasFallar('El programa no está operativo', 409, 'programa_no_operativo');
    return ['id'=>(int)$fila['id'], 'codigo'=>$fila['codigo'], 'nombre'=>$fila['nombre'], 'anioEscolar'=>(int)$fila['anioEscolar'], 'fechaInicio'=>$fila['fechaInicio'], 'fechaFin'=>$fila['fechaFin']];
}

function despachosContextoModalidad(int $programaId, int $modalidadId): array
{
    $fila = programasFila('SELECT pm.id programaModalidadId,m.id modalidadId,m.codigo,m.nombre FROM PlaneacionProgramaModalidades pm INNER JOIN PlaneacionModalidadesAlimentarias m ON m.id=pm.modalidadId AND m.estado=1 WHERE pm.programaId=? AND pm.modalidadId=? AND pm.estado=1 AND pm.vigente=1 LIMIT 1', 'ii', [$programaId,$modalidadId]);
    if (!$fila) programasFallar('La modalidad no está activa para el programa seleccionado', 422, 'modalidad_programa_invalida');
    return ['programaModalidadId'=>(int)$fila['programaModalidadId'], 'id'=>(int)$fila['modalidadId'], 'codigo'=>$fila['codigo'], 'nombre'=>$fila['nombre']];
}

function despachosConvertirEnteros(array $filas, array $campos): array
{
    foreach ($filas as &$fila) foreach ($campos as $campo) if (array_key_exists($campo, $fila) && $fila[$campo] !== null) $fila[$campo] = (int)$fila[$campo];
    unset($fila);
    return $filas;
}

function despachosModalidades(int $programaId): array
{
    return despachosConvertirEnteros(programasConsultar('SELECT pm.id programaModalidadId,m.id,m.codigo,m.nombre FROM PlaneacionProgramaModalidades pm INNER JOIN PlaneacionModalidadesAlimentarias m ON m.id=pm.modalidadId AND m.estado=1 WHERE pm.programaId=? AND pm.estado=1 AND pm.vigente=1 ORDER BY m.nombre,m.id', 'i', [$programaId]), ['programaModalidadId','id']);
}

function despachosRutas(int $programaId): array
{
    return despachosConvertirEnteros(programasConsultar('SELECT id,codigo,nombre,descripcion FROM PlaneacionRutasDistribucion WHERE programaId=? AND estado=1 ORDER BY nombre,id', 'i', [$programaId]), ['id']);
}

function despachosSedes(int $programaId): array
{
    $sql = 'SELECT ps.id programaSedeId,ps.institucionId,ps.sedeId,i.codigoDane institucionCodigo,i.nombre institucionNombre,s.codigoDane sedeCodigoDane,s.codigoInterface sedeCodigoInterface,s.nombre sedeNombre,s.tipoZona FROM PlaneacionProgramaSedes ps INNER JOIN PlaneacionProgramaInstituciones pi ON pi.id=ps.programaInstitucionId AND pi.programaId=ps.programaId AND pi.institucionId=ps.institucionId AND pi.estado=1 AND pi.vigente=1 INNER JOIN PlaneacionInstitucionesEducativas i ON i.id=ps.institucionId AND i.estado=1 INNER JOIN PlaneacionSedesEducativas s ON s.id=ps.sedeId AND s.estado=1 WHERE ps.programaId=? AND ps.estado=1 AND ps.vigente=1 ORDER BY i.nombre,s.nombre,ps.sedeId';
    return despachosConvertirEnteros(programasConsultar($sql, 'i', [$programaId]), ['programaSedeId','institucionId','sedeId']);
}

function despachosAsignacionesRuta(int $programaId): array
{
    $sql = 'SELECT rs.id rutaSedeId,rs.rutaId,rs.programaSedeId,rs.sedeId FROM PlaneacionRutasDistribucionSedes rs INNER JOIN PlaneacionRutasDistribucion r ON r.id=rs.rutaId AND r.programaId=rs.programaId AND r.estado=1 INNER JOIN PlaneacionProgramaSedes ps ON ps.id=rs.programaSedeId AND ps.programaId=rs.programaId AND ps.sedeId=rs.sedeId AND ps.estado=1 AND ps.vigente=1 INNER JOIN PlaneacionProgramaInstituciones pi ON pi.id=ps.programaInstitucionId AND pi.programaId=ps.programaId AND pi.institucionId=ps.institucionId AND pi.estado=1 AND pi.vigente=1 WHERE rs.programaId=? AND rs.estado=1 AND rs.vigente=1 ORDER BY rs.programaSedeId,rs.sedeId,rs.id';
    return despachosConvertirEnteros(programasConsultar($sql, 'i', [$programaId]), ['rutaSedeId','rutaId','programaSedeId','sedeId']);
}

function despachosConfiguracionSedes(int $programaId, int $programaModalidadId, int $modalidadId): array
{
    $sql = 'SELECT jm.programaSedeId,jm.sedeId,jm.id programaSedeJornadaModalidadId,j.id jornadaId,j.codigo jornadaCodigo,j.nombre jornadaNombre,g.id programaSedeJornadaModalidadGrupoId,pg.id programaModalidadGrupoId,pg.programaModalidadId,g.grupoBeneficiarioId,gb.codigo grupoCodigo,gb.nombre grupoNombre,g.gradoMinimo,g.gradoMaximo,jm.vigenciaDesde jornadaVigenciaDesde,jm.vigenciaHasta jornadaVigenciaHasta,g.vigenciaDesde grupoVigenciaDesde,g.vigenciaHasta grupoVigenciaHasta FROM PlaneacionProgramaSedesJornadasModalidades jm INNER JOIN PlaneacionProgramaSedes ps ON ps.id=jm.programaSedeId AND ps.programaId=jm.programaId AND ps.sedeId=jm.sedeId AND ps.estado=1 AND ps.vigente=1 INNER JOIN PlaneacionProgramaInstituciones pi ON pi.id=ps.programaInstitucionId AND pi.programaId=ps.programaId AND pi.institucionId=ps.institucionId AND pi.estado=1 AND pi.vigente=1 INNER JOIN PlaneacionJornadasAlimentarias j ON j.id=jm.jornadaId AND j.estado=1 INNER JOIN PlaneacionProgramaSedeJornadaModalidadGrupos g ON g.programaSedeJornadaModalidadId=jm.id AND g.programaSedeId=jm.programaSedeId AND g.programaId=jm.programaId AND g.sedeId=jm.sedeId AND g.jornadaId=jm.jornadaId AND g.modalidadId=jm.modalidadId AND g.estado=1 AND g.vigente=1 AND g.cerradoAt IS NULL INNER JOIN PlaneacionProgramaModalidadGruposBeneficiarios pg ON pg.id=g.programaModalidadGrupoId AND pg.programaModalidadId=jm.programaModalidadId AND pg.programaId=jm.programaId AND pg.modalidadId=jm.modalidadId AND pg.grupoBeneficiarioId=g.grupoBeneficiarioId AND pg.estado=1 AND pg.vigente=1 AND pg.cancelada=0 INNER JOIN PlaneacionGruposBeneficiarios gb ON gb.id=g.grupoBeneficiarioId AND gb.estado=1 WHERE jm.programaId=? AND jm.programaModalidadId=? AND jm.modalidadId=? AND jm.estado=1 AND jm.vigente=1 AND jm.cerradoAt IS NULL ORDER BY jm.programaSedeId,jm.sedeId,j.nombre,gb.nombre,g.id';
    return despachosConvertirEnteros(programasConsultar($sql, 'iii', [$programaId,$programaModalidadId,$modalidadId]), ['programaSedeId','sedeId','programaSedeJornadaModalidadId','jornadaId','programaSedeJornadaModalidadGrupoId','programaModalidadGrupoId','programaModalidadId','grupoBeneficiarioId','gradoMinimo','gradoMaximo']);
}

function despachosCalendario(int $programaId, int $programaModalidadId, int $modalidadId): array
{
    $sql = 'SELECT c.id calendarioId,c.fecha,c.menuId,m.codigo menuCodigo,m.nombre menuNombre,c.menuModalidadId FROM PlaneacionProgramaCalendarioMenus c INNER JOIN PlaneacionProgramaMenus m ON m.id=c.menuId AND m.programaId=c.programaId AND m.estado=1 INNER JOIN PlaneacionProgramaMenusModalidades mm ON mm.id=c.menuModalidadId AND mm.menuId=c.menuId AND mm.programaModalidadId=c.programaModalidadId AND mm.programaId=c.programaId AND mm.modalidadId=c.modalidadId AND mm.estado=1 AND mm.vigente=1 WHERE c.programaId=? AND c.programaModalidadId=? AND c.modalidadId=? AND c.estado=1 AND c.vigente=1 ORDER BY c.fecha,m.nombre,c.id';
    return despachosConvertirEnteros(programasConsultar($sql, 'iii', [$programaId,$programaModalidadId,$modalidadId]), ['calendarioId','menuId','menuModalidadId']);
}
?>
