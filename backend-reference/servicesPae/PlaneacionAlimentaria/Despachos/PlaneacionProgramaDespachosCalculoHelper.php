<?php
declare(strict_types=1);

require_once __DIR__ . '/PlaneacionProgramaDespachosHelper.php';
require_once __DIR__ . '/../Programas/PlaneacionMenuConfirmacionesHelper.php';

/* DSP-01 PHP 2.2: helpers de cálculo. No contiene operaciones de escritura. */
function dsp22Error(array &$errores, string $codigo, string $mensaje, array $contexto = []): void
{
    $errores[] = array_merge(['codigo' => $codigo, 'mensaje' => $mensaje], $contexto);
}

function dsp22Fecha($valor, string $campo): string { return programasFechaValida(programasTexto($valor), $campo); }
function dsp22Ids($valor, string $campo): array
{
    if (!is_array($valor)) programasFallar('El campo ' . $campo . ' debe ser una lista', 422, $campo . '_invalido');
    $salida=[]; foreach ($valor as $id) $salida[despachosId($id, $campo)] = true;
    return array_keys($salida);
}
function dsp22Decimal(string $valor): string
{
    $valor=trim($valor);
    if (!preg_match('/^(?:0|[1-9][0-9]{0,28})(?:\.[0-9]{1,9})?$/', $valor)) throw new RuntimeException('decimal_invalido');
    $partes=explode('.', $valor, 2); return $partes[0] . (isset($partes[1]) ? str_pad($partes[1], 9, '0') : '000000000');
}
function dsp22NormalizarDecimal(string $escalado): string
{
    $escalado=ltrim($escalado, '0'); if ($escalado==='') return '0.000000000';
    if (strlen($escalado) > 38) throw new RuntimeException('decimal_38_9_desbordado');
    $escalado=str_pad($escalado, 10, '0', STR_PAD_LEFT);
    return substr($escalado,0,-9) . '.' . substr($escalado,-9);
}
function dsp22Sumar(string $a, string $b): string
{
    $a=dsp22Decimal($a); $b=dsp22Decimal($b); $carry=0; $out='';
    $a=str_pad($a,max(strlen($a),strlen($b)),'0',STR_PAD_LEFT); $b=str_pad($b,strlen($a),'0',STR_PAD_LEFT);
    for($i=strlen($a)-1;$i>=0;$i--){$n=(int)$a[$i]+(int)$b[$i]+$carry;$out=($n%10).$out;$carry=intdiv($n,10);} return dsp22NormalizarDecimal(($carry?$carry:'').$out);
}
function dsp22MultiplicarEntero(string $decimal, int $entero): string
{
    $n=dsp22Decimal($decimal); $carry=0; $out='';
    for($i=strlen($n)-1;$i>=0;$i--){$v=(int)$n[$i]*$entero+$carry;$out=($v%10).$out;$carry=intdiv($v,10);}
    return dsp22NormalizarDecimal(($carry?$carry:'').$out);
}
function dsp22ClaveConsumo(array $c): string
{
    return implode(':', [(int)$c['programaId'],(int)$c['programaSedeId'],(int)$c['sedeId'],(string)$c['fechaConsumo'],(int)$c['modalidadId'],(int)$c['jornadaId'],(int)$c['grupoBeneficiarioId'],(int)$c['programaSedeJornadaModalidadId'],(int)$c['programaSedeJornadaModalidadGrupoId'],(int)$c['programaModalidadGrupoId']]);
}
function dsp22ClavePreparacion(string $claveConsumo, int $menuPreparacionId): string { return $claveConsumo . ':MP:' . $menuPreparacionId; }
function dsp22ConsolidarSede(array $detalles): array
{
    $salida=[]; foreach($detalles as $d){
        if(!isset($d['factorBase']) || !is_string($d['factorBase']) || !preg_match('/^(?:0|[1-9][0-9]{0,10})\.[0-9]{9}$/',$d['factorBase']) || $d['factorBase']==='0.000000000') throw new RuntimeException('factor_base_invalido');
        $k=$d['sedeId'].':'.$d['productoId'].':'.$d['unidadMedidaId'];
        if(!isset($salida[$k]))$salida[$k]=['sedeId'=>$d['sedeId'],'programaSedeId'=>$d['programaSedeId'],'productoId'=>$d['productoId'],'productoCodigo'=>$d['productoCodigo'],'productoNombre'=>$d['productoNombre'],'unidadMedidaId'=>$d['unidadMedidaId'],'unidadCodigo'=>$d['unidadCodigo'],'unidadNombre'=>$d['unidadNombre'],'unidadSimbolo'=>$d['unidadSimbolo'],'unidadDimension'=>$d['unidadDimension'],'factorBase'=>$d['factorBase'],'necesidadNutricional'=>'0.000000000'];
        if($salida[$k]['factorBase']!==$d['factorBase']) throw new RuntimeException('factor_base_inconsistente');
        $salida[$k]['necesidadNutricional']=dsp22Sumar($salida[$k]['necesidadNutricional'],$d['necesidadNutricional']);
    }ksort($salida,SORT_STRING);return array_values($salida);
}
function dsp22ConsolidarGeneral(array $porSede): array
{
    $salida=[];foreach($porSede as $x){$k=$x['productoId'].':'.$x['unidadMedidaId'];if(!isset($salida[$k])){$salida[$k]=$x;unset($salida[$k]['sedeId'],$salida[$k]['programaSedeId']);$salida[$k]['necesidadNutricional']='0.000000000';}$salida[$k]['necesidadNutricional']=dsp22Sumar($salida[$k]['necesidadNutricional'],$x['necesidadNutricional']);}ksort($salida,SORT_STRING);return array_values($salida);
}
function dsp22PruebasUnitariasCalculo(): array
{
    $casos=[['nombre'=>'100x40','resultado'=>dsp22MultiplicarEntero('40',100),'esperado'=>'4000.000000000'],['nombre'=>'cero_gramaje','resultado'=>dsp22MultiplicarEntero('0',100),'esperado'=>'0.000000000'],['nombre'=>'cero_cobertura','resultado'=>dsp22MultiplicarEntero('40',0),'esperado'=>'0.000000000'],['nombre'=>'nueve_decimales','resultado'=>dsp22MultiplicarEntero('0.123456789',3),'esperado'=>'0.370370367']];
    $detalles=[];foreach([['sedeId'=>1,'cantidad'=>'4000'],['sedeId'=>1,'cantidad'=>'1000'],['sedeId'=>2,'cantidad'=>'2000']]as $i=>$x)$detalles[]=['sedeId'=>$x['sedeId'],'programaSedeId'=>$x['sedeId'],'productoId'=>9,'productoCodigo'=>'P','productoNombre'=>'Prueba','unidadMedidaId'=>1,'unidadCodigo'=>'G','unidadNombre'=>'Gramo','unidadSimbolo'=>'g','unidadDimension'=>'MASA','factorBase'=>'1.000000000','necesidadNutricional'=>$x['cantidad'].'.000000000'];$s=dsp22ConsolidarSede($detalles);$g=dsp22ConsolidarGeneral($s);$casos[]=['nombre'=>'sede_a','resultado'=>$s[0]['necesidadNutricional'],'esperado'=>'5000.000000000'];$casos[]=['nombre'=>'sede_b','resultado'=>$s[1]['necesidadNutricional'],'esperado'=>'2000.000000000'];$casos[]=['nombre'=>'general','resultado'=>$g[0]['necesidadNutricional'],'esperado'=>'7000.000000000'];foreach($casos as &$c)$c['ok']=hash_equals($c['esperado'],$c['resultado']);unset($c);return $casos;
}
function dsp22Contexto(array $sede, array $config, string $fecha): array
{
    return ['programaSedeId'=>$sede['programaSedeId'],'sedeId'=>$sede['sedeId'],'institucionId'=>$sede['institucionId'],'institucionCodigo'=>$sede['institucionCodigo'],'institucionNombre'=>$sede['institucionNombre'],'sedeCodigoDane'=>$sede['sedeCodigoDane'],'sedeCodigoInterface'=>$sede['sedeCodigoInterface'],'sedeNombre'=>$sede['sedeNombre'],'tipoZona'=>$sede['tipoZona'],'fechaConsumo'=>$fecha,'jornadaId'=>$config['jornadaId'],'jornadaCodigo'=>$config['jornadaCodigo'],'jornadaNombre'=>$config['jornadaNombre'],'grupoBeneficiarioId'=>$config['grupoBeneficiarioId'],'grupoCodigo'=>$config['grupoCodigo'],'grupoNombre'=>$config['grupoNombre'],'gradoMinimo'=>$config['gradoMinimo'],'gradoMaximo'=>$config['gradoMaximo'],'jornadaVigenciaDesde'=>$config['jornadaVigenciaDesde'],'jornadaVigenciaHasta'=>$config['jornadaVigenciaHasta'],'grupoVigenciaDesde'=>$config['grupoVigenciaDesde'],'grupoVigenciaHasta'=>$config['grupoVigenciaHasta'],'programaSedeJornadaModalidadId'=>$config['programaSedeJornadaModalidadId'],'programaSedeJornadaModalidadGrupoId'=>$config['programaSedeJornadaModalidadGrupoId'],'programaModalidadGrupoId'=>$config['programaModalidadGrupoId']];
}
function dsp22Vigente(?string $desde, ?string $hasta, string $fecha): bool { return ($desde===null || $desde==='' || $desde<=$fecha) && ($hasta===null || $hasta==='' || $hasta>=$fecha); }
function dsp22Canonicalizar($valor)
{
    if (is_array($valor)) { $asoc=array_keys($valor)!==range(0,count($valor)-1); if($asoc) ksort($valor,SORT_STRING); foreach($valor as &$v)$v=dsp22Canonicalizar($v); unset($v); }
    return $valor;
}
function dsp22Hash(array $datos): string { $json=json_encode(dsp22Canonicalizar($datos), JSON_UNESCAPED_UNICODE|JSON_UNESCAPED_SLASHES);if($json===false)throw new RuntimeException('serializacion_hash_invalida');return hash('sha256',$json); }

/* Normaliza por la identidad programaSedeId:sedeId; nunca por sedeId aislado. */
function dsp22Seleccion(array $entrada, int $programaId): array
{
    $rutasEntrada=$entrada['rutas']??[]; $sedesDirectas=$entrada['sedeIds']??($entrada['sedes']??[]);
    if(!is_array($rutasEntrada)||!is_array($sedesDirectas)) programasFallar('La selección de rutas y sedes no es válida',422,'seleccion_invalida');
    $sedes=despachosSedes($programaId); $sedesPorId=[]; foreach($sedes as $s)$sedesPorId[(int)$s['sedeId']][]=$s;
    $asignaciones=despachosAsignacionesRuta($programaId); $porRuta=[];$porSede=[];foreach($asignaciones as $a){$porRuta[(int)$a['rutaId']][]=$a;$porSede[(int)$a['sedeId']][]=$a;}
    $rutasValidas=[];foreach(despachosRutas($programaId) as $r)$rutasValidas[(int)$r['id']]=$r;
    $entradaRutas=[];
    foreach($rutasEntrada as $r){
        if(!is_array($r))programasFallar('Una ruta seleccionada no es válida',422,'ruta_invalida');$rutaId=despachosId($r['rutaId']??null,'ruta');if(!isset($rutasValidas[$rutaId]))programasFallar('Una ruta no pertenece al programa',422,'ruta_ajena');$tipo=mb_strtoupper(programasTexto($r['tipoSeleccion']??''),'UTF-8');if(!in_array($tipo,['COMPLETA','PARCIAL'],true))programasFallar('El tipo de selección de ruta no es válido',422,'tipo_seleccion_invalido');
        if(!isset($entradaRutas[$rutaId]))$entradaRutas[$rutaId]=['completa'=>false,'sedeIds'=>[]];if($tipo==='COMPLETA')$entradaRutas[$rutaId]['completa']=true;else foreach(dsp22Ids($r['sedeIds']??[],'sede') as $id)$entradaRutas[$rutaId]['sedeIds'][(int)$id]=true;
    }
    $seleccion=[];$rutasNorm=[];
    foreach($entradaRutas as $rutaId=>$entradaRuta){
        $permitidas=[];foreach($porRuta[$rutaId]??[] as $a){$clave=(int)$a['programaSedeId'].':'.(int)$a['sedeId'];if(isset($permitidas[$clave]))programasFallar('La ruta contiene una asociación de sede ambigua',409,'sede_ruta_ambigua');$permitidas[$clave]=$a;}
        $ids=$entradaRuta['completa']?[]:array_keys($entradaRuta['sedeIds']);if($entradaRuta['completa']){foreach($permitidas as $a)$ids[(int)$a['sedeId']]=true;$ids=array_keys($ids);}if(!$ids)programasFallar('La ruta parcial debe incluir al menos una sede',422,'ruta_sin_sedes');sort($ids,SORT_NUMERIC);
        foreach($ids as $sedeId){$matches=[];foreach($permitidas as $a)if((int)$a['sedeId']===(int)$sedeId)$matches[]=$a;if(count($matches)!==1)programasFallar('La sede tiene una asociación de ruta ambigua',409,'sede_ruta_ambigua');$a=$matches[0];$asociacionesActivas=[];foreach($porSede[$sedeId]??[] as $asociacion)if((int)$asociacion['programaSedeId']===(int)$a['programaSedeId']&&(int)$asociacion['sedeId']===(int)$a['sedeId'])$asociacionesActivas[]=$asociacion;if(count($asociacionesActivas)>1)programasFallar('La sede seleccionada mediante ruta tiene varias asociaciones activas',409,'sede_ruta_ambigua');$activa=[];foreach($sedesPorId[$sedeId]??[] as $s)if((int)$s['programaSedeId']===(int)$a['programaSedeId'])$activa[]=$s;if(count($activa)!==1)programasFallar('La sede de ruta no tiene una asociación activa inequívoca',409,'sede_programa_ambigua');$clave=(int)$a['programaSedeId'].':'.(int)$a['sedeId'];$seleccion[$clave]=array_merge($activa[0],['rutaId'=>$rutaId,'rutaSedeId'=>$a['rutaSedeId']]);}
        $rutasNorm[$rutaId]=['rutaId'=>$rutaId,'codigo'=>$rutasValidas[$rutaId]['codigo'],'nombre'=>$rutasValidas[$rutaId]['nombre'],'tipoSeleccion'=>$entradaRuta['completa']?'COMPLETA':'PARCIAL','sedeIds'=>$ids];
    }
    foreach(dsp22Ids($sedesDirectas,'sede') as $sedeId){$candidatas=$sedesPorId[$sedeId]??[];if(count($candidatas)!==1)programasFallar('La sede seleccionada no pertenece al programa o tiene una asociación ambigua',409,'sede_programa_ambigua');$s=$candidatas[0];$rutas=[];foreach($porSede[$sedeId]??[] as $a)if((int)$a['programaSedeId']===(int)$s['programaSedeId'])$rutas[]=$a;if(count($rutas)>1)programasFallar('La sede seleccionada tiene varias rutas activas y no puede asociarse inequívocamente',409,'sede_ruta_ambigua');$ruta=$rutas?$rutas[0]:null;$clave=(int)$s['programaSedeId'].':'.(int)$s['sedeId'];if(!isset($seleccion[$clave]))$seleccion[$clave]=array_merge($s,['rutaId'=>$ruta===null?null:$ruta['rutaId'],'rutaSedeId'=>$ruta===null?null:$ruta['rutaSedeId']]);if($ruta!==null){$rutaId=(int)$ruta['rutaId'];if(!isset($rutasNorm[$rutaId]))$rutasNorm[$rutaId]=['rutaId'=>$rutaId,'codigo'=>$rutasValidas[$rutaId]['codigo'],'nombre'=>$rutasValidas[$rutaId]['nombre'],'tipoSeleccion'=>'PARCIAL','sedeIds'=>[]];if($rutasNorm[$rutaId]['tipoSeleccion']!=='COMPLETA')$rutasNorm[$rutaId]['sedeIds'][]=(int)$sedeId;}}
    foreach($rutasNorm as &$r){$r['sedeIds']=array_values(array_unique(array_map('intval',$r['sedeIds'])));sort($r['sedeIds'],SORT_NUMERIC);}unset($r);if(!$seleccion)programasFallar('Debes seleccionar al menos una sede o ruta',422,'seleccion_vacia');ksort($seleccion,SORT_STRING);ksort($rutasNorm,SORT_NUMERIC);return ['rutas'=>array_values($rutasNorm),'sedes'=>array_values($seleccion)];
}
/** Orquesta DSP-01 sin HTTP, transacciones ni escrituras. */
function dsp22CalcularVistaPrevia(array $entrada): array
{
    $programaId=despachosId($entrada['programaId']??null,'programa'); $modalidadId=despachosId($entrada['modalidadId']??null,'modalidad'); $programa=despachosProgramaOperativo($programaId); $modalidad=despachosContextoModalidad($programaId,$modalidadId);
    if(!isset($entrada['fechasConsumo']) || !is_array($entrada['fechasConsumo']) || !$entrada['fechasConsumo']) programasFallar('Debes indicar al menos una fecha de consumo',422,'fechas_consumo_requeridas');
    $fechas=[]; foreach($entrada['fechasConsumo'] as $fecha)$fechas[dsp22Fecha($fecha,'fecha de consumo')]=true; $fechas=array_keys($fechas); sort($fechas,SORT_STRING);
    foreach($fechas as $fecha) if($fecha<$programa['fechaInicio'] || $fecha>$programa['fechaFin']) programasFallar('Una fecha de consumo está fuera de la vigencia del programa',422,'fecha_fuera_programa');
    $fechaDespacho=dsp22Fecha($entrada['fechaDespacho']??null,'fecha de despacho'); $fechaRequerida=array_key_exists('fechaRequerida',$entrada)&&programasTexto($entrada['fechaRequerida'])!==''?dsp22Fecha($entrada['fechaRequerida'],'fecha requerida'):null;
    $descripcion=programasTexto($entrada['descripcion']??''); if(mb_strlen($descripcion,'UTF-8')>1000)programasFallar('La descripción supera el límite permitido',422,'descripcion_invalida');
    $jornadaIds=array_key_exists('jornadaIds',$entrada)?dsp22Ids($entrada['jornadaIds'],'jornada'):[]; $seleccion=dsp22Seleccion($entrada,$programaId);
    $errores=[];$advertencias=[];$consumos=[];$detalles=[];$preparaciones=[];$menus=[];$raciones=0;$grupos=0;
    $configs=despachosConfiguracionSedes($programaId,$modalidad['programaModalidadId'],$modalidadId);$cfgPorSede=[]; foreach($configs as $c)$cfgPorSede[$c['sedeId']][]=$c;
    $cal=despachosCalendario($programaId,$modalidad['programaModalidadId'],$modalidadId); $calPorFecha=[];foreach($cal as $c)$calPorFecha[$c['fecha']][]=$c;
    foreach($seleccion['sedes'] as $sede) foreach($fechas as $fecha) {
        if($fecha<date('Y-m-d')) { dsp22Error($errores,'fecha_retroactiva_no_evidenciable','No se puede reconstruir un consumo pasado sin evidencia histórica inequívoca',['sedeId'=>$sede['sedeId'],'fechaConsumo'=>$fecha]); continue; }
        $calendarios=$calPorFecha[$fecha]??[]; if(count($calendarios)!==1){dsp22Error($errores,count($calendarios)?'calendario_ambiguo':'calendario_inexistente',count($calendarios)?'Existe más de un menú vigente para la fecha y modalidad':'No hay menú programado para la fecha y modalidad',['sedeId'=>$sede['sedeId'],'fecha'=>$fecha]);continue;} $menu=$calendarios[0]; $menus[$menu['calendarioId']]=$menu;
        $aplicables=[];foreach($cfgPorSede[$sede['sedeId']]??[] as $cfg)if((!$jornadaIds||in_array($cfg['jornadaId'],$jornadaIds,true))&&dsp22Vigente($cfg['jornadaVigenciaDesde'],$cfg['jornadaVigenciaHasta'],$fecha)&&dsp22Vigente($cfg['grupoVigenciaDesde'],$cfg['grupoVigenciaHasta'],$fecha))$aplicables[]=$cfg;
        if(!$aplicables){dsp22Error($errores,'sin_configuracion_operativa','La sede no tiene grupos operativos aplicables para la fecha',['sedeId'=>$sede['sedeId'],'fecha'=>$fecha]);continue;}
        foreach($aplicables as $cfg){$ctx=dsp22Contexto($sede,$cfg,$fecha);$cob=programasConsultar('SELECT id,cantidad,version FROM PlaneacionCoberturas WHERE programaId=? AND sedeId=? AND jornadaId=? AND modalidadId=? AND grupoBeneficiarioId=? AND programaSedeJornadaModalidadId=? AND programaSedeJornadaModalidadGrupoId=? AND estado=1 AND vigente=1 ORDER BY id', 'iiiiiii',[$programaId,$sede['sedeId'],$cfg['jornadaId'],$modalidadId,$cfg['grupoBeneficiarioId'],$cfg['programaSedeJornadaModalidadId'],$cfg['programaSedeJornadaModalidadGrupoId']]);if(count($cob)!==1){dsp22Error($errores,count($cob)?'cobertura_ambigua':'cobertura_inexistente',count($cob)?'Hay más de una cobertura activa para el contexto operativo':'No existe cobertura activa para el contexto operativo',$ctx);continue;}$cobertura=$cob[0];
            $consumo=array_merge($ctx,['programaId'=>$programaId,'modalidadId'=>$modalidadId,'programaModalidadId'=>$modalidad['programaModalidadId'],'calendarioId'=>$menu['calendarioId'],'menuId'=>$menu['menuId'],'menuModalidadId'=>$menu['menuModalidadId'],'menuCodigo'=>$menu['menuCodigo'],'menuNombre'=>$menu['menuNombre'],'coberturaId'=>(int)$cobertura['id'],'coberturaVersion'=>(int)$cobertura['version'],'cobertura'=>(int)$cobertura['cantidad']]);$consumo['claveConsumo']=dsp22ClaveConsumo($consumo);if(isset($consumos[$consumo['claveConsumo']])){dsp22Error($errores,'consumo_duplicado','La selección resuelve dos veces el mismo consumo',$consumo);continue;}$consumos[$consumo['claveConsumo']]=$consumo;$raciones+=(int)$cobertura['cantidad'];$grupos++;
            $mps=programasConsultar('SELECT id,preparacionId FROM PlaneacionProgramaMenusPreparaciones WHERE menuId=? AND estado=1 AND vigente=1 ORDER BY id','i',[$menu['menuId']]);if(!$mps){dsp22Error($errores,'menu_sin_preparaciones','El menú no tiene preparaciones vigentes',$ctx);continue;}
            foreach($mps as $mp){try{$pc=pmgContexto($programaId,(int)$menu['menuId'],(int)$mp['id'],(int)$menu['menuModalidadId']);$rev=pmcfRevision($pc,$fecha);$conf=pmcfConfirmacion($pc,true,false);if(pmcfEstado($rev,$conf)!=='CONFIRMADA'||!$conf){dsp22Error($errores,'confirmacion_no_vigente','La preparación no cuenta con una confirmación vigente y coherente',array_merge($ctx,['menuPreparacionId'=>(int)$mp['id'],'preparacionId'=>(int)$mp['preparacionId']]));continue;}pmcfSnapshotCombinaciones($conf,$pc);$preparaciones[] = array_merge($ctx,['claveConsumo'=>$consumo['claveConsumo'],'clavePreparacion'=>dsp22ClavePreparacion($consumo['claveConsumo'],(int)$mp['id']),'menuId'=>$menu['menuId'],'menuModalidadId'=>$menu['menuModalidadId']],['sedeId'=>$sede['sedeId'],'fecha'=>$fecha,'menuPreparacionId'=>(int)$mp['id'],'preparacionId'=>(int)$mp['preparacionId'],'confirmacionId'=>(int)$conf['id'],'confirmacionHash'=>$conf['configuracionHash'],'configuracionConfirmada'=>json_decode($conf['configuracionConfirmada'],true)]);$gram=[];foreach($rev['gramajes'] as $g)$gram[$g['menuPreparacionProductoId'].':'.$g['programaModalidadGrupoId']]=$g;foreach($rev['ingredientes'] as $ing){$clave=$ing['menuPreparacionProductoId'].':'.$cfg['programaModalidadGrupoId'];$g=$gram[$clave]??null;if(!$g||$g['cantidadBrutaPorBeneficiario']===null||!$ing['unidadGramajeValida']||!$ing['disponibleOperativamente']){dsp22Error($errores,'gramaje_o_producto_invalido','Falta gramaje válido o unidad/producto operativo',array_merge($ctx,['menuPreparacionId'=>(int)$mp['id'],'menuPreparacionProductoId'=>$ing['menuPreparacionProductoId'],'productoId'=>$ing['productoId']]));continue;}$origen=programasConsultar('SELECT id FROM PlaneacionProgramaMenusPreparacionesGramajes WHERE menuPreparacionProductoId=? AND menuPreparacionId=? AND menuId=? AND menuModalidadId=? AND programaModalidadId=? AND programaId=? AND modalidadId=? AND programaModalidadGrupoId=? AND grupoBeneficiarioId=?', 'iiiiiiiii',[$ing['menuPreparacionProductoId'],(int)$mp['id'],$menu['menuId'],$menu['menuModalidadId'],$modalidad['programaModalidadId'],$programaId,$modalidadId,$cfg['programaModalidadGrupoId'],$cfg['grupoBeneficiarioId']]);if(count($origen)!==1){dsp22Error($errores,count($origen)?'gramaje_ambiguo':'gramaje_inexistente','No existe un gramaje inequívoco para el contexto exacto',array_merge($ctx,['menuPreparacionProductoId'=>$ing['menuPreparacionProductoId']]));continue;}$cantidad=pmgCantidad($g['cantidadBrutaPorBeneficiario']);$necesidad=dsp22MultiplicarEntero($cantidad,(int)$cobertura['cantidad']);$factor=programasFila('SELECT factorBase FROM PlaneacionUnidadesMedida WHERE id=? AND estado=1 LIMIT 1','i',[(int)$ing['unidadMedidaId']]);if(!$factor||!preg_match('/^(?:0|[1-9][0-9]{0,10})\\.[0-9]{9}$/',(string)$factor['factorBase'])||(string)$factor['factorBase']==='0.000000000'){dsp22Error($errores,'factor_base_invalido','La unidad nutricional no tiene un factor base positivo y válido',array_merge($ctx,['unidadMedidaId'=>(int)$ing['unidadMedidaId']]));continue;}$d=array_merge($ctx,['claveConsumo'=>$consumo['claveConsumo'],'clavePreparacion'=>dsp22ClavePreparacion($consumo['claveConsumo'],(int)$mp['id']),'menuId'=>$menu['menuId'],'menuPreparacionId'=>(int)$mp['id'],'menuPreparacionProductoId'=>$ing['menuPreparacionProductoId'],'gramajeOrigenId'=>(int)$origen[0]['id'],'productoId'=>$ing['productoId'],'productoCodigo'=>$ing['codigo'],'productoNombre'=>$ing['descripcion'],'unidadMedidaId'=>(int)$ing['unidadMedidaId'],'unidadCodigo'=>$ing['unidadCodigo'],'unidadNombre'=>$ing['unidadNombre'],'unidadSimbolo'=>$ing['unidadSimbolo'],'unidadDimension'=>$ing['unidadDimension'],'cantidadBrutaPorBeneficiario'=>$cantidad,'cobertura'=>(int)$cobertura['cantidad'],'necesidadNutricional'=>$necesidad,'factorBase'=>(string)$factor['factorBase']]);$detalles[]=$d;}}catch(Throwable $x){dsp22Error($errores,'preparacion_incompatible',$x instanceof PlaneacionProgramasException?$x->getMessage():'No fue posible resolver la preparación',array_merge($ctx,['menuPreparacionId'=>(int)$mp['id']]));}}
        }
    }
    /* El general se construye solo desde los consolidados finales por sede. */
    $porSede=dsp22ConsolidarSede($detalles); $general=dsp22ConsolidarGeneral($porSede);
    $coincidencias=[];foreach($consumos as $c){$encontradas=programasConsultar("SELECT d.id despachoId,d.codigo,c.id consumoId FROM PlaneacionDespachosGeneradosConsumos c INNER JOIN PlaneacionDespachosGenerados d ON d.id=c.despachoId WHERE d.estadoProceso<>'ANULADO' AND c.estadoRegistro='ACTIVO' AND c.programaId=? AND c.sedeOrigenId=? AND c.fechaConsumo=? AND c.modalidadId=? AND c.jornadaId=? AND c.grupoBeneficiarioId=? ORDER BY d.id,c.id",'iisiii',[$programaId,$c['sedeId'],$c['fechaConsumo'],$modalidadId,$c['jornadaId'],$c['grupoBeneficiarioId']]);foreach($encontradas as $x)$coincidencias[]=array_merge(['claveConsumo'=>$c['claveConsumo'],'sedeId'=>$c['sedeId'],'fechaConsumo'=>$c['fechaConsumo'],'jornadaId'=>$c['jornadaId'],'grupoBeneficiarioId'=>$c['grupoBeneficiarioId']],['despachoId'=>(int)$x['despachoId'],'codigo'=>$x['codigo'],'consumoId'=>(int)$x['consumoId']]);}
    $consumos=array_values($consumos);usort($consumos,function($a,$b){return strcmp($a['claveConsumo'],$b['claveConsumo']);});usort($preparaciones,function($a,$b){return strcmp($a['clavePreparacion']??'', $b['clavePreparacion']??'');});usort($detalles,function($a,$b){return strcmp(($a['clavePreparacion']??'').':'.($a['menuPreparacionProductoId']??0),($b['clavePreparacion']??'').':'.($b['menuPreparacionProductoId']??0));});$valida=!$errores&&!empty($consumos)&&!empty($detalles);if(!$consumos)$advertencias[]='No se encontraron consumos aplicables para la selección.'; $base=['seleccionNormalizada'=>$seleccion,'programa'=>$programa,'modalidad'=>$modalidad,'fechasConsumo'=>$fechas,'fechaDespacho'=>$fechaDespacho,'fechaRequerida'=>$fechaRequerida,'descripcion'=>$descripcion,'consumos'=>$consumos,'preparaciones'=>$preparaciones,'detallesNutricionales'=>$detalles,'consolidadoPorSede'=>$porSede,'consolidadoGeneral'=>$general,'errores'=>$errores,'coincidencias'=>$coincidencias];$hash=dsp22Hash($base);
return ['rpta'=>'si','mensaje'=>$valida?'Vista previa calculada correctamente':'La vista previa contiene inconsistencias que deben corregirse','data'=>['seleccionNormalizada'=>$seleccion,'fechasConsumo'=>$fechas,'fechaDespacho'=>$fechaDespacho,'fechaRequerida'=>$fechaRequerida,'descripcion'=>$descripcion,'menus'=>array_values($menus),'consumosPorSede'=>$consumos,'preparaciones'=>$preparaciones,'detallesNutricionales'=>$detalles,'consolidadoPorSede'=>$porSede,'consolidadoGeneral'=>$general,'totales'=>['sedes'=>count($seleccion['sedes']),'fechas'=>count($fechas),'grupos'=>$grupos,'raciones'=>$raciones,'productos'=>count($general)],'errores'=>$errores,'advertencias'=>$advertencias,'coincidenciasDespachos'=>$coincidencias,'vistaPreviaValida'=>$valida,'hashGeneracion'=>$hash]];
}
?>
