<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionCoberturasHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $programaId=coberturasId(programasParametro('programaId',''),'programa'); $sedeId=coberturasId(programasParametro('sedeId',''),'sede'); coberturasProgramaOperativo($programaId); coberturasSedePrograma($programaId,$sedeId);
    $modalidadTexto=programasTexto(programasParametro('modalidadId','')); $grupoTexto=programasTexto(programasParametro('grupoBeneficiarioId','')); $jornadaTexto=programasTexto(programasParametro('jornadaId','')); [$pagina,$limite,$offset]=coberturasPaginacion();
    $where=['h.programaId=?','h.sedeId=?']; $tipos='ii'; $valores=[$programaId,$sedeId];
    if ($modalidadTexto!=='') { $where[]='h.modalidadId=?';$tipos.='i';$valores[]=coberturasId($modalidadTexto,'modalidad'); }
    if ($grupoTexto!=='') { $where[]='h.grupoBeneficiarioId=?';$tipos.='i';$valores[]=coberturasId($grupoTexto,'grupo'); }
    if ($jornadaTexto!=='') { $where[]='h.jornadaId=?';$tipos.='i';$valores[]=coberturasId($jornadaTexto,'jornada'); }
    $from=' FROM PlaneacionCoberturasHistorial h INNER JOIN PlaneacionModalidadesAlimentarias m ON m.id=h.modalidadId INNER JOIN PlaneacionGruposBeneficiarios g ON g.id=h.grupoBeneficiarioId LEFT JOIN usuarios u ON u.id=h.usuarioId WHERE '.implode(' AND ',$where);
    $total=(int)(programasFila('SELECT COUNT(*) total'.$from,$tipos,$valores)['total']??0); $parametros=array_merge($valores,[$limite,$offset]);
    $filas=programasConsultar('SELECT h.id,h.accion,h.origen,h.jornadaId,h.cantidadAnterior,h.cantidadNueva,h.versionAnterior,h.versionNueva,h.motivo,h.createdAt,m.id modalidadId,m.codigo modalidadCodigo,m.nombre modalidad,g.id grupoBeneficiarioId,g.codigo grupoCodigo,g.nombre grupo,u.id usuarioId,u.nombre usuario'.$from.' ORDER BY h.createdAt DESC,h.id DESC LIMIT ? OFFSET ?',$tipos.'ii',$parametros);
    $data=array_map(static function(array $f):array { $anterior=$f['cantidadAnterior']===null?null:(int)$f['cantidadAnterior']; $nueva=(int)$f['cantidadNueva']; return ['id'=>(int)$f['id'],'accion'=>$f['accion'],'origen'=>$f['origen'],'jornadaId'=>(int)$f['jornadaId'],'modalidad'=>['id'=>(int)$f['modalidadId'],'codigo'=>$f['modalidadCodigo'],'nombre'=>$f['modalidad']],'grupo'=>['id'=>(int)$f['grupoBeneficiarioId'],'codigo'=>$f['grupoCodigo'],'nombre'=>$f['grupo']],'cantidadAnterior'=>$anterior,'cantidadNueva'=>$nueva,'diferencia'=>$anterior===null?null:$nueva-$anterior,'versionAnterior'=>$f['versionAnterior']===null?null:(int)$f['versionAnterior'],'versionNueva'=>(int)$f['versionNueva'],'motivo'=>$f['motivo'],'usuario'=>$f['usuarioId']===null?null:['id'=>(int)$f['usuarioId'],'nombre'=>$f['usuario']],'createdAt'=>$f['createdAt']];},$filas);
    programasResponder('si','Historial de coberturas consultado correctamente',$data,['total'=>$total,'pagina'=>$pagina,'limite'=>$limite,'totalPaginas'=>max(1,(int)ceil($total/$limite))]);
} catch (Throwable $error) { programasManejarError($error,'No fue posible consultar el historial de coberturas'); }
?>
