<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramasHelper.php';

function psmgId($valor, string $campo): int {
    $texto = programasTexto($valor);
    if (!preg_match('/^[1-9][0-9]*$/', $texto)) programasFallar('El campo ' . $campo . ' es obligatorio y debe ser valido', 422, $campo . '_invalido');
    return (int)$texto;
}
function psmgFecha($valor, string $campo): string { return programasFechaValida(programasTexto($valor), $campo); }
function psmgGradosOperativos(array $entrada): array {
    $tieneMinimo=array_key_exists('gradoMinimo',$entrada); $tieneMaximo=array_key_exists('gradoMaximo',$entrada);
    if(!$tieneMinimo && !$tieneMaximo) return ['presente'=>false,'gradoMinimo'=>null,'gradoMaximo'=>null];
    if(!$tieneMinimo || !$tieneMaximo) programasFallar('Debes indicar grado minimo y grado maximo juntos',422,'grados_parciales');
    $minimo=$entrada['gradoMinimo']; $maximo=$entrada['gradoMaximo'];
    if($minimo===null && $maximo===null) return ['presente'=>true,'gradoMinimo'=>null,'gradoMaximo'=>null];
    if($minimo===null || $maximo===null) programasFallar('Debes indicar grado minimo y grado maximo juntos',422,'grados_parciales');
    if(!is_scalar($minimo) || !is_scalar($maximo) || is_bool($minimo) || is_bool($maximo) || !preg_match('/^\d+$/',programasTexto($minimo)) || !preg_match('/^\d+$/',programasTexto($maximo))) programasFallar('Los grados deben ser enteros no negativos',422,'grados_invalidos');
    $minimo=(int)$minimo; $maximo=(int)$maximo;
    if($minimo>65535 || $maximo>65535) programasFallar('Los grados exceden la capacidad permitida',422,'grados_fuera_rango');
    if($minimo>$maximo) programasFallar('El grado minimo no puede ser superior al grado maximo',422,'grados_invertidos');
    return ['presente'=>true,'gradoMinimo'=>$minimo,'gradoMaximo'=>$maximo];
}
function psmgGradosEsperados(array $entrada): array {
    $tieneMinimo=array_key_exists('gradoMinimoEsperado',$entrada); $tieneMaximo=array_key_exists('gradoMaximoEsperado',$entrada);
    if(!$tieneMinimo && !$tieneMaximo) return ['presente'=>false,'gradoMinimo'=>null,'gradoMaximo'=>null];
    if(!$tieneMinimo || !$tieneMaximo) programasFallar('Debes enviar ambos grados esperados',422,'grados_esperados_parciales');
    return psmgGradosOperativos(['gradoMinimo'=>$entrada['gradoMinimoEsperado'],'gradoMaximo'=>$entrada['gradoMaximoEsperado']]);
}
function psmgDiaAnterior(string $fecha): string { return (new DateTimeImmutable($fecha, new DateTimeZone('America/Bogota')))->modify('-1 day')->format('Y-m-d'); }
function psmgValidarVigencia(array $programa, string $desde, ?string $hasta, array $padre = null): void {
    if ($desde < $programa['fechaInicio'] || $desde > $programa['fechaFin'] || ($hasta !== null && ($hasta < $desde || $hasta > $programa['fechaFin']))) programasFallar('La vigencia debe estar dentro del periodo del programa',422,'vigencia_invalida');
    if ($padre !== null && ($desde < $padre['vigenciaDesde'] || ($padre['vigenciaHasta'] !== null && ($desde > $padre['vigenciaHasta'] || ($hasta !== null && $hasta > $padre['vigenciaHasta']))))) programasFallar('La vigencia debe estar contenida en la vigencia de su configuracion padre',422,'vigencia_fuera_padre');
}
function psmgRangos($rangos): array {
    if (!is_array($rangos) || !$rangos) programasFallar('Debes registrar al menos un rango de edad para una configuracion nutricional nueva', 422, 'rangos_requeridos');
    $salida=[];
    foreach ($rangos as $r) {
        if (!is_array($r) || !preg_match('/^\d+$/', programasTexto($r['edadMinima'] ?? '')) || !preg_match('/^\d+$/', programasTexto($r['edadMaxima'] ?? ''))) programasFallar('Los rangos de edad no son validos', 422, 'rangos_invalidos');
        $a=(int)$r['edadMinima']; $b=(int)$r['edadMaxima'];
        if ($a>120 || $b>120 || $a>$b) programasFallar('El rango de edad no es valido',422,'rango_edad_invalido');
        $salida[]=['edadMinima'=>$a,'edadMaxima'=>$b];
    }
    usort($salida, static function($a,$b){ return $a['edadMinima'] <=> $b['edadMinima'] ?: $a['edadMaxima'] <=> $b['edadMaxima']; });
    foreach ($salida as $i=>$r) if ($i && $r['edadMinima'] <= $salida[$i-1]['edadMaxima']) programasFallar('No se permiten rangos de edad superpuestos',409,'rangos_superpuestos');
    return $salida;
}
function psmgPrograma(int $programaId, bool $bloquear=false): array {
    $fila=programasFila('SELECT id,fechaInicio,fechaFin,estado FROM PlaneacionProgramas WHERE id=? LIMIT 1'.($bloquear?' FOR UPDATE':''),'i',[$programaId]);
    if (!$fila) programasFallar('El programa no existe',404,'programa_no_encontrado');
    if (!(int)$fila['estado']) programasFallar('El programa se encuentra inactivo',409,'programa_inactivo');
    return $fila;
}
function psmgSede(int $programaId,int $sedeId,bool $bloquear=false): array {
    $sql='SELECT ps.id programaSedeId,ps.programaId,ps.sedeId,ps.institucionId,s.nombre sedeNombre,i.nombre institucionNombre FROM PlaneacionProgramaSedes ps INNER JOIN PlaneacionProgramaInstituciones pi ON pi.id=ps.programaInstitucionId AND pi.programaId=ps.programaId AND pi.institucionId=ps.institucionId AND pi.estado=1 AND pi.vigente=1 INNER JOIN PlaneacionSedesEducativas s ON s.id=ps.sedeId AND s.estado=1 INNER JOIN PlaneacionInstitucionesEducativas i ON i.id=ps.institucionId AND i.estado=1 WHERE ps.programaId=? AND ps.sedeId=? AND ps.estado=1 AND ps.vigente=1 LIMIT 1'.($bloquear?' FOR UPDATE':'');
    $fila=programasFila($sql,'ii',[$programaId,$sedeId]); if(!$fila) programasFallar('La sede no esta vinculada activamente al programa',409,'sede_no_vinculada_programa');
    $fila['programaSedeId']=(int)$fila['programaSedeId']; return $fila;
}
function psmgModalidad(int $programaId,int $modalidadId,int $usuarioId): array {
    $m=programasFila('SELECT id,codigo,nombre FROM PlaneacionModalidadesAlimentarias WHERE id=? AND estado=1 FOR UPDATE','i',[$modalidadId]); if(!$m) programasFallar('La modalidad no existe o esta inactiva',404,'modalidad_no_encontrada');
    $pm=programasFila('SELECT id FROM PlaneacionProgramaModalidades WHERE programaId=? AND modalidadId=? AND estado=1 AND vigente=1 LIMIT 1 FOR UPDATE','ii',[$programaId,$modalidadId]);
    if(!$pm) { $r=programasEjecutar('INSERT INTO PlaneacionProgramaModalidades(programaId,modalidadId,estado,vigente,vinculadoAt,createdBy,updatedBy,createdAt,updatedAt) VALUES(?,?,1,1,NOW(),?,?,NOW(),NOW())','iiii',[$programaId,$modalidadId,$usuarioId,$usuarioId]); $pm=['id'=>$r['insertId']]; }
    return ['programaModalidadId'=>(int)$pm['id'],'modalidadId'=>$modalidadId];
}
function psmgNutricional(array $programa,array $modalidad,array $grupo,?array $rangos,int $usuarioId): int {
    $existente=programasFila('SELECT id FROM PlaneacionProgramaModalidadGruposBeneficiarios WHERE programaModalidadId=? AND grupoBeneficiarioId=? AND estado=1 AND vigente=1 AND cancelada=0 LIMIT 1 FOR UPDATE','ii',[$modalidad['programaModalidadId'],$grupo['id']]);
    if($existente) {
        $actual=programasConsultar('SELECT edadMinima,edadMaxima FROM PlaneacionProgramaModalidadGrupoRangosEdad WHERE programaModalidadGrupoId=? ORDER BY edadMinima,edadMaxima,id','i',[(int)$existente['id']]);
        foreach ($actual as &$rangoActual) { $rangoActual=['edadMinima'=>(int)$rangoActual['edadMinima'],'edadMaxima'=>(int)$rangoActual['edadMaxima']]; } unset($rangoActual);
        if($rangos!==null) { $normal=psmgRangos($rangos); if($actual!==$normal) programasFallar('La configuracion nutricional compartida ya existe con rangos diferentes; no se modifica desde una sede',409,'configuracion_nutricional_compartida'); }
        return (int)$existente['id'];
    }
    $normal=psmgRangos($rangos);
    $r=programasEjecutar('INSERT INTO PlaneacionProgramaModalidadGruposBeneficiarios(programaModalidadId,programaId,modalidadId,grupoBeneficiarioId,grupoCodigo,grupoNombre,vigenciaDesde,vigenciaHasta,fechaReferenciaEdad,estado,cancelada,vigente,configuradoAt,cerradoAt,createdBy,updatedBy,createdAt,updatedAt) VALUES(?,?,?,?,?,?,?,NULL,?,1,0,1,NOW(),NULL,?,?,NOW(),NOW())','iiiissssii',[$modalidad['programaModalidadId'],(int)$programa['id'],$modalidad['modalidadId'],(int)$grupo['id'],$grupo['codigo'],$grupo['nombre'],$programa['fechaInicio'],$programa['fechaInicio'],$usuarioId,$usuarioId]);
    foreach($normal as $x) programasEjecutar('INSERT INTO PlaneacionProgramaModalidadGrupoRangosEdad(programaModalidadGrupoId,edadMinima,edadMaxima,createdBy,updatedBy,createdAt,updatedAt) VALUES(?,?,?,?,?,NOW(),NOW())','iiiii',[$r['insertId'],$x['edadMinima'],$x['edadMaxima'],$usuarioId,$usuarioId]);
    return $r['insertId'];
}
function psmgNutricionalVigencia(int $id): array {
    $fila=programasFila('SELECT id,vigenciaDesde,vigenciaHasta,estado,vigente,cancelada FROM PlaneacionProgramaModalidadGruposBeneficiarios WHERE id=? LIMIT 1','i',[$id]);
    if(!$fila || !(int)$fila['estado'] || (int)$fila['vigente']!==1 || (int)$fila['cancelada']===1) programasFallar('La configuracion nutricional ya no esta activa',409,'configuracion_nutricional_no_activa');
    return $fila;
}
function psmgCobertura(int $grupoOperacionId): bool { return (bool)programasFila('SELECT id FROM PlaneacionCoberturas WHERE programaSedeJornadaModalidadGrupoId=? AND estado=1 AND vigente=1 LIMIT 1 FOR UPDATE','i',[$grupoOperacionId]); }
function psmgCerrarGrupo(array $fila,string $fecha,int $usuarioId): void { if(psmgCobertura((int)$fila['id'])) programasFallar('No es posible retirar el grupo porque tiene coberturas; su adaptación corresponde a la Fase 5',409,'grupo_con_coberturas'); if($fecha<$fila['vigenciaDesde']) programasFallar('La fecha de retiro no puede ser anterior a la vigencia inicial',422,'vigencia_invalida'); programasEjecutar('UPDATE PlaneacionProgramaSedeJornadaModalidadGrupos SET vigenciaHasta=?,estado=0,vigente=NULL,cerradoAt=NOW(),updatedBy=?,updatedAt=NOW() WHERE id=? AND estado=1 AND vigente=1','sii',[$fecha,$usuarioId,(int)$fila['id']]); }
function psmgDetalle(int $programaId,int $sedeId,bool $historial=false): array {
    psmgPrograma($programaId); $sede=psmgSede($programaId,$sedeId);
    $where=$historial?'':' AND jm.programaSedeId=? AND jm.estado=1 AND jm.vigente=1';
    $tipos=$historial?'ii':'iii'; $valores=$historial?[$programaId,$sedeId]:[$programaId,$sedeId,$sede['programaSedeId']];
    $jornadas=programasConsultar('SELECT jm.id,jm.programaSedeId,jm.jornadaId,j.codigo jornadaCodigo,j.nombre jornadaNombre,jm.modalidadId,m.codigo modalidadCodigo,m.nombre modalidadNombre,jm.vigenciaDesde,jm.vigenciaHasta,jm.estado,jm.vigente,jm.configuradoAt,jm.cerradoAt FROM PlaneacionProgramaSedesJornadasModalidades jm INNER JOIN PlaneacionJornadasAlimentarias j ON j.id=jm.jornadaId INNER JOIN PlaneacionModalidadesAlimentarias m ON m.id=jm.modalidadId WHERE jm.programaId=? AND jm.sedeId=?'.$where.' ORDER BY j.nombre,jm.id',$tipos,$valores);
    foreach($jornadas as &$j) { foreach(['id','programaSedeId','jornadaId','modalidadId','estado'] as $k)$j[$k]=(int)$j[$k]; $j['vigente']=$j['vigente']===null?null:(int)$j['vigente']; $gwhere=$historial?'':' AND g.estado=1 AND g.vigente=1'; $j['grupos']=programasConsultar('SELECT g.id,g.grupoBeneficiarioId,b.codigo,b.nombre,g.programaModalidadGrupoId,g.gradoMinimo,g.gradoMaximo,g.vigenciaDesde,g.vigenciaHasta,g.estado,g.vigente,g.configuradoAt,g.cerradoAt FROM PlaneacionProgramaSedeJornadaModalidadGrupos g INNER JOIN PlaneacionGruposBeneficiarios b ON b.id=g.grupoBeneficiarioId WHERE g.programaSedeJornadaModalidadId=?'.$gwhere.' ORDER BY b.nombre,g.id','i',[$j['id']]); foreach($j['grupos'] as &$g){foreach(['id','grupoBeneficiarioId','programaModalidadGrupoId','estado'] as $k)$g[$k]=(int)$g[$k];foreach(['gradoMinimo','gradoMaximo'] as $k)$g[$k]=$g[$k]===null?null:(int)$g[$k];$g['vigente']=$g['vigente']===null?null:(int)$g['vigente'];} unset($g); } unset($j);
    return $jornadas;
}
?>
