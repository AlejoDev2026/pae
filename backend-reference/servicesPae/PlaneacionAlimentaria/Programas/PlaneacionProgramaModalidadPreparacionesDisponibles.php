<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramaModalidadPreparacionesHelper.php';
try{
    programasValidarMetodo('GET');programasUsuarioAutenticado();$programaId=pmpId(programasParametro('programaId',''),'programa');$modalidadId=pmpId(programasParametro('modalidadId',''),'modalidad');$contexto=pmpContexto($programaId,$modalidadId);$q=programasTexto(programasParametro('q',''));
    $sql='SELECT p.id,p.nombre,COUNT(pp.productoId) productosAsociados,v.id vinculoId FROM PlaneacionPreparaciones p LEFT JOIN PlaneacionPreparacionesProductos pp ON pp.preparacionId=p.id LEFT JOIN PlaneacionProgramaModalidadPreparaciones v ON v.preparacionId=p.id AND v.programaModalidadId=? AND v.programaId=? AND v.modalidadId=? AND v.estado=1 AND v.vigente=1 WHERE p.estado=1';$tipos='iii';$valores=[$contexto['programaModalidadId'],$programaId,$modalidadId];if($q!==''){$sql.=' AND p.nombre LIKE ?';$tipos.='s';$valores[]='%'.$q.'%';}$filas=programasConsultar($sql.' GROUP BY p.id,p.nombre,v.id ORDER BY p.nombre,p.id',$tipos,$valores);
    foreach($filas as &$fila)$fila=['id'=>(int)$fila['id'],'nombre'=>$fila['nombre'],'productosAsociados'=>(int)$fila['productosAsociados'],'vinculada'=>$fila['vinculoId']!==null,'vinculoId'=>$fila['vinculoId']===null?null:(int)$fila['vinculoId']];
    programasResponder('si','Preparaciones disponibles consultadas correctamente',['contexto'=>$contexto,'preparaciones'=>$filas]);
}catch(Throwable $e){programasManejarError($e,'No fue posible consultar las preparaciones disponibles');}
?>
