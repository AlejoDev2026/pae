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
    $jornadaModalidadId=psmgId($entrada['programaSedeJornadaModalidadId']??'','asociacion jornada-modalidad');
    $operacionId=psmgId($entrada['programaSedeJornadaModalidadGrupoId']??'','asociacion operativa');
    $jornadaId=psmgId($entrada['jornadaId']??'','jornada');
    $modalidadId=psmgId($entrada['modalidadId']??'','modalidad');
    $grupoId=psmgId($entrada['grupoBeneficiarioId']??'','grupo');
    if(!array_key_exists('versionEsperada',$entrada)) programasFallar('Debes indicar la versión esperada de cobertura o null si no existe',422,'version_esperada_requerida');
    $versionEsperada=$entrada['versionEsperada'];
    if($versionEsperada!==null) {
        if(is_bool($versionEsperada) || !is_int($versionEsperada) && !is_string($versionEsperada) || !preg_match('/^[1-9][0-9]*$/',(string)$versionEsperada) || strlen((string)$versionEsperada)>10 || (strlen((string)$versionEsperada)===10 && strcmp((string)$versionEsperada,'4294967295')>0)) programasFallar('La versión esperada no es válida',422,'version_invalida');
        $versionEsperada=(int)$versionEsperada;
    }
    $motivo=coberturasMotivo($entrada['motivo']??null);

    global $conexion;
    if(!$conexion->begin_transaction()) programasFallar('No fue posible iniciar la transacción',500,'transaccion_no_iniciada');
    $programa=psmgPrograma($programaId,true);
    $sede=psmgSede($programaId,$sedeId,true);
    if($programaSedeId!==$sede['programaSedeId']) programasFallar('El vínculo de sede ya no es el vigente para el programa',409,'vinculo_sede_desactualizado');

    $jornada=programasFila('SELECT id,programaSedeId,programaId,sedeId,jornadaId,modalidadId,estado,vigente FROM PlaneacionProgramaSedesJornadasModalidades WHERE id=? AND programaSedeId=? AND programaId=? AND sedeId=? AND jornadaId=? AND modalidadId=? AND estado=1 AND vigente=1 FOR UPDATE','iiiiii',[$jornadaModalidadId,$programaSedeId,$programaId,$sedeId,$jornadaId,$modalidadId]);
    if(!$jornada) {
        $existente=programasFila('SELECT id,estado,vigente FROM PlaneacionProgramaSedesJornadasModalidades WHERE id=? LIMIT 1 FOR UPDATE','i',[$jornadaModalidadId]);
        if($existente && (!(int)$existente['estado'] || $existente['vigente']===null)) programasFallar('La configuración ya fue inactivada',409,'configuracion_previamente_inactivada');
        programasFallar('La asociación jornada-modalidad no corresponde al contexto recibido',409,'asociacion_operativa_invalida');
    }
    $operacion=programasFila('SELECT * FROM PlaneacionProgramaSedeJornadaModalidadGrupos WHERE id=? AND programaSedeJornadaModalidadId=? AND programaSedeId=? AND programaId=? AND sedeId=? AND jornadaId=? AND modalidadId=? AND grupoBeneficiarioId=? AND estado=1 AND vigente=1 FOR UPDATE','iiiiiiii',[$operacionId,$jornadaModalidadId,$programaSedeId,$programaId,$sedeId,$jornadaId,$modalidadId,$grupoId]);
    if(!$operacion) {
        $existente=programasFila('SELECT id,estado,vigente FROM PlaneacionProgramaSedeJornadaModalidadGrupos WHERE id=? LIMIT 1 FOR UPDATE','i',[$operacionId]);
        if($existente && (!(int)$existente['estado'] || $existente['vigente']===null)) programasFallar('La configuración ya fue inactivada',409,'configuracion_previamente_inactivada');
        programasFallar('La asociación operativa no corresponde al contexto recibido',409,'asociacion_operativa_invalida');
    }
    $contexto=coberturasOperacion($programaId,$sedeId,$jornadaId,$modalidadId,$grupoId,$jornadaModalidadId,$operacionId,true);
    $cierreAt=(string)(programasFila('SELECT NOW() AS cierreAt')['cierreAt'] ?? '');
    if($cierreAt==='') programasFallar('No fue posible establecer la marca de cierre',500,'cierre_no_disponible');
    $cobertura=coberturasActualCoherente($contexto,true);
    if(!$cobertura && $versionEsperada!==null) programasFallar('La cobertura ya no existe; recarga la información',409,'conflicto_concurrencia');
    if($cobertura && ($versionEsperada===null || $versionEsperada!==(int)$cobertura['version'])) programasFallar('La cobertura fue modificada por otro usuario; recarga la información',409,'conflicto_concurrencia');
    if($cobertura) {
        $resultado=programasEjecutar('UPDATE PlaneacionCoberturas SET estado=0,vigente=NULL,cerradoAt=?,cerradoBy=?,motivoCierre=?,updatedBy=?,updatedAt=NOW() WHERE id=? AND estado=1 AND vigente=1 AND version=?','sisiii',[$cierreAt,$usuario['id'],$motivo,$usuario['id'],(int)$cobertura['id'],(int)$cobertura['version']]);
        if($resultado['affectedRows']!==1) programasFallar('La cobertura fue modificada por otro usuario; recarga la información',409,'conflicto_concurrencia');
    }
    $resultado=programasEjecutar("UPDATE PlaneacionProgramaSedeJornadaModalidadGrupos SET estado=0,vigente=NULL,cerradoAt=?,tipoCierre='INACTIVACION',motivoCierre=?,updatedBy=?,updatedAt=NOW() WHERE id=? AND estado=1 AND vigente=1",'ssii',[$cierreAt,$motivo,$usuario['id'],$operacionId]);
    if($resultado['affectedRows']!==1) programasFallar('La configuración ya fue inactivada por otro usuario; recarga la información',409,'configuracion_previamente_inactivada');
    $restantes=programasFila('SELECT COUNT(*) total FROM PlaneacionProgramaSedeJornadaModalidadGrupos WHERE programaSedeJornadaModalidadId=? AND estado=1 AND vigente=1 FOR UPDATE','i',[$jornadaModalidadId]);
    $gruposRestantes=(int)$restantes['total'];
    $jornadaInactivada=false;
    if($gruposRestantes===0) {
        $resultado=programasEjecutar('UPDATE PlaneacionProgramaSedesJornadasModalidades SET estado=0,vigente=NULL,cerradoAt=NOW(),updatedBy=?,updatedAt=NOW() WHERE id=? AND estado=1 AND vigente=1','ii',[$usuario['id'],$jornadaModalidadId]);
        if($resultado['affectedRows']!==1) programasFallar('La jornada fue modificada por otro usuario; recarga la información',409,'conflicto_concurrencia');
        $jornadaInactivada=true;
    }
    if(!$conexion->commit()) programasFallar('No fue posible confirmar la transacción',500,'transaccion_no_confirmada');
    programasResponder('si','Configuración alimentaria inactivada correctamente.',[
        'programaId'=>$programaId,'sedeId'=>$sedeId,'programaSedeJornadaModalidadGrupoId'=>$operacionId,
        'grupoInactivado'=>true,'jornadaInactivada'=>$jornadaInactivada,'coberturaInactivada'=>$cobertura!==null,
        'cantidadRetirada'=>$cobertura===null?null:(int)$cobertura['cantidad'],'gruposActivosRestantes'=>$gruposRestantes
    ]);
} catch(Throwable $error) {
    programasManejarError($error,'No fue posible inactivar la configuración alimentaria');
}
?>
