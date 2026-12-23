<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramaSedesModalidadesGruposHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado(); $p=psmgId(programasParametro('programaId',''),'programa'); psmgPrograma($p);
    $data=['jornadas'=>programasConsultar('SELECT id,codigo,nombre,descripcion FROM PlaneacionJornadasAlimentarias WHERE estado=1 ORDER BY nombre,id'),'modalidades'=>programasConsultar('SELECT id,codigo,nombre,descripcion FROM PlaneacionModalidadesAlimentarias WHERE estado=1 ORDER BY nombre,id'),'grupos'=>programasConsultar('SELECT id,codigo,nombre,descripcion FROM PlaneacionGruposBeneficiarios WHERE estado=1 ORDER BY nombre,id')];
    foreach($data as &$items) foreach($items as &$x) $x['id']=(int)$x['id']; unset($x,$items);
    $configuraciones=programasConsultar('SELECT c.id configuracionNutricionalId,c.programaModalidadId,c.modalidadId,c.grupoBeneficiarioId,c.vigenciaDesde,c.vigenciaHasta,g.codigo grupoCodigo,g.nombre grupoNombre,m.codigo modalidadCodigo,m.nombre modalidadNombre FROM PlaneacionProgramaModalidadGruposBeneficiarios c INNER JOIN PlaneacionGruposBeneficiarios g ON g.id=c.grupoBeneficiarioId INNER JOIN PlaneacionModalidadesAlimentarias m ON m.id=c.modalidadId WHERE c.programaId=? AND c.estado=1 AND c.vigente=1 AND c.cancelada=0 ORDER BY m.nombre,g.nombre,c.id','i',[$p]);
    $porCombinacion=[];
    foreach($configuraciones as &$c){foreach(['configuracionNutricionalId','programaModalidadId','modalidadId','grupoBeneficiarioId'] as $k)$c[$k]=(int)$c[$k];$rangos=programasConsultar('SELECT edadMinima,edadMaxima FROM PlaneacionProgramaModalidadGrupoRangosEdad WHERE programaModalidadGrupoId=? ORDER BY edadMinima,edadMaxima,id','i',[$c['configuracionNutricionalId']]);foreach($rangos as &$r)$r=['edadMinima'=>(int)$r['edadMinima'],'edadMaxima'=>(int)$r['edadMaxima']];unset($r);$c['rangos']=$rangos;$c['requiereConfiguracionInicial']=false;$porCombinacion[$c['modalidadId'].'-'.$c['grupoBeneficiarioId']]=$c;}unset($c);
    $disponibilidad=[];foreach($data['modalidades'] as $m)foreach($data['grupos'] as $g){$clave=$m['id'].'-'.$g['id'];$disponibilidad[]=$porCombinacion[$clave]??['configuracionNutricionalId'=>null,'programaModalidadId'=>null,'modalidadId'=>$m['id'],'modalidadCodigo'=>$m['codigo'],'modalidadNombre'=>$m['nombre'],'grupoBeneficiarioId'=>$g['id'],'grupoCodigo'=>$g['codigo'],'grupoNombre'=>$g['nombre'],'vigenciaDesde'=>null,'vigenciaHasta'=>null,'rangos'=>[],'requiereConfiguracionInicial'=>true];}
    $data['configuracionesNutricionales']=$configuraciones;$data['disponibilidadNutricional']=$disponibilidad;
    programasResponder('si','Datos de configuracion consultados correctamente',$data);
} catch(Throwable $e){programasManejarError($e,'No fue posible consultar los datos de configuracion');}
?>
