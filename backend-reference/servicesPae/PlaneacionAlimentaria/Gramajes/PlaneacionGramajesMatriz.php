<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionGramajesHelper.php';
try {
    programasValidarMetodo('GET');
    programasUsuarioAutenticado();
    $programaId = gramajesId(programasParametro('programaId', ''), 'programa');
    $modalidadId = gramajesId(programasParametro('modalidadId', ''), 'modalidad');
    $preparacionId = gramajesId(programasParametro('preparacionId', ''), 'preparacion');
    $contexto = gramajesContexto($programaId, $modalidadId);
    gramajesVinculoPreparacion($programaId, $modalidadId, $preparacionId);
    $preparacion = gramajesPreparacion($preparacionId);
    $grupos = gramajesGrupos($programaId, $modalidadId);
    $productos = programasConsultar('SELECT pp.productoId,p.codigo,p.descripcion,p.estado AS productoEstado,g.estado AS grupoEstado,c.id AS categoriaId,e.codigo AS estadoCategoria,e.estado AS estadoCategoriaActivo,u.unidadMedidaId,um.codigo AS unidadCodigo,um.nombre AS unidadNombre,um.simbolo AS unidadSimbolo,um.dimension AS unidadDimension,um.estado AS unidadEstado,eb.presentacion AS embalajePresentacion,eb.embalaje AS embalajeNombre,pic.unidadBaseInventario FROM PlaneacionPreparacionesProductos pp INNER JOIN ProductosCatalogo p ON p.id=pp.productoId LEFT JOIN GruposProducto g ON g.id=p.idGrupo LEFT JOIN CategoriasProducto c ON c.id=g.idCategoria LEFT JOIN Estados e ON e.id=c.idEstado LEFT JOIN PlaneacionProductosUnidadesGramaje u ON u.productoId=pp.productoId LEFT JOIN PlaneacionUnidadesMedida um ON um.id=u.unidadMedidaId LEFT JOIN EmbalajeCatalogo eb ON eb.id=p.idEmbalaje LEFT JOIN ProductosInventarioConfig pic ON pic.idProducto=p.id AND pic.estado=1 WHERE pp.preparacionId=? ORDER BY p.descripcion,p.id', 'i', [$preparacionId]);
    $registros = programasConsultar('SELECT productoId,grupoBeneficiarioId,cantidadBrutaPorBeneficiario FROM PlaneacionProgramaGramajes WHERE programaId=? AND modalidadId=? AND preparacionId=?', 'iii', [$programaId,$modalidadId,$preparacionId]);
    $bloqueosUnidad = programasConsultar('SELECT DISTINCT productoId FROM PlaneacionProgramaGramajes WHERE productoId IN (SELECT productoId FROM PlaneacionPreparacionesProductos WHERE preparacionId=?)', 'i', [$preparacionId]);
    $productosBloqueados=[]; foreach($bloqueosUnidad as $bloqueo)$productosBloqueados[(int)$bloqueo['productoId']]=true;
    $composicionBloqueada = programasFila('SELECT id FROM PlaneacionProgramaGramajes WHERE preparacionId=? LIMIT 1', 'i', [$preparacionId]) !== null;
    $pendientes=0; $configuradas=0; $enCero=0;
    $mapa = [];
    foreach ($registros as $registro) $mapa[$registro['productoId'] . ':' . $registro['grupoBeneficiarioId']] = $registro['cantidadBrutaPorBeneficiario'];
    foreach ($productos as &$producto) {
        $operativo = (int)$producto['productoEstado']===1 && (int)$producto['grupoEstado']===1 && $producto['categoriaId']!==null && (int)$producto['estadoCategoriaActivo']===1 && mb_strtoupper((string)$producto['estadoCategoria'],'UTF-8')==='ACTIVO';
        $celdas=[];
        foreach ($grupos as $grupo) {
            $clave=$producto['productoId'].':'.$grupo['id'];
            $existe=array_key_exists($clave,$mapa); $cantidad=$existe?$mapa[$clave]:null;
            $estado=!$existe?'NUNCA_CONFIGURADO':($cantidad===null?'LIMPIADO_EXPLICITAMENTE':(preg_match('/^0(?:\\.0+)?$/',(string)$cantidad)?'CERO_CONFIGURADO':'CONFIGURADO'));
            if($estado==='CONFIGURADO')$configuradas++; elseif($estado==='CERO_CONFIGURADO')$enCero++; else $pendientes++;
            $celdas[]=['grupoBeneficiarioId'=>(int)$grupo['id'],'cantidadBrutaPorBeneficiario'=>gramajesValorRespuesta($cantidad),'estado'=>$estado];
        }
        $unidadActiva=$producto['unidadEstado']!==null&&(int)$producto['unidadEstado']===1;
        $sugerencia=gramajesSugerenciaUnidad($producto['embalajePresentacion'],$producto['embalajeNombre'],$producto['unidadBaseInventario']);
        $unidadSugerida=$sugerencia['sugerida']===null?null:programasFila('SELECT id,codigo,nombre,simbolo,dimension FROM PlaneacionUnidadesMedida WHERE codigo=? AND estado=1 LIMIT 1','s',[$sugerencia['sugerida']]);
        if ($producto['unidadMedidaId']===null && $unidadSugerida!==null) { $producto['unidadMedidaId']=$unidadSugerida['id']; $producto['unidadCodigo']=$unidadSugerida['codigo']; $producto['unidadNombre']=$unidadSugerida['nombre']; $producto['unidadSimbolo']=$unidadSugerida['simbolo']; $producto['unidadDimension']=$unidadSugerida['dimension']; $producto['unidadEstado']=1; }
        $unidadActiva=$producto['unidadEstado']!==null&&(int)$producto['unidadEstado']===1;
        $producto=['productoId'=>(int)$producto['productoId'],'codigo'=>$producto['codigo'],'nombre'=>$producto['descripcion'],'operativo'=>$operativo,'puedeEditar'=>$operativo&&$unidadActiva,'unidad'=>['configurada'=>$producto['unidadMedidaId']!==null,'id'=>$producto['unidadMedidaId']===null?null:(int)$producto['unidadMedidaId'],'codigo'=>$producto['unidadCodigo'],'nombre'=>$producto['unidadNombre'],'simbolo'=>$producto['unidadSimbolo'],'dimension'=>$producto['unidadDimension'],'activa'=>$producto['unidadEstado']===null?null:$unidadActiva,'bloqueadaPorGramajes'=>isset($productosBloqueados[(int)$producto['productoId']]),'sugerencia'=>['presentacionComercial'=>$producto['embalajePresentacion'],'embalajeComercial'=>$producto['embalajeNombre'],'unidadInventario'=>$producto['unidadBaseInventario'],'dimensionComercial'=>$sugerencia['dimensionComercial'],'dimensionInventario'=>$sugerencia['dimensionInventario'],'conflicto'=>$sugerencia['conflicto'],'origen'=>$sugerencia['origen'],'unidad'=>$unidadSugerida===null?null:['id'=>(int)$unidadSugerida['id'],'codigo'=>$unidadSugerida['codigo'],'nombre'=>$unidadSugerida['nombre'],'simbolo'=>$unidadSugerida['simbolo'],'dimension'=>$unidadSugerida['dimension']]]],'gramajes'=>$celdas];
    }
    foreach ($grupos as &$grupo) $grupo=['id'=>(int)$grupo['id'],'nombre'=>$grupo['nombre']];
    $hayGrupos=count($grupos)>0;$hayProductos=count($productos)>0;$puedeEditar=(int)$preparacion['estado']===1&&$hayGrupos&&$hayProductos;
    programasResponder('si','Matriz de gramajes consultada correctamente',['contexto'=>['programaId'=>$programaId,'modalidadId'=>$modalidadId,'programa'=>$contexto['programaNombre'],'modalidad'=>$contexto['modalidadNombre'],'preparacionId'=>$preparacionId,'preparacion'=>$preparacion['nombre'],'preparacionActiva'=>(int)$preparacion['estado']===1,'composicionBloqueadaPorGramajes'=>$composicionBloqueada,'puedeEditar'=>$puedeEditar],'gruposBeneficiarios'=>$grupos,'productos'=>$productos,'resumen'=>['cantidadesPendientes'=>$pendientes,'cantidadesConfiguradas'=>$configuradas,'cantidadesConfiguradasEnCero'=>$enCero,'configuracionCompleta'=>$hayGrupos&&$hayProductos&&$pendientes===0]]);
} catch (Throwable $e) { programasManejarError($e,'No fue posible consultar la matriz de gramajes'); }
?>
