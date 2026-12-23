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
function psmgValidarVigencia(array $programa, string $desde, ?string $hasta, ?array $padre = null): void {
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
function psmgNutricional(array $programa,array $modalidad,array $grupo,?array $rangos,int $usuarioId,bool $requiereRangos=true): int {
    $existente=programasFila('SELECT id FROM PlaneacionProgramaModalidadGruposBeneficiarios WHERE programaModalidadId=? AND grupoBeneficiarioId=? AND estado=1 AND vigente=1 AND cancelada=0 LIMIT 1 FOR UPDATE','ii',[$modalidad['programaModalidadId'],$grupo['id']]);
    if($existente) {
        $actual=programasConsultar('SELECT edadMinima,edadMaxima FROM PlaneacionProgramaModalidadGrupoRangosEdad WHERE programaModalidadGrupoId=? ORDER BY edadMinima,edadMaxima,id','i',[(int)$existente['id']]);
        foreach ($actual as &$rangoActual) { $rangoActual=['edadMinima'=>(int)$rangoActual['edadMinima'],'edadMaxima'=>(int)$rangoActual['edadMaxima']]; } unset($rangoActual);
        if($rangos!==null) { $normal=psmgRangos($rangos); if($actual!==$normal) programasFallar('La configuracion nutricional compartida ya existe con rangos diferentes; no se modifica desde una sede',409,'configuracion_nutricional_compartida'); }
        return (int)$existente['id'];
    }
    $normal=$requiereRangos ? psmgRangos($rangos) : [];
    $r=programasEjecutar('INSERT INTO PlaneacionProgramaModalidadGruposBeneficiarios(programaModalidadId,programaId,modalidadId,grupoBeneficiarioId,grupoCodigo,grupoNombre,vigenciaDesde,vigenciaHasta,fechaReferenciaEdad,estado,cancelada,vigente,configuradoAt,cerradoAt,createdBy,updatedBy,createdAt,updatedAt) VALUES(?,?,?,?,?,?,?,NULL,?,1,0,1,NOW(),NULL,?,?,NOW(),NOW())','iiiissssii',[$modalidad['programaModalidadId'],(int)$programa['id'],$modalidad['modalidadId'],(int)$grupo['id'],$grupo['codigo'],$grupo['nombre'],$programa['fechaInicio'],$programa['fechaInicio'],$usuarioId,$usuarioId]);
    foreach($normal as $x) programasEjecutar('INSERT INTO PlaneacionProgramaModalidadGrupoRangosEdad(programaModalidadGrupoId,edadMinima,edadMaxima,createdBy,updatedBy,createdAt,updatedAt) VALUES(?,?,?,?,?,NOW(),NOW())','iiiii',[$r['insertId'],$x['edadMinima'],$x['edadMaxima'],$usuarioId,$usuarioId]);
    return $r['insertId'];
}
function psmgContextoTecnico(array $programa,array $modalidad,array $grupo,int $usuarioId): int { return psmgNutricional($programa,$modalidad,$grupo,null,$usuarioId,false); }
function psmgNutricionalVigencia(int $id): array {
    $fila=programasFila('SELECT id,vigenciaDesde,vigenciaHasta,estado,vigente,cancelada FROM PlaneacionProgramaModalidadGruposBeneficiarios WHERE id=? LIMIT 1','i',[$id]);
    if(!$fila || !(int)$fila['estado'] || (int)$fila['vigente']!==1 || (int)$fila['cancelada']===1) programasFallar('La configuracion nutricional ya no esta activa',409,'configuracion_nutricional_no_activa');
    return $fila;
}
function psmgCobertura(int $grupoOperacionId): bool { return (bool)programasFila('SELECT id FROM PlaneacionCoberturas WHERE programaSedeJornadaModalidadGrupoId=? AND estado=1 AND vigente=1 LIMIT 1 FOR UPDATE','i',[$grupoOperacionId]); }
function psmgCerrarGrupo(array $fila,string $fecha,int $usuarioId): void { if(psmgCobertura((int)$fila['id'])) programasFallar('No es posible retirar el grupo porque tiene coberturas; su adaptación corresponde a la Fase 5',409,'grupo_con_coberturas'); if($fecha<$fila['vigenciaDesde']) programasFallar('La fecha de retiro no puede ser anterior a la vigencia inicial',422,'vigencia_invalida'); programasEjecutar("UPDATE PlaneacionProgramaSedeJornadaModalidadGrupos SET vigenciaHasta=?,estado=0,vigente=NULL,cerradoAt=NOW(),tipoCierre='CAMBIO_CONFIGURACION',updatedBy=?,updatedAt=NOW() WHERE id=? AND estado=1 AND vigente=1",'sii',[$fecha,$usuarioId,(int)$fila['id']]); }
function psmgMotivoReactivacion($valor): string { $motivo=programasTexto($valor); if($motivo==='' || mb_strlen($motivo,'UTF-8')>500) programasFallar('El motivo de reactivación es obligatorio y debe tener máximo 500 caracteres',422,'motivo_reactivacion_invalido'); return $motivo; }
function psmgReactivacionBase(array $grupo): ?string { if((int)$grupo['estado']!==0 || $grupo['vigente']!==null || $grupo['cerradoAt']===null || ($grupo['tipoCierre']??null)!=='INACTIVACION') return 'La configuración histórica no corresponde a una inactivación recuperable'; if(!empty($grupo['grupoReactivadoId'])) return 'Esta configuración ya tiene una reactivación posterior'; return null; }
function psmgCoberturaCierreReactivable(array $grupo, bool $bloquear=false): ?array {
    $sufijo=$bloquear?' FOR UPDATE':'';
    $todas=programasConsultar('SELECT id,cantidad,version,cerradoAt,cerradoBy,motivoCierre FROM PlaneacionCoberturas WHERE programaSedeJornadaModalidadGrupoId=? AND estado=0 AND vigente IS NULL ORDER BY id'.$sufijo,'i',[(int)$grupo['id']]);
    if(!$todas) return null;
    $candidatas=[];
    foreach($todas as $c) if($c['cerradoAt']===$grupo['cerradoAt'] && (int)$c['cerradoBy']===(int)$grupo['updatedBy'] && $c['motivoCierre']===$grupo['motivoCierre']) $candidatas[]=$c;
    if(count($candidatas)!==1) programasFallar('Existe cobertura histórica, pero no puede identificarse inequívocamente la correspondiente al cierre de la asociación',409,'cobertura_historica_ambigua');
    return $candidatas[0];
}
function psmgReactivacionContexto(array $grupo): ?string {
    if(psmgReactivacionBase($grupo)!==null) return psmgReactivacionBase($grupo);
    try { psmgGradosOperativos(['gradoMinimo'=>$grupo['gradoMinimo'],'gradoMaximo'=>$grupo['gradoMaximo']]); } catch(PlaneacionProgramasException $e) { return 'Los grados históricos no son válidos'; }
    $programa=programasFila('SELECT id,fechaInicio,fechaFin FROM PlaneacionProgramas WHERE id=? AND estado=1 LIMIT 1','i',[(int)$grupo['programaId']]);
    $sede=programasFila('SELECT id FROM PlaneacionProgramaSedes WHERE id=? AND programaId=? AND sedeId=? AND estado=1 AND vigente=1 LIMIT 1','iii',[(int)$grupo['programaSedeId'],(int)$grupo['programaId'],(int)$grupo['sedeId']]);
    $nut=programasFila('SELECT id,vigenciaDesde,vigenciaHasta FROM PlaneacionProgramaModalidadGruposBeneficiarios WHERE id=? AND programaId=? AND modalidadId=? AND grupoBeneficiarioId=? AND estado=1 AND vigente=1 AND cancelada=0 LIMIT 1','iiii',[(int)$grupo['programaModalidadGrupoId'],(int)$grupo['programaId'],(int)$grupo['modalidadId'],(int)$grupo['grupoBeneficiarioId']]);
    $modalidad=programasFila('SELECT pm.id FROM PlaneacionProgramaModalidades pm INNER JOIN PlaneacionModalidadesAlimentarias m ON m.id=pm.modalidadId AND m.estado=1 WHERE pm.id=? AND pm.programaId=? AND pm.modalidadId=? AND pm.estado=1 AND pm.vigente=1 LIMIT 1','iii',[(int)$grupo['programaModalidadId'],(int)$grupo['programaId'],(int)$grupo['modalidadId']]);
    $jornada=programasFila('SELECT id FROM PlaneacionJornadasAlimentarias WHERE id=? AND estado=1 LIMIT 1','i',[(int)$grupo['jornadaId']]);
    $beneficiario=programasFila('SELECT id FROM PlaneacionGruposBeneficiarios WHERE id=? AND estado=1 LIMIT 1','i',[(int)$grupo['grupoBeneficiarioId']]);
    if(!$programa) return 'El programa ya no está disponible'; if(!$sede) return 'La sede ya no está vinculada activamente al programa'; if(!$modalidad) return 'La modalidad ya no está vinculada activamente al programa'; if(!$jornada || !$beneficiario) return 'La jornada o el grupo beneficiario ya no está disponible'; if(!$nut) return 'La configuración nutricional ya no está disponible';
    if($grupo['vigenciaDesde']<$programa['fechaInicio'] || $grupo['vigenciaDesde']>$programa['fechaFin'] || ($grupo['vigenciaHasta']!==null && ($grupo['vigenciaHasta']<$grupo['vigenciaDesde'] || $grupo['vigenciaHasta']>$programa['fechaFin']))) return 'La vigencia histórica no está dentro del programa vigente';
    $fueraDesde=$grupo['vigenciaDesde']<$nut['vigenciaDesde'];
    $fueraHasta=$nut['vigenciaHasta']!==null && ($grupo['vigenciaDesde']>$nut['vigenciaHasta'] || ($grupo['vigenciaHasta']!==null && $grupo['vigenciaHasta']>$nut['vigenciaHasta']));
    if($fueraDesde || $fueraHasta) return 'La vigencia histórica ya no es compatible con la configuración nutricional';
    $jm=programasFila('SELECT id FROM PlaneacionProgramaSedesJornadasModalidades WHERE programaSedeId=? AND programaId=? AND sedeId=? AND jornadaId=? AND modalidadId=? AND programaModalidadId=? AND estado=1 AND vigente=1 AND vigenciaDesde<=? AND (vigenciaHasta IS NULL OR vigenciaHasta>=?) LIMIT 1','iiiiiiss',[(int)$grupo['programaSedeId'],(int)$grupo['programaId'],(int)$grupo['sedeId'],(int)$grupo['jornadaId'],(int)$grupo['modalidadId'],(int)$grupo['programaModalidadId'],$grupo['vigenciaDesde'],$grupo['vigenciaHasta']??$programa['fechaFin']]);
    if(!$jm) { $otra=programasFila('SELECT id FROM PlaneacionProgramaSedesJornadasModalidades WHERE programaSedeId=? AND jornadaId=? AND estado=1 AND vigente=1 LIMIT 1','ii',[(int)$grupo['programaSedeId'],(int)$grupo['jornadaId']]); if($otra) return 'La jornada tiene una configuración activa incompatible'; }
    if($jm && programasFila('SELECT id FROM PlaneacionProgramaSedeJornadaModalidadGrupos WHERE programaSedeJornadaModalidadId=? AND grupoBeneficiarioId=? AND estado=1 AND vigente=1 LIMIT 1','ii',[(int)$jm['id'],(int)$grupo['grupoBeneficiarioId']])) return 'Ya existe una configuración activa equivalente';
    return null;
}
function psmgDetalle(int $programaId,int $sedeId,bool $historial=false): array {
    psmgPrograma($programaId); $sede=psmgSede($programaId,$sedeId);
    $where=$historial?'':' AND jm.programaSedeId=? AND jm.estado=1 AND jm.vigente=1';
    $tipos=$historial?'ii':'iii'; $valores=$historial?[$programaId,$sedeId]:[$programaId,$sedeId,$sede['programaSedeId']];
    $jornadas=programasConsultar('SELECT jm.id,jm.programaSedeId,jm.jornadaId,j.codigo jornadaCodigo,j.nombre jornadaNombre,jm.modalidadId,m.codigo modalidadCodigo,m.nombre modalidadNombre,jm.vigenciaDesde,jm.vigenciaHasta,jm.estado,jm.vigente,jm.configuradoAt,jm.cerradoAt FROM PlaneacionProgramaSedesJornadasModalidades jm INNER JOIN PlaneacionJornadasAlimentarias j ON j.id=jm.jornadaId INNER JOIN PlaneacionModalidadesAlimentarias m ON m.id=jm.modalidadId WHERE jm.programaId=? AND jm.sedeId=?'.$where.' ORDER BY j.nombre,jm.id',$tipos,$valores);
    foreach($jornadas as &$j) { foreach(['id','programaSedeId','jornadaId','modalidadId','estado'] as $k)$j[$k]=(int)$j[$k]; $j['vigente']=$j['vigente']===null?null:(int)$j['vigente']; $gwhere=$historial?'':' AND g.estado=1 AND g.vigente=1'; $j['grupos']=programasConsultar('SELECT g.id,g.grupoBeneficiarioId,b.codigo,b.nombre,g.programaModalidadGrupoId,g.gradoMinimo,g.gradoMaximo,g.vigenciaDesde,g.vigenciaHasta,g.estado,g.vigente,g.configuradoAt,g.cerradoAt FROM PlaneacionProgramaSedeJornadaModalidadGrupos g INNER JOIN PlaneacionGruposBeneficiarios b ON b.id=g.grupoBeneficiarioId WHERE g.programaSedeJornadaModalidadId=?'.$gwhere.' ORDER BY b.nombre,g.id','i',[$j['id']]); foreach($j['grupos'] as &$g){foreach(['id','grupoBeneficiarioId','programaModalidadGrupoId','estado'] as $k)$g[$k]=(int)$g[$k];foreach(['gradoMinimo','gradoMaximo'] as $k)$g[$k]=$g[$k]===null?null:(int)$g[$k];$g['vigente']=$g['vigente']===null?null:(int)$g['vigente'];} unset($g); } unset($j);
    return $jornadas;
}
?>
