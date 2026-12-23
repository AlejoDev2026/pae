<?php
declare(strict_types=1);
require_once __DIR__.'/PlaneacionCalendarioHelper.php';
try {
    programasValidarMetodo('POST');
    $usuario=programasUsuarioAutenticado(); $entrada=programasEntrada();
    $programaId=calId($entrada['programaId']??'','programa'); $modalidadId=calId($entrada['modalidadId']??'','modalidad');
    $menuModalidadId=calId($entrada['menuModalidadId']??'','asociación menú-modalidad'); $fecha=calFecha($entrada['fecha']??'');
    $esperada=programasTexto($entrada['programacionIdEsperada']??''); $esperada=$esperada===''?null:calId($esperada,'programación esperada');
    $operacion=strtoupper(programasTexto($entrada['operacion']??''));
    if(!in_array($operacion,['AGREGAR','REEMPLAZAR'],true))programasFallar('Indica explícitamente la operación AGREGAR o REEMPLAZAR',422,'operacion_requerida');
    $motivo=calMotivo($entrada['motivo']??'',$operacion==='REEMPLAZAR'); global $conexion;
    if(!$conexion->begin_transaction())programasFallar('No fue posible iniciar la transacción',500,'transaccion_no_iniciada');
    $programa=calPrograma($programaId,true); calFechaPrograma($programa,$fecha); $modalidad=calModalidad($programaId,$modalidadId,true); $asociacion=calMenuModalidad($programaId,$menuModalidadId,true);
    if((int)$asociacion['modalidadId']!==$modalidadId||(int)$asociacion['programaModalidadId']!==(int)$modalidad['programaModalidadId'])programasFallar('La asociación no corresponde a la modalidad seleccionada',409,'contexto_invalido');
    if(!calEstado($asociacion,$fecha)['disponibleProgramacion'])programasFallar('El menú no está disponible operativamente para la fecha indicada',409,'menu_no_disponible');
    $duplicado=calVigenteMenu($programaId,$modalidadId,$fecha,(int)$asociacion['menuId'],true);
    if($operacion==='AGREGAR') {
        if($esperada!==null)programasFallar('Agregar no admite programación esperada',422,'operacion_invalida');
        if($duplicado)programasFallar('Este menú ya está programado para la fecha seleccionada',409,'menu_duplicado');
        $origen=null;
    } else {
        if($esperada===null)programasFallar('Selecciona la programación que deseas reemplazar',422,'programacion_requerida');
        $actual=calProgramacion($programaId,$esperada,true);
        if((int)$actual['modalidadId']!==$modalidadId||$actual['fecha']!==$fecha||(int)$actual['estado']!==1||(int)$actual['vigente']!==1)programasFallar('La programación seleccionada cambió; actualiza el calendario',409,'conflicto_programacion');
        if($duplicado&&(int)$duplicado['id']!==$esperada)programasFallar('Este menú ya está programado para la fecha seleccionada',409,'menu_duplicado');
        if((int)$actual['menuId']===(int)$asociacion['menuId']){$conexion->commit();programasResponder('si','La programación ya corresponde al menú seleccionado',['programacionId'=>$esperada,'sinCambios'=>true]);}
        calRetirar($actual,(int)$usuario['id'],$motivo); $origen=$esperada;
    }
    $programacionId=calCrear($asociacion,$fecha,(int)$usuario['id'],$origen);
    if(!$conexion->commit())programasFallar('No fue posible confirmar la transacción',500,'transaccion_no_confirmada');
    programasResponder('si','Programación guardada correctamente',['programacionId'=>$programacionId,'operacion'=>$operacion,'reemplazo'=>$origen!==null],[],201);
}catch(Throwable $e){calError($e,'No fue posible guardar la programación');}
?>
