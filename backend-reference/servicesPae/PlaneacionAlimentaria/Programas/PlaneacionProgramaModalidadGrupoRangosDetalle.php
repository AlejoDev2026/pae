<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramaSedesModalidadesGruposHelper.php';

function pmgrContexto(int $programaId, int $configuracionId, bool $bloquear = false): array
{
    $fila = programasFila(
        'SELECT c.id,c.programaId,c.programaModalidadId,c.modalidadId,c.grupoBeneficiarioId,c.estado,c.vigente,c.cancelada,m.codigo modalidadCodigo,m.nombre modalidadNombre,g.codigo grupoCodigo,g.nombre grupoNombre
         FROM PlaneacionProgramaModalidadGruposBeneficiarios c
         INNER JOIN PlaneacionModalidadesAlimentarias m ON m.id=c.modalidadId
         INNER JOIN PlaneacionGruposBeneficiarios g ON g.id=c.grupoBeneficiarioId
         WHERE c.id=? AND c.programaId=? LIMIT 1' . ($bloquear ? ' FOR UPDATE' : ''),
        'ii', [$configuracionId, $programaId]
    );
    if (!$fila || !(int)$fila['estado'] || (int)$fila['vigente'] !== 1 || (int)$fila['cancelada'] === 1) programasFallar('La configuración nutricional no está activa', 409, 'configuracion_nutricional_no_activa');
    return $fila;
}
function pmgrRangos(int $configuracionId): array
{
    $rangos = programasConsultar('SELECT id,edadMinima,edadMaxima FROM PlaneacionProgramaModalidadGrupoRangosEdad WHERE programaModalidadGrupoId=? ORDER BY edadMinima,edadMaxima,id', 'i', [$configuracionId]);
    foreach ($rangos as &$r) { $r['id']=(int)$r['id']; $r['edadMinima']=(int)$r['edadMinima']; $r['edadMaxima']=(int)$r['edadMaxima']; } unset($r);
    return $rangos;
}
function pmgrUsoYDependencias(int $configuracionId): array
{
    $uso = programasFila('SELECT COUNT(*) total,COUNT(DISTINCT sedeId) sedes,COUNT(DISTINCT programaSedeJornadaModalidadId) jornadas FROM PlaneacionProgramaSedeJornadaModalidadGrupos WHERE programaModalidadGrupoId=? AND estado=1 AND vigente=1', 'i', [$configuracionId]);
    $historico = programasFila('SELECT COUNT(*) total FROM PlaneacionProgramaSedeJornadaModalidadGrupos WHERE programaModalidadGrupoId=? AND NOT (estado=1 AND vigente=1)', 'i', [$configuracionId]);
    $coberturas = programasFila('SELECT COUNT(*) total FROM PlaneacionCoberturas WHERE programaSedeJornadaModalidadGrupoId IN (SELECT id FROM PlaneacionProgramaSedeJornadaModalidadGrupos WHERE programaModalidadGrupoId=?)', 'i', [$configuracionId]);
    $gramajes = programasFila('SELECT COUNT(*) total FROM PlaneacionProgramaMenusPreparacionesGramajes WHERE programaModalidadGrupoId=?', 'i', [$configuracionId]);
    return ['asociacionesActivas'=>(int)$uso['total'],'sedesActivas'=>(int)$uso['sedes'],'jornadasActivas'=>(int)$uso['jornadas'],'asociacionesHistoricas'=>(int)$historico['total'],'coberturas'=>(int)$coberturas['total'],'gramajesMenus'=>(int)$gramajes['total']];
}
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $programaId=psmgId(programasParametro('programaId',''),'programa'); $configuracionId=psmgId(programasParametro('configuracionNutricionalId',''),'configuracion nutricional');
    psmgPrograma($programaId); $contexto=pmgrContexto($programaId,$configuracionId); $uso=pmgrUsoYDependencias($configuracionId);
    programasResponder('si','Rangos nutricionales consultados correctamente',['configuracionNutricionalId'=>$configuracionId,'modalidad'=>['id'=>(int)$contexto['modalidadId'],'codigo'=>$contexto['modalidadCodigo'],'nombre'=>$contexto['modalidadNombre']],'grupo'=>['id'=>(int)$contexto['grupoBeneficiarioId'],'codigo'=>$contexto['grupoCodigo'],'nombre'=>$contexto['grupoNombre']],'rangos'=>pmgrRangos($configuracionId),'uso'=>$uso,'requiereConfirmacionCompartida'=>$uso['asociacionesActivas']>1,'bloqueada'=>$uso['asociacionesHistoricas']>0 || $uso['coberturas']>0 || $uso['gramajesMenus']>0]);
} catch (Throwable $e) { programasManejarError($e,'No fue posible consultar los rangos nutricionales'); }
?>
