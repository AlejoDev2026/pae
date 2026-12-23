<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionGramajesHelper.php';
try {
    programasValidarMetodo('POST');
    $usuario=programasUsuarioAutenticado(); $entrada=programasEntrada();
    $programaId=gramajesId($entrada['programaId']??'', 'programa');
    $modalidadId=gramajesId($entrada['modalidadId']??'', 'modalidad');
    $preparacionId=gramajesId($entrada['preparacionId']??'', 'preparacion');
    if (!isset($entrada['gramajes']) || !is_array($entrada['gramajes'])) programasFallar('La lista de gramajes es obligatoria',422,'gramajes_invalidos');
    $items=[];
    foreach ($entrada['gramajes'] as $indice=>$item) {
        if (!is_array($item) || !array_key_exists('cantidadBrutaPorBeneficiario',$item)) programasFallar('Cada gramaje debe incluir su cantidad',422,'gramajes_invalidos');
        $productoId=gramajesId($item['productoId']??'', 'producto',2147483647); $grupoId=gramajesId($item['grupoBeneficiarioId']??'', 'grupo beneficiario');
        $clave=$productoId.':'.$grupoId; if(isset($items[$clave])) programasFallar('No se permiten gramajes repetidos para el mismo producto y grupo',422,'gramaje_duplicado');
        $items[$clave]=['productoId'=>$productoId,'grupoId'=>$grupoId,'cantidad'=>gramajesCantidad($item['cantidadBrutaPorBeneficiario'])];
    }
    uasort($items,function($a,$b){return $a['productoId']===$b['productoId']?$a['grupoId']<=>$b['grupoId']:$a['productoId']<=>$b['productoId'];});
    global $conexion; $conexion->begin_transaction();
    gramajesContexto($programaId,$modalidadId,true); gramajesVinculoPreparacion($programaId,$modalidadId,$preparacionId,true); $preparacion=gramajesPreparacion($preparacionId,true);
    if ((int)$preparacion['estado']!==1 && count($items)>0) programasFallar('No es posible configurar gramajes para una preparación inactiva',409,'preparacion_inactiva');
    $grupos=[]; foreach(gramajesGrupos($programaId,$modalidadId,true) as $grupo) $grupos[(int)$grupo['id']]=true;
    $miembros=programasConsultar('SELECT productoId FROM PlaneacionPreparacionesProductos WHERE preparacionId=? ORDER BY productoId FOR UPDATE','i',[$preparacionId]);
    $productosPreparacion=[]; foreach($miembros as $miembro) $productosPreparacion[(int)$miembro['productoId']]=true;
    $insertados=0; $actualizados=0; $sinCambios=0;
    foreach($items as $item) {
        if (!isset($grupos[$item['grupoId']])) programasFallar('El grupo beneficiario no está disponible para la modalidad seleccionada',409,'grupo_no_disponible');
        if (!isset($productosPreparacion[$item['productoId']])) programasFallar('El producto no pertenece a la preparación seleccionada',409,'producto_fuera_preparacion');
        $existente=programasFila('SELECT id,cantidadBrutaPorBeneficiario FROM PlaneacionProgramaGramajes WHERE programaId=? AND modalidadId=? AND grupoBeneficiarioId=? AND preparacionId=? AND productoId=? LIMIT 1','iiiii',[$programaId,$modalidadId,$item['grupoId'],$preparacionId,$item['productoId']]);
        $anterior=$existente===null?null:($existente['cantidadBrutaPorBeneficiario']===null?null:gramajesCantidad($existente['cantidadBrutaPorBeneficiario']));
        if ($existente && $anterior===$item['cantidad']) { $sinCambios++; continue; }
        if (!$existente && $item['cantidad']===null) { $sinCambios++; continue; }
        $producto=gramajesProducto($item['productoId'],true);
        if (!$producto['operativo']) programasFallar('No es posible modificar cantidades para un producto inactivo',409,'producto_no_operativo');
        if ($item['cantidad']!==null) {
            $unidad=gramajesUnidadProducto($item['productoId'],true);
            if (!$unidad) $unidad=gramajesAsignarSugeridaSiDisponible($item['productoId'],(int)$usuario['id']); if (!$unidad || (int)$unidad['estado']!==1) programasFallar('El producto debe tener una unidad global de gramaje activa',409,'unidad_global_requerida');
        }
        $existente=programasFila('SELECT id,cantidadBrutaPorBeneficiario FROM PlaneacionProgramaGramajes WHERE programaId=? AND modalidadId=? AND grupoBeneficiarioId=? AND preparacionId=? AND productoId=? LIMIT 1 FOR UPDATE','iiiii',[$programaId,$modalidadId,$item['grupoId'],$preparacionId,$item['productoId']]);
        $anterior=$existente===null?null:($existente['cantidadBrutaPorBeneficiario']===null?null:gramajesCantidad($existente['cantidadBrutaPorBeneficiario']));
        if ($existente && $anterior===$item['cantidad']) { $sinCambios++; continue; }
        if (!$existente) { programasEjecutar('INSERT INTO PlaneacionProgramaGramajes(programaId,modalidadId,grupoBeneficiarioId,preparacionId,productoId,cantidadBrutaPorBeneficiario,createdBy,updatedBy,createdAt,updatedAt) VALUES(?,?,?,?,?,?,?,?,NOW(),NOW())','iiiiisii',[$programaId,$modalidadId,$item['grupoId'],$preparacionId,$item['productoId'],$item['cantidad'],$usuario['id'],$usuario['id']]); $insertados++; }
        else { programasEjecutar('UPDATE PlaneacionProgramaGramajes SET cantidadBrutaPorBeneficiario=?,updatedBy=?,updatedAt=NOW() WHERE id=?','sii',[$item['cantidad'],$usuario['id'],(int)$existente['id']]); $actualizados++; }
    }
    $conexion->commit();
    programasResponder('si','Gramajes guardados correctamente',['programaId'=>$programaId,'modalidadId'=>$modalidadId,'preparacionId'=>$preparacionId,'insertados'=>$insertados,'actualizados'=>$actualizados,'sinCambios'=>$sinCambios]);
} catch(Throwable $e) { programasManejarError($e,'No fue posible guardar los gramajes'); }
?>
