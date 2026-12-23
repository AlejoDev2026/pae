<?php
declare(strict_types=1);
require_once __DIR__ . '/../GruposBeneficiarios/PlaneacionProgramaModalidadGruposHelper.php';

function pmpId($valor, string $campo): int { return gruposBeneficiariosIdEntrada($valor, $campo); }
function pmpContexto(int $programaId, int $modalidadId, bool $bloquear = false): array
{
    $fila=programasFila('SELECT pm.id programaModalidadId,p.id programaId,p.codigo programaCodigo,p.nombre programaNombre,m.id modalidadId,m.codigo modalidadCodigo,m.nombre modalidadNombre FROM PlaneacionProgramaModalidades pm INNER JOIN PlaneacionProgramas p ON p.id=pm.programaId AND p.estado=1 INNER JOIN PlaneacionModalidadesAlimentarias m ON m.id=pm.modalidadId AND m.estado=1 WHERE pm.programaId=? AND pm.modalidadId=? AND pm.estado=1 AND pm.vigente=1 LIMIT 1'.($bloquear?' FOR UPDATE':''),'ii',[$programaId,$modalidadId]);
    if(!$fila)programasFallar('El programa y la modalidad no tienen un ciclo activo disponible',409,'ciclo_programa_modalidad_no_disponible');
    return ['programaModalidadId'=>(int)$fila['programaModalidadId'],'programaId'=>(int)$fila['programaId'],'programaCodigo'=>$fila['programaCodigo'],'programaNombre'=>$fila['programaNombre'],'modalidadId'=>(int)$fila['modalidadId'],'modalidadCodigo'=>$fila['modalidadCodigo'],'modalidadNombre'=>$fila['modalidadNombre']];
}
function pmpVinculo(int $programaId,int $modalidadId,int $preparacionId,bool $bloquear=false):array
{
    $contexto=pmpContexto($programaId,$modalidadId,$bloquear);
    $fila=programasFila('SELECT id,preparacionId FROM PlaneacionProgramaModalidadPreparaciones WHERE programaModalidadId=? AND programaId=? AND modalidadId=? AND preparacionId=? AND estado=1 AND vigente=1 LIMIT 1'.($bloquear?' FOR UPDATE':''),'iiii',[$contexto['programaModalidadId'],$programaId,$modalidadId,$preparacionId]);
    if(!$fila)programasFallar('La preparación no está vinculada operativamente a la modalidad del programa',409,'preparacion_no_vinculada_programa');
    return ['id'=>(int)$fila['id'],'programaModalidadId'=>$contexto['programaModalidadId'],'preparacionId'=>(int)$fila['preparacionId']];
}
function pmpGruposOperables(array $contexto):array
{
    $hoy=gruposConfiguracionHoy();
    return programasConsultar('SELECT DISTINCT c.grupoBeneficiarioId FROM PlaneacionProgramaModalidadGruposBeneficiarios c INNER JOIN PlaneacionGruposBeneficiarios g ON g.id=c.grupoBeneficiarioId AND g.estado=1 WHERE c.programaModalidadId=? AND c.programaId=? AND c.modalidadId=? AND c.cancelada=0 AND c.estado=1 AND c.cerradoAt IS NULL AND (c.vigenciaHasta IS NULL OR c.vigenciaHasta>=?) ORDER BY c.grupoBeneficiarioId','iiis',[$contexto['programaModalidadId'],$contexto['programaId'],$contexto['modalidadId'],$hoy]);
}
?>
