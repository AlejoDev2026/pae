<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramasHelper.php';
if (($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'OPTIONS') exit;
require_once __DIR__ . '/../Coberturas/PlaneacionCoberturasHelper.php';

try {
    programasValidarMetodo('POST');
    $usuario=programasUsuarioAutenticado();
    programasExigirPermiso($usuario,'PLANEACION_ALIMENTARIA_GESTIONAR');
    $entrada=programasEntrada();
    $programaId=psmgId($entrada['programaId']??'','programa');
    $sedeId=psmgId($entrada['sedeId']??'','sede');
    $programaSedeId=psmgId($entrada['programaSedeId']??'','vinculo de sede');
    $jornadaId=psmgId($entrada['jornadaId']??'','jornada');
    $modalidadId=psmgId($entrada['modalidadId']??'','modalidad');
    $grupoId=psmgId($entrada['grupoBeneficiarioId']??'','grupo');
    $desde=psmgFecha($entrada['vigenciaDesde']??'','vigencia inicial');
    $hasta=programasTexto($entrada['vigenciaHasta']??'')===''?null:psmgFecha($entrada['vigenciaHasta'],'vigencia final');
    $grados=psmgGradosOperativos($entrada);
    $gradosEsperados=psmgGradosEsperados($entrada);
    $cantidadPresente=array_key_exists('cantidad',$entrada) && $entrada['cantidad']!==null && $entrada['cantidad']!=='';
    $cantidad=$cantidadPresente?coberturasEnteroNoNegativo($entrada['cantidad'],'cantidad'):null;
    $version=array_key_exists('versionEsperada',$entrada) && $entrada['versionEsperada']!==null && $entrada['versionEsperada']!==''?coberturasEnteroNoNegativo($entrada['versionEsperada'],'version esperada'):null;
    $motivo=$cantidadPresente?coberturasMotivo($entrada['motivo']??null):null;
    $operacionSolicitada=array_key_exists('programaSedeJornadaModalidadGrupoId',$entrada) && $entrada['programaSedeJornadaModalidadGrupoId']!==null && $entrada['programaSedeJornadaModalidadGrupoId']!==''?psmgId($entrada['programaSedeJornadaModalidadGrupoId'],'asociacion operativa'):null;

    global $conexion;
    if(!$conexion->begin_transaction()) programasFallar('No fue posible iniciar la transaccion',500,'transaccion_no_iniciada');
    $programa=psmgPrograma($programaId,true);
    psmgValidarVigencia($programa,$desde,$hasta);
    $sede=psmgSede($programaId,$sedeId,true);
    if($programaSedeId!==$sede['programaSedeId']) programasFallar('El vinculo de sede ya no es el vigente para el programa',409,'vinculo_sede_desactualizado');
    if(!programasFila('SELECT id FROM PlaneacionJornadasAlimentarias WHERE id=? AND estado=1 FOR UPDATE','i',[$jornadaId])) programasFallar('La jornada no existe o esta inactiva',404,'jornada_no_encontrada');
    $grupo=programasFila('SELECT id,codigo,nombre FROM PlaneacionGruposBeneficiarios WHERE id=? AND estado=1 FOR UPDATE','i',[$grupoId]);
    if(!$grupo) programasFallar('El grupo no existe o esta inactivo',404,'grupo_no_encontrado');
    $modalidad=psmgModalidad($programaId,$modalidadId,$usuario['id']);

    $jornada=programasFila('SELECT id,modalidadId,vigenciaDesde,vigenciaHasta FROM PlaneacionProgramaSedesJornadasModalidades WHERE programaSedeId=? AND jornadaId=? AND estado=1 AND vigente=1 LIMIT 1 FOR UPDATE','ii',[$programaSedeId,$jornadaId]);
    if($jornada && ((int)$jornada['modalidadId']!==$modalidadId || $jornada['vigenciaDesde']!==$desde || $jornada['vigenciaHasta']!==$hasta)) programasFallar('La jornada ya esta configurada con otro contexto; no se crean versiones silenciosas',409,'jornada_configuracion_conflictiva');
    if(!$jornada) {
        $nutricional=psmgContextoTecnico($programa,$modalidad,$grupo,$usuario['id']);
        psmgValidarVigencia($programa,$desde,$hasta,psmgNutricionalVigencia($nutricional));
        $jornadaIdOperacion=programasEjecutar('INSERT INTO PlaneacionProgramaSedesJornadasModalidades(programaSedeId,programaId,sedeId,jornadaId,programaModalidadId,modalidadId,vigenciaDesde,vigenciaHasta,estado,vigente,configuradoAt,cerradoAt,createdBy,updatedBy,createdAt,updatedAt) VALUES(?,?,?,?,?,?,?, ?,1,1,NOW(),NULL,?,?,NOW(),NOW())','iiiiiissii',[$programaSedeId,$programaId,$sedeId,$jornadaId,$modalidad['programaModalidadId'],$modalidadId,$desde,$hasta,$usuario['id'],$usuario['id']])['insertId'];
    } else {
        $jornadaIdOperacion=(int)$jornada['id'];
        $nutricional=null;
    }

    $operacion=programasFila('SELECT id,programaModalidadGrupoId,programaModalidadId,programaId,sedeId,jornadaId,modalidadId,grupoBeneficiarioId,gradoMinimo,gradoMaximo,vigenciaDesde,vigenciaHasta FROM PlaneacionProgramaSedeJornadaModalidadGrupos WHERE programaSedeJornadaModalidadId=? AND grupoBeneficiarioId=? AND estado=1 AND vigente=1 LIMIT 1 FOR UPDATE','ii',[$jornadaIdOperacion,$grupoId]);
    if($operacionSolicitada!==null && (!$operacion || (int)$operacion['id']!==$operacionSolicitada)) programasFallar('La asociacion operativa no pertenece al contexto recibido',409,'asociacion_operativa_invalida');
    if($operacion) {
        $nutricionalVigencia=psmgNutricionalVigencia((int)$operacion['programaModalidadGrupoId']);
        psmgValidarVigencia($programa,$desde,$hasta,$nutricionalVigencia);
        psmgValidarVigencia($programa,$desde,$hasta,['vigenciaDesde'=>$operacion['vigenciaDesde'],'vigenciaHasta'=>$operacion['vigenciaHasta']]);
        if((int)$operacion['programaModalidadId']!==(int)$modalidad['programaModalidadId'] || (int)$operacion['programaId']!==$programaId || (int)$operacion['sedeId']!==$sedeId || (int)$operacion['jornadaId']!==$jornadaId || (int)$operacion['modalidadId']!==$modalidadId || (int)$operacion['grupoBeneficiarioId']!==$grupoId) programasFallar('La asociacion operativa no corresponde al contexto recibido',409,'asociacion_operativa_invalida');
        if($grados['presente'] && $gradosEsperados['presente'] && (($operacion['gradoMinimo']===null?null:(int)$operacion['gradoMinimo'])!==$gradosEsperados['gradoMinimo'] || ($operacion['gradoMaximo']===null?null:(int)$operacion['gradoMaximo'])!==$gradosEsperados['gradoMaximo'])) programasFallar('Los grados fueron modificados por otro usuario; recarga la informacion',409,'conflicto_concurrencia_grados');
    }
    if(!$operacion) {
        if($nutricional===null) $nutricional=psmgContextoTecnico($programa,$modalidad,$grupo,$usuario['id']);
        psmgValidarVigencia($programa,$desde,$hasta,psmgNutricionalVigencia($nutricional));
        $operacionId=programasEjecutar('INSERT INTO PlaneacionProgramaSedeJornadaModalidadGrupos(programaSedeJornadaModalidadId,programaSedeId,programaModalidadGrupoId,programaModalidadId,programaId,sedeId,jornadaId,modalidadId,grupoBeneficiarioId,gradoMinimo,gradoMaximo,vigenciaDesde,vigenciaHasta,estado,vigente,configuradoAt,cerradoAt,createdBy,updatedBy,createdAt,updatedAt) VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,1,1,NOW(),NULL,?,?,NOW(),NOW())','iiiiiiiiiiissii',[$jornadaIdOperacion,$programaSedeId,$nutricional,$modalidad['programaModalidadId'],$programaId,$sedeId,$jornadaId,$modalidadId,$grupoId,$grados['gradoMinimo'],$grados['gradoMaximo'],$desde,$hasta,$usuario['id'],$usuario['id']])['insertId'];
        $operacion=programasFila('SELECT id,programaModalidadGrupoId,gradoMinimo,gradoMaximo FROM PlaneacionProgramaSedeJornadaModalidadGrupos WHERE id=? FOR UPDATE','i',[$operacionId]);
    } else {
        $operacionId=(int)$operacion['id'];
        if($grados['presente'] && (($operacion['gradoMinimo']===null?null:(int)$operacion['gradoMinimo'])!==$grados['gradoMinimo'] || ($operacion['gradoMaximo']===null?null:(int)$operacion['gradoMaximo'])!==$grados['gradoMaximo'])) programasEjecutar('UPDATE PlaneacionProgramaSedeJornadaModalidadGrupos SET gradoMinimo=?,gradoMaximo=?,updatedBy=?,updatedAt=NOW() WHERE id=?','iiii',[$grados['gradoMinimo'],$grados['gradoMaximo'],$usuario['id'],$operacionId]);
    }

    $contexto=coberturasOperacion($programaId,$sedeId,$jornadaId,$modalidadId,$grupoId,$jornadaIdOperacion,$operacionId,true);
    $cobertura=$cantidadPresente?coberturasGuardarOperacion($contexto,$cantidad,$version,$motivo,$usuario['id'],'INTEGRADO'):null;
    if(!$cantidadPresente) { $actualCobertura=coberturasActualCoherente($contexto,true); if($actualCobertura) $cobertura=['id'=>(int)$actualCobertura['id'],'version'=>(int)$actualCobertura['version'],'estado'=>'SIN_CAMBIOS']; }
    $final=programasFila('SELECT gradoMinimo,gradoMaximo FROM PlaneacionProgramaSedeJornadaModalidadGrupos WHERE id=? FOR UPDATE','i',[$operacionId]);
    $contexto['gradoMinimo']=$final['gradoMinimo']===null?null:(int)$final['gradoMinimo']; $contexto['gradoMaximo']=$final['gradoMaximo']===null?null:(int)$final['gradoMaximo'];
    if(!$conexion->commit()) programasFallar('No fue posible confirmar la transaccion',500,'transaccion_no_confirmada');
    programasResponder('si','Configuracion operativa guardada correctamente',['operacion'=>$contexto,'cobertura'=>$cobertura]);
} catch(Throwable $error) {
    programasManejarError($error,'No fue posible guardar la configuracion operativa');
}
?>
