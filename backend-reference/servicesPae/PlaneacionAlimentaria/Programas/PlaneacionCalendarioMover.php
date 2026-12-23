<?php
declare(strict_types=1);
require_once __DIR__.'/PlaneacionCalendarioHelper.php';
try {
    programasValidarMetodo('POST'); $usuario=programasUsuarioAutenticado(); $entrada=programasEntrada();
    if(array_key_exists('programacionDestinoIdEsperada',$entrada))programasFallar('El traslado no reemplaza programaciones destino; elimina programacionDestinoIdEsperada del contrato',422,'contrato_anterior_no_admitido');
    $programaId=calId($entrada['programaId']??'','programa'); $programacionId=calId($entrada['programacionId']??'','programación'); $fecha=calFecha($entrada['fechaDestino']??'','fecha destino'); $motivo=calMotivo($entrada['motivo']??'',true);
    global $conexion; if(!$conexion->begin_transaction())programasFallar('No fue posible iniciar la transacción',500,'transaccion_no_iniciada');
    $programa=calPrograma($programaId,true); calFechaPrograma($programa,$fecha); $origen=calProgramacion($programaId,$programacionId,true);
    if((int)$origen['estado']!==1||(int)$origen['vigente']!==1)programasFallar('La programación de origen ya no está vigente',409,'programacion_no_vigente');
    if($origen['fecha']===$fecha){$conexion->commit();programasResponder('si','La programación ya está en la fecha indicada',['programacionId'=>$programacionId,'sinCambios'=>true]);}
    $asociacion=calMenuModalidad($programaId,(int)$origen['menuModalidadId'],true);
    if(!calEstado($asociacion,$fecha)['disponibleProgramacion'])programasFallar('El menú no está disponible operativamente para la fecha destino',409,'menu_no_disponible');
    if(calVigenteMenu($programaId,(int)$origen['modalidadId'],$fecha,(int)$origen['menuId'],true))programasFallar('Este menú ya está programado para la fecha destino',409,'menu_duplicado');
    calRetirar($origen,(int)$usuario['id'],$motivo); $nuevoId=calCrear($asociacion,$fecha,(int)$usuario['id'],(int)$origen['id']);
    if(!$conexion->commit())programasFallar('No fue posible confirmar la transacción',500,'transaccion_no_confirmada');
    programasResponder('si','Programación trasladada correctamente',['programacionId'=>$nuevoId,'programacionOrigenId'=>(int)$origen['id']]);
}catch(Throwable $e){calError($e,'No fue posible trasladar la programación');}
?>
