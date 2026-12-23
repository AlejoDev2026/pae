<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramaMinutasFormatoHelper.php';
try {
    programasValidarMetodo('GET'); programasUsuarioAutenticado();
    $programaId=minutaId(programasParametro('programaId',''),'programa');
    $modalidadId=minutaId(programasParametro('modalidadId',''),'modalidad');
    $contexto=minutaContexto($programaId,$modalidadId);
    $tipo=strtoupper(trim((string)programasParametro('tipoFormato','VACIO')));
    if(!in_array($tipo,['VACIO','CON_MENUS'],true)) programasFallar('El tipo de formato no es válido',422,'tipo_formato_invalido');
    $grupos=minutaGrupos($contexto); $catalogos=minutaCatalogos($contexto); $xlsx=minutaXlsxFase56Completo($contexto,$grupos,$catalogos,$tipo);
    $nombreModalidad=preg_replace('/[^A-Za-z0-9_-]+/','_',minutaNormalizar($contexto['modalidadNombre']));
    $archivo='Minuta_'.$nombreModalidad.($tipo==='CON_MENUS' ? '_Con_Menus' : '_Vacia').'.xlsx';
    header_remove('Content-Type'); header('Content-Type: application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'); header('Content-Disposition: attachment; filename="'.$archivo.'"; filename*=UTF-8\'\''.rawurlencode($archivo)); header('Content-Length: '.strlen($xlsx)); header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0'); echo $xlsx; exit;
} catch (Throwable $e) { programasManejarError($e,'No fue posible generar el formato de carga masiva de minutas'); }
?>
