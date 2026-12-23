<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionPresentacionesHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $q=presentacionesTexto(programasParametro('q','')); $unidad=programasTexto(programasParametro('unidadMedidaId','')); $dimension=strtoupper(programasTexto(programasParametro('dimension',''))); $estado=programasTexto(programasParametro('estado',''));
    if ((array_key_exists('pagina',$_GET)&&programasTexto($_GET['pagina'])==='')||(array_key_exists('limite',$_GET)&&programasTexto($_GET['limite'])==='')) programasFallar('La página y el límite deben ser enteros positivos válidos',422,'paginacion_invalida');
    $pagina=presentacionesEntero(programasParametro('pagina',1),'página',1); $limite=min(100,presentacionesEntero(programasParametro('limite',50),'límite',50));
    if($unidad!=='')$unidad=presentacionesId($unidad,'unidad de medida'); if($dimension!==''&&!in_array($dimension,['MASA','VOLUMEN','CANTIDAD'],true))programasFallar('La dimensión no es válida',422,'dimension_invalida'); if($estado!==''&&!in_array($estado,['0','1'],true))programasFallar('El estado no es válido',422,'estado_invalido'); if($pagina>intdiv(PHP_INT_MAX,$limite)+1)programasFallar('La página supera el rango permitido',422,'pagina_fuera_de_rango');
    $where=[];$tipos='';$valores=[]; if($q!==''){$where[]='(p.codigo LIKE ? OR p.nombre LIKE ? OR p.nombreNormalizado LIKE ?)';$like='%'.$q.'%';$tipos.='sss';array_push($valores,$like,$like,$like);} if($unidad!==''){$where[]='p.unidadMedidaId=?';$tipos.='i';$valores[]=$unidad;} if($dimension!==''){$where[]='u.dimension=?';$tipos.='s';$valores[]=$dimension;} if($estado!==''){$where[]='p.estado=?';$tipos.='i';$valores[]=(int)$estado;} $whereSql=$where?' WHERE '.implode(' AND ',$where):'';
    $total=(int)(programasFila('SELECT COUNT(*) total FROM PlaneacionPresentaciones p INNER JOIN PlaneacionUnidadesMedida u ON u.id=p.unidadMedidaId'.$whereSql,$tipos,$valores)['total']??0); $v=$valores;$v[]=$limite;$v[]=($pagina-1)*$limite; $filas=programasConsultar(presentacionesSeleccion().$whereSql.' ORDER BY p.nombre ASC,p.id ASC LIMIT ? OFFSET ?',$tipos.'ii',$v); $data=array_map(static function (array $f): array { return presentacionesFormatear($f,presentacionesDependencias((int)$f['id'])); },$filas); programasResponder('si','Presentaciones consultadas correctamente',$data,['total'=>$total,'pagina'=>$pagina,'limite'=>$limite,'totalPaginas'=>max(1,(int)ceil($total/$limite))]);
}catch(Throwable $e){programasManejarError($e,'No fue posible consultar las presentaciones');}
?>
