<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramaModalidadPreparacionesHelper.php';
try{
    programasValidarMetodo('POST');$usuario=programasUsuarioAutenticado();$entrada=programasEntrada();$programaId=pmpId($entrada['programaId']??'','programa');$modalidadId=pmpId($entrada['modalidadId']??'','modalidad');$preparacionId=pmpId($entrada['preparacionId']??'','preparación');
    global$conexion;$conexion->begin_transaction();$vinculo=pmpVinculo($programaId,$modalidadId,$preparacionId,true);
    if(programasFila('SELECT id FROM PlaneacionProgramaGramajes WHERE programaId=? AND modalidadId=? AND preparacionId=? LIMIT 1 FOR UPDATE','iii',[$programaId,$modalidadId,$preparacionId]))programasFallar('No es posible desvincular la preparación porque tiene gramajes registrados',409,'preparacion_con_gramajes');
    if(programasFila('SELECT mp.id FROM PlaneacionProgramaMenusPreparaciones mp INNER JOIN PlaneacionProgramaMenus m ON m.id=mp.menuId WHERE mp.preparacionId=? AND mp.estado=1 AND mp.vigente=1 AND m.programaModalidadId=? AND m.estado=1 LIMIT 1 FOR UPDATE','ii',[$preparacionId,$vinculo['programaModalidadId']]))programasFallar('No es posible desvincular la preparación porque está utilizada por un menú activo',409,'preparacion_en_menu_activo');
    programasEjecutar('UPDATE PlaneacionProgramaModalidadPreparaciones SET estado=0,vigente=NULL,desvinculadoAt=NOW(),updatedBy=?,updatedAt=NOW() WHERE id=? AND estado=1 AND vigente=1','ii',[$usuario['id'],$vinculo['id']]);$fecha=programasFila('SELECT desvinculadoAt FROM PlaneacionProgramaModalidadPreparaciones WHERE id=?','i',[$vinculo['id']]);$conexion->commit();programasResponder('si','Preparación desvinculada correctamente',['programaId'=>$programaId,'modalidadId'=>$modalidadId,'preparacionId'=>$preparacionId,'vinculoId'=>$vinculo['id'],'estado'=>0,'vigente'=>null,'desvinculadoAt'=>$fecha['desvinculadoAt']??null]);
}catch(Throwable$e){programasManejarError($e,'No fue posible desvincular la preparación');}
?>
