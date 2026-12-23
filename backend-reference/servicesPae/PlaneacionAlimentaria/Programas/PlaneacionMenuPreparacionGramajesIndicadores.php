<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionMenuGramajesHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $programaId=pmcId(programasParametro('programaId',''),'programa'); $menuId=pmcId(programasParametro('menuId',''),'menú');
    $menuPreparacionId=pmcId(programasParametro('menuPreparacionId',''),'asociación de preparación'); $menuModalidadId=pmcId(programasParametro('menuModalidadId',''),'asociación de modalidad'); $fecha=pmgFecha(programasParametro('fechaReferencia',''));
    $contexto=pmgContexto($programaId,$menuId,$menuPreparacionId,$menuModalidadId); $grupos=pmgGrupos($contexto,$fecha); $ingredientes=pmgIngredientes($menuPreparacionId,$menuId);
    $filas=programasConsultar('SELECT menuPreparacionProductoId,programaModalidadGrupoId,cantidadBrutaPorBeneficiario FROM PlaneacionProgramaMenusPreparacionesGramajes WHERE menuPreparacionId=? AND menuModalidadId=?','ii',array($menuPreparacionId,$menuModalidadId));
    $gramajes=array(); foreach($filas as $fila)$gramajes[$fila['menuPreparacionProductoId'].':'.$fila['programaModalidadGrupoId']]=$fila['cantidadBrutaPorBeneficiario'];
    $pendientes=0;$ceros=0;$positivos=0;$sinUnidad=0;$noDisponibles=0;
    foreach($ingredientes as $ingrediente){if(!$ingrediente['unidadGramajeValida'])$sinUnidad++;if(!$ingrediente['disponibleOperativamente'])$noDisponibles++;foreach($grupos as $grupo){$valor=isset($gramajes[$ingrediente['menuPreparacionProductoId'].':'.$grupo['id']])?$gramajes[$ingrediente['menuPreparacionProductoId'].':'.$grupo['id']]:null;if($valor===null)$pendientes++;elseif(pmgCantidad($valor)==='0')$ceros++;else$positivos++;}}
    $total=count($ingredientes)*count($grupos);
    programasResponder('si','Indicadores de gramajes consultados correctamente',array('menuPreparacionId'=>$menuPreparacionId,'menuModalidadId'=>$menuModalidadId,'fechaReferencia'=>$fecha,'ingredientesVigentes'=>count($ingredientes),'gruposAplicables'=>count($grupos),'combinacionesEsperadas'=>$total,'cantidadesPendientes'=>$pendientes,'cantidadesConfiguradasEnCero'=>$ceros,'cantidadesConfiguradasPositivas'=>$positivos,'ingredientesSinUnidadValida'=>$sinUnidad,'ingredientesNoDisponibles'=>$noDisponibles,'configuracionCompleta'=>$total>0&&$pendientes===0&&$sinUnidad===0&&$noDisponibles===0,'configuracionConfirmada'=>false));
} catch(Throwable $e) { pmcManejarError($e,'No fue posible consultar los indicadores de gramajes'); }
?>
