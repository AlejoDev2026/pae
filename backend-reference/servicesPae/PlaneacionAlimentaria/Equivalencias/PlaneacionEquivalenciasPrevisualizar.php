<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionEquivalenciasHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $id=eqId(programasParametro('idEquivalencia',''),'equivalencia'); $cantidad=eqDecimal(programasParametro('cantidadIngrediente',null),'cantidad de ingrediente');
    if(!function_exists('bcmul')||!function_exists('bcdiv'))programasFallar('El servidor no dispone de aritmética decimal compatible para la previsualización',422,'aritmetica_decimal_no_disponible');
    $f=programasFila('SELECT e.*,iu.factorBase fi,p.cantidadContenido,pu.factorBase fp FROM PlaneacionIngredientesEquivalencias e INNER JOIN PlaneacionIngredientes i ON i.id=e.ingredienteId INNER JOIN PlaneacionUnidadesMedida iu ON iu.id=i.unidadBaseId INNER JOIN PlaneacionPresentaciones p ON p.id=e.presentacionId INNER JOIN PlaneacionUnidadesMedida pu ON pu.id=p.unidadMedidaId WHERE e.id=? LIMIT 1','i',[$id]);
    if(!$f)programasFallar('La equivalencia no existe',404,'equivalencia_no_encontrada'); if((int)$f['cancelada']===1||(int)$f['estado']!==1)programasFallar('La equivalencia no se encuentra operable',409,'equivalencia_no_operable');
    $escala=18; $qbase=bcmul($cantidad,(string)$f['fi'],$escala);
    if($f['factorEspecialBase']!==null){$salida=bcdiv($qbase,(string)$f['factorEspecialBase'],$escala);$metodo='FACTOR_ESPECIAL';$cbase=null;}else{$cbase=bcmul((string)$f['cantidadContenido'],(string)$f['fp'],$escala);$salida=bcmul(bcdiv($qbase,$cbase,$escala),(string)$f['cantidadSalidaPorPresentacion'],$escala);$metodo='ESTANDAR';}
    programasResponder('si','Previsualización calculada correctamente',['metodoConversion'=>$metodo,'cantidadIngrediente'=>$cantidad,'cantidadBaseIngrediente'=>$qbase,'cantidadBasePresentacion'=>$cbase,'cantidadSalida'=>$salida,'precision'=>18,'aproximada'=>true]);
}catch(Throwable$x){programasManejarError($x,'No fue posible previsualizar la conversión');}
?>
