<?php
declare(strict_types=1);

/* Aplicación atómica. No usa endpoints que abren/cierran su propia transacción. */
require_once __DIR__ . '/PlaneacionProgramaMinutasVistaPreviaHelper.php';
require_once __DIR__ . '/../Programas/PlaneacionMenuConfirmacionesHelper.php';

function miDato(string $campo): string {
    if (!array_key_exists($campo, $_POST) || !is_string($_POST[$campo])) {
        programasFallar('Falta un parámetro válido para completar la importación', 422, 'parametro_importacion_invalido');
    }
    $valor = trim($_POST[$campo]);
    if ($valor === '') {
        programasFallar('Falta un parámetro válido para completar la importación', 422, 'parametro_importacion_invalido');
    }
    return $valor;
}

function miControl(array $c,array $u,string $k,string $ha,string $hc):?array {
    $x=programasFila('SELECT * FROM PlaneacionProgramaMinutasImportaciones WHERE claveIdempotencia=? LIMIT 1 FOR UPDATE','s',[$k]);
    if(!$x)return null;
    if((int)$x['programaId']!==$c['programaId']||(int)$x['programaModalidadId']!==$c['programaModalidadId']||(int)$x['modalidadId']!==$c['modalidadId']||(int)$x['createdBy']!==(int)$u['id']||!hash_equals((string)$x['huellaArchivo'],$ha)||!hash_equals((string)$x['huellaComparacion'],$hc))programasFallar('La clave de idempotencia ya fue utilizada con información diferente',409,'idempotencia_conflictiva');
    return $x;
}
function miResultado(array $c):array {return ['importacionRealizada'=>true,'estadoImportacion'=>'COMPLETADA','contexto'=>$c,'resumen'=>[],'menusCreados'=>[],'menusConservados'=>[],'menusActualizados'=>[],'identidadesTemporales'=>[],'preparacionesAgregadas'=>[],'preparacionesConservadas'=>[],'preparacionesRetiradas'=>[],'ingredientesAgregados'=>[],'ingredientesConservados'=>[],'ingredientesRetirados'=>[],'gramajesNuevos'=>[],'gramajesModificados'=>[],'gramajesConservados'=>[],'configuracionesConfirmadas'=>[],'configuracionesConservadas'=>[],'configuracionesInvalidadas'=>[]];}
function miGrupos(array $c):array {
    $f=programasConsultar('SELECT c.id,c.grupoBeneficiarioId FROM PlaneacionProgramaModalidadGruposBeneficiarios c WHERE c.programaModalidadId=? AND c.programaId=? AND c.modalidadId=? AND c.estado=1 AND c.vigente=1 AND c.cancelada=0 AND c.cerradoAt IS NULL AND (c.vigenciaHasta IS NULL OR c.vigenciaHasta>=?) FOR UPDATE','iiis',[$c['programaModalidadId'],$c['programaId'],$c['modalidadId'],gruposConfiguracionHoy()]);$r=[];
    foreach($f as$x){$g=(int)$x['grupoBeneficiarioId'];if(isset($r[$g]))programasFallar('Existe más de una configuración técnica vigente para un grupo beneficiario',409,'grupo_tecnico_ambiguo');$r[$g]=(int)$x['id'];}
    if(!$r)programasFallar('No hay configuraciones técnicas vigentes para los grupos del formato',409,'grupos_tecnicos_no_disponibles');return $r;
}
function miModalidad(int $menuId,array $c,int $uid):int {
    $activas=programasConsultar('SELECT id,programaModalidadId,modalidadId FROM PlaneacionProgramaMenusModalidades WHERE menuId=? AND estado=1 AND vigente=1 FOR UPDATE','i',[$menuId]);
    if(count($activas)>1)programasFallar('El menú está compartido entre modalidades y no puede importarse',409,'menu_modalidad_no_exclusiva');
    if($activas){$x=$activas[0];if((int)$x['programaModalidadId']!==$c['programaModalidadId']||(int)$x['modalidadId']!==$c['modalidadId'])programasFallar('El menú existente está asociado a otra modalidad y no puede importarse en esta minuta',409,'menu_modalidad_no_exclusiva');return(int)$x['id'];}
    return(int)pmcEjecutar('INSERT INTO PlaneacionProgramaMenusModalidades(menuId,programaModalidadId,programaId,modalidadId,estado,vigente,origenMigracion,asociadoAt,desvinculadoAt,createdBy,updatedBy,createdAt,updatedAt) VALUES(?,?,?,?,1,1,0,NOW(),NULL,?,?,NOW(),NOW())','iiiiii',[$menuId,$c['programaModalidadId'],$c['programaId'],$c['modalidadId'],$uid,$uid],'modalidad_menu_duplicada')['insertId'];
}
function miMenu(array $p,array $c,array $u,array &$r):array {
    if($p['menuId']){$m=programasFila('SELECT id,codigo,nombre,estado FROM PlaneacionProgramaMenus WHERE id=? AND programaId=? LIMIT 1 FOR UPDATE','ii',[(int)$p['menuId'],$c['programaId']]);if(!$m||(int)$m['estado']!==1)programasFallar('El menú dejó de estar disponible durante la importación',409,'menu_no_disponible');$mm=miModalidad((int)$m['id'],$c,(int)$u['id']);$r['menusConservados'][]=['menuId'=>(int)$m['id'],'menuModalidadId'=>$mm];return['menuId'=>(int)$m['id'],'menuModalidadId'=>$mm];}
    $n=trim((string)$p['nombre']);$q=pmcEjecutar('INSERT INTO PlaneacionProgramaMenus(programaModalidadId,programaId,modalidadId,codigo,nombre,descripcion,estado,createdBy,updatedBy,createdAt,updatedAt) VALUES(?,?,?,?,?,NULL,1,?,?,NOW(),NOW())','iiissii',[$c['programaModalidadId'],$c['programaId'],$c['modalidadId'],pmcCodigoTemporal(),$n,$u['id'],$u['id']],'menu_codigo_duplicado');$id=(int)$q['insertId'];$codigo=pmcCodigo('MEN',$id);pmcEjecutar('UPDATE PlaneacionProgramaMenus SET codigo=?,updatedBy=?,updatedAt=NOW() WHERE id=?','sii',[$codigo,$u['id'],$id]);$mm=miModalidad($id,$c,(int)$u['id']);$r['menusCreados'][]=['menuId'=>$id,'menuModalidadId'=>$mm,'codigo'=>$codigo,'nombre'=>$n];$r['identidadesTemporales'][]=['identidadTemporal'=>$p['identidadTemporal'],'menuId'=>$id,'codigo'=>$codigo];return['menuId'=>$id,'menuModalidadId'=>$mm];
}
function miPreparacion(int $menuId,int $prepId,array $c,int $uid,array &$r):int {
    $x=programasFila('SELECT id FROM PlaneacionProgramaMenusPreparaciones WHERE menuId=? AND preparacionId=? AND estado=1 AND vigente=1 LIMIT 1 FOR UPDATE','ii',[$menuId,$prepId]);
    if($x){$r['preparacionesConservadas'][]=['menuPreparacionId'=>(int)$x['id']];return(int)$x['id'];}
    $maestra=programasFila('SELECT id FROM PlaneacionPreparaciones WHERE id=? AND estado=1 LIMIT 1 FOR UPDATE','i',[$prepId]);
    if(!$maestra)programasFallar('La preparación maestra dejó de estar disponible durante la importación',409,'preparacion_no_disponible');
    $id=(int)pmcEjecutar('INSERT INTO PlaneacionProgramaMenusPreparaciones(menuId,programaModalidadId,programaModalidadPreparacionId,preparacionId,estado,vigente,createdBy,updatedBy,createdAt,updatedAt,desvinculadoAt) VALUES(?,NULL,NULL,?,1,1,?,?,NOW(),NOW(),NULL)','iiii',[$menuId,$prepId,$uid,$uid],'preparacion_menu_duplicada')['insertId'];
    $r['preparacionesAgregadas'][]=['menuId'=>$menuId,'preparacionId'=>$prepId,'menuPreparacionId'=>$id];return $id;
}function miIngrediente(int $menuId,int $mpId,int $productoId,int $uid,array &$r):int {
    $x=programasFila('SELECT id FROM PlaneacionProgramaMenusPreparacionesProductos WHERE menuPreparacionId=? AND productoId=? AND estado=1 AND vigente=1 LIMIT 1 FOR UPDATE','ii',[$mpId,$productoId]);if($x){$r['ingredientesConservados'][]=['menuPreparacionProductoId'=>(int)$x['id']];return(int)$x['id'];}$id=(int)pmcEjecutar('INSERT INTO PlaneacionProgramaMenusPreparacionesProductos(menuPreparacionId,menuId,productoId,estado,vigente,origenMigracion,agregadoAt,retiradoAt,createdBy,updatedBy,createdAt,updatedAt) VALUES(?,?,?,1,1,0,NOW(),NULL,?,?,NOW(),NOW())','iiiii',[$mpId,$menuId,$productoId,$uid,$uid],'ingrediente_menu_duplicado')['insertId'];$r['ingredientesAgregados'][]=['menuPreparacionProductoId'=>$id,'productoId'=>$productoId];return$id;
}
function miGramajes(array $i,int $menuId,int $mpId,int $mmId,array $c,array $grupos,int $uid,array &$r):void {
    foreach($i['gramajes'] as $g){$gb=(int)$g['grupoBeneficiarioId'];if(!isset($grupos[$gb]))programasFallar('El grupo técnico dejó de estar disponible durante la importación',409,'grupo_tecnico_no_disponible');$cant=mvpDecimal((string)$g['cantidadPropuesta']);$x=programasFila('SELECT id,cantidadBrutaPorBeneficiario FROM PlaneacionProgramaMenusPreparacionesGramajes WHERE menuPreparacionProductoId=? AND menuModalidadId=? AND programaModalidadGrupoId=? LIMIT 1 FOR UPDATE','iii',[$i['menuPreparacionProductoId'],$mmId,$grupos[$gb]]);$anterior=$x?mvpDecimal($x['cantidadBrutaPorBeneficiario']):null;if($x&&$anterior!==null&&$anterior===$cant){$r['gramajesConservados'][]=['gramajeId'=>(int)$x['id']];continue;}if($x){pmcEjecutar('UPDATE PlaneacionProgramaMenusPreparacionesGramajes SET cantidadBrutaPorBeneficiario=?,updatedBy=?,updatedAt=NOW() WHERE id=?','sii',[$cant,$uid,(int)$x['id']]);$r['gramajesModificados'][]=['gramajeId'=>(int)$x['id']];continue;}$n=pmcEjecutar('INSERT INTO PlaneacionProgramaMenusPreparacionesGramajes(gramajeOrigenId,menuId,menuPreparacionId,menuPreparacionProductoId,productoId,menuModalidadId,programaModalidadId,programaId,modalidadId,programaModalidadGrupoId,grupoBeneficiarioId,cantidadBrutaPorBeneficiario,createdBy,updatedBy,createdAt,updatedAt) VALUES(NULL,?,?,?,?,?,?,?,?,?,?,?,?,?,NOW(),NOW())','iiiiiiiiiisii',[$menuId,$mpId,$i['menuPreparacionProductoId'],$i['productoId'],$mmId,$c['programaModalidadId'],$c['programaId'],$c['modalidadId'],$grupos[$gb],$gb,$cant,$uid,$uid],'gramaje_menu_duplicado');$r['gramajesNuevos'][]=['gramajeId'=>(int)$n['insertId']];}
}function miConfirmar(int $menuId,int $mpId,int $mmId,array $c,int $uid,array &$r):void {
    $t=pmgContexto($c['programaId'],$menuId,$mpId,$mmId,true);$rev=pmcfRevision($t,date('Y-m-d'),true);$x=pmcfConfirmacion($t,true,true);
    if($x&&hash_equals((string)$x['configuracionHash'],$rev['hash'])){$r['configuracionesConservadas'][]=['confirmacionId'=>(int)$x['id']];return;}
    if($x){pmcfInvalidar($mpId,$mmId,$uid,'Invalidación automática por importación de minuta');$r['configuracionesInvalidadas'][]=['confirmacionId'=>(int)$x['id']];}
    if($rev['noDisponible']||$rev['pendientes'])programasFallar('La importación no puede completarse porque una preparación requerida no es confirmable',409,'configuracion_importada_no_confirmable');
    $q=pmcEjecutar('INSERT INTO PlaneacionProgramaMenusPreparacionesConfirmaciones(menuId,menuPreparacionId,menuModalidadId,programaModalidadId,programaId,modalidadId,estado,vigente,confirmadaAt,confirmadaBy,observacion,anuladaAt,anuladaBy,motivoAnulacion,configuracionHash,configuracionConfirmada,createdAt,updatedAt) VALUES(?,?,?,?,?,?,1,1,NOW(),?,NULL,NULL,NULL,NULL,?,?,NOW(),NOW())','iiiiiiiss',[$menuId,$mpId,$mmId,$c['programaModalidadId'],$c['programaId'],$c['modalidadId'],$uid,$rev['hash'],pmcfJson($rev['snapshot'])],'confirmacion_duplicada');$r['configuracionesConfirmadas'][]=['confirmacionId'=>(int)$q['insertId']];
}function miAplicar(array $vista,array $c,array $u):array {$r=miResultado($c);$grupos=miGrupos($c);foreach($vista['menus']as$p){$m=miMenu($p,$c,$u,$r);$confirmar=[];foreach($p['preparaciones']as$pp){$prep=(int)$pp['preparacionId'];if($pp['estado']==='RETIRAR'){$id=(int)$pp['menuPreparacionId'];pmcfInvalidar($id,null,(int)$u['id'],'Invalidación automática por retiro en importación de minuta');pmcEjecutar('UPDATE PlaneacionProgramaMenusPreparacionesProductos SET estado=0,vigente=NULL,retiradoAt=NOW(),updatedBy=?,updatedAt=NOW() WHERE menuPreparacionId=? AND estado=1 AND vigente=1','ii',[$u['id'],$id]);pmcEjecutar('UPDATE PlaneacionProgramaMenusPreparaciones SET estado=0,vigente=NULL,desvinculadoAt=NOW(),updatedBy=?,updatedAt=NOW() WHERE id=? AND estado=1 AND vigente=1','ii',[$u['id'],$id]);$r['preparacionesRetiradas'][]=['menuPreparacionId'=>$id];continue;}$mp=miPreparacion($m['menuId'],$prep,$c,(int)$u['id'],$r);$confirmar[$mp]=true;$propuestos=[];foreach($pp['ingredientes']as$i){if($i['estado']==='RETIRAR')continue;$prod=(int)$i['productoId'];$propuestos[$prod]=true;$i['menuPreparacionProductoId']=miIngrediente($m['menuId'],$mp,$prod,(int)$u['id'],$r);miGramajes($i,$m['menuId'],$mp,$m['menuModalidadId'],$c,$grupos,(int)$u['id'],$r);}$actuales=programasConsultar('SELECT id,productoId FROM PlaneacionProgramaMenusPreparacionesProductos WHERE menuPreparacionId=? AND estado=1 AND vigente=1 FOR UPDATE','i',[$mp]);foreach($actuales as$a)if(!isset($propuestos[(int)$a['productoId']])){pmcEjecutar('UPDATE PlaneacionProgramaMenusPreparacionesProductos SET estado=0,vigente=NULL,retiradoAt=NOW(),updatedBy=?,updatedAt=NOW() WHERE id=?','ii',[$u['id'],(int)$a['id']]);$r['ingredientesRetirados'][]=['menuPreparacionProductoId'=>(int)$a['id']];}}foreach(array_keys($confirmar)as$mp)miConfirmar($m['menuId'],(int)$mp,$m['menuModalidadId'],$c,(int)$u['id'],$r);}foreach($r as$k=>$v)if(is_array($v)&&$k!=='contexto'&&$k!=='resumen')$r['resumen'][$k]=count($v);return$r;}
function miImportar(array $c,array $u,string $archivo,string $clave,string $ha,string $hc):array {
    global $conexion;
    if(!preg_match('/^[A-Za-z0-9._:-]{16,128}$/',$clave))programasFallar('La clave de idempotencia no es válida',422,'clave_idempotencia_invalida');
    $archivoHash=hash_file('sha256',$archivo);if($archivoHash===false||!hash_equals($ha,$archivoHash))programasFallar('El archivo recibido no corresponde a la huella enviada',409,'huella_archivo_distinta');
    if(!$conexion->begin_transaction())programasFallar('No fue posible iniciar la transacción',500,'transaccion_no_iniciada');
    try {
        /* Se recupera lo completado antes de consultar nuevamente el estado de la minuta. */
        $old=miControl($c,$u,$clave,$ha,$hc);
        if($old&&$old['estado']==='COMPLETADA'){$r=json_decode((string)$old['resultado'],true);if(!is_array($r))programasFallar('El resultado histórico de la importación no es válido',500,'resultado_importacion_invalido');if(!$conexion->commit())programasFallar('No fue posible confirmar la transacción',500,'transaccion_no_confirmada');return $r;}
        if($old)programasFallar('La operación con esta clave continúa en proceso; reintenta con la misma clave',409,'idempotencia_en_proceso');
        pmpContexto($c['programaId'],$c['modalidadId'],true);$l=mlLeer($archivo,$c);$v=mvValidar($l,$c);$vp=mvpVista($v,$c,$archivo);
        if(!$v['archivoValido']||!$vp['vistaPreviaDisponible'])programasFallar('El archivo no es válido para importar',409,'archivo_no_importable');
        if(!hash_equals($hc,$vp['huellaComparacion']))programasFallar('La información cambió; genera nuevamente la vista previa',409,'huella_comparacion_distinta');
        try {$q=programasEjecutar('INSERT INTO PlaneacionProgramaMinutasImportaciones(programaId,programaModalidadId,modalidadId,claveIdempotencia,huellaArchivo,huellaComparacion,estado,resultado,createdBy,createdAt,finalizadaAt) VALUES(?,?,?,?,?,?,\'EN_PROCESO\',NULL,?,NOW(),NULL)','iiisssi',[$c['programaId'],$c['programaModalidadId'],$c['modalidadId'],$clave,$ha,$hc,$u['id']]);}
        catch(mysqli_sql_exception $e){if((int)$e->getCode()!==1062)throw $e;$conexion->rollback();if(!$conexion->begin_transaction())programasFallar('No fue posible reiniciar la transacción',500,'transaccion_no_iniciada');$concurrente=miControl($c,$u,$clave,$ha,$hc);if($concurrente&&$concurrente['estado']==='COMPLETADA'){$r=json_decode((string)$concurrente['resultado'],true);if(!is_array($r))programasFallar('El resultado histórico de la importación no es válido',500,'resultado_importacion_invalido');if(!$conexion->commit())programasFallar('No fue posible confirmar la transacción',500,'transaccion_no_confirmada');return $r;}programasFallar('La operación con esta clave continúa en proceso; reintenta con la misma clave',409,'idempotencia_en_proceso');}
        $r=miAplicar($vp,$c,$u);$json=json_encode($r,JSON_UNESCAPED_UNICODE|JSON_UNESCAPED_SLASHES);if($json===false)programasFallar('No fue posible serializar el resultado de la importación',500,'resultado_importacion_invalido');
        programasEjecutar('UPDATE PlaneacionProgramaMinutasImportaciones SET estado=\'COMPLETADA\',resultado=?,finalizadaAt=NOW() WHERE id=? AND estado=\'EN_PROCESO\'','si',[$json,(int)$q['insertId']]);
        if(!$conexion->commit())programasFallar('No fue posible confirmar la transacción',500,'transaccion_no_confirmada');return $r;
    } catch(Throwable $e){$conexion->rollback();throw $e;}
}?>
