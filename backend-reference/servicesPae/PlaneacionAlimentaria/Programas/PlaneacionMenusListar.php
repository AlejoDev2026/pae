<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionMenusCiclosHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $programaId=pmcId(programasParametro('programaId',''),'programa'); pmcProgramaOperable($programaId);
    $modalidadTexto=programasTexto(programasParametro('modalidadId','')); $modalidadId=$modalidadTexto===''?0:pmcId($modalidadTexto,'modalidad');
    $estadoTexto=programasTexto(programasParametro('estado','')); if($estadoTexto!==''&&!in_array($estadoTexto,['0','1'],true))programasFallar('El estado no es válido',422,'estado_invalido');
    $pagina=max(1,(int)programasParametro('pagina',1)); $limite=min(100,max(1,(int)programasParametro('limite',50))); $q=programasTexto(programasParametro('q',''));
    $where=['m.programaId=?'];$tipos='i';$valores=[$programaId];
    if($modalidadId){$where[]='EXISTS(SELECT 1 FROM PlaneacionProgramaMenusModalidades fm WHERE fm.menuId=m.id AND fm.modalidadId=? AND fm.estado=1 AND fm.vigente=1)';$tipos.='i';$valores[]=$modalidadId;}
    if($estadoTexto!==''){$where[]='m.estado=?';$tipos.='i';$valores[]=(int)$estadoTexto;}
    if($q!==''){$where[]='(m.codigo LIKE ? OR m.nombre LIKE ? OR m.descripcion LIKE ?)';$tipos.='sss';$like='%'.$q.'%';array_push($valores,$like,$like,$like);}
    $whereSql=' WHERE '.implode(' AND ',$where);$total=(int)(programasFila('SELECT COUNT(*) total FROM PlaneacionProgramaMenus m'.$whereSql,$tipos,$valores)['total']??0);
    $filas=programasConsultar('SELECT m.id,m.codigo,m.nombre,m.descripcion,m.estado,m.createdBy,m.updatedBy,m.createdAt,m.updatedAt FROM PlaneacionProgramaMenus m'.$whereSql.' ORDER BY m.nombre,m.id LIMIT ? OFFSET ?',$tipos.'ii',array_merge($valores,[$limite,($pagina-1)*$limite]));
    foreach($filas as&$fila){$fila['id']=(int)$fila['id'];$fila['estado']=(int)$fila['estado'];$fila['createdBy']=$fila['createdBy']===null?null:(int)$fila['createdBy'];$fila['updatedBy']=$fila['updatedBy']===null?null:(int)$fila['updatedBy'];$fila['modalidades']=pmcModalidadesMenu($fila['id'],true);$fila['cantidadModalidades']=count($fila['modalidades']);}
    programasResponder('si','Menús consultados correctamente',$filas,['total'=>$total,'pagina'=>$pagina,'limite'=>$limite,'totalPaginas'=>max(1,(int)ceil($total/$limite))]);
} catch(Throwable $e) { programasManejarError($e,'No fue posible consultar los menús'); }
?>
