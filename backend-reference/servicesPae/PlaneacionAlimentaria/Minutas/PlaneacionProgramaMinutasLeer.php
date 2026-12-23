<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramaMinutasLecturaHelper.php';
require_once __DIR__ . '/PlaneacionProgramaMinutasFormatoHelper.php';

try {
    programasValidarMetodo('POST');
    $usuario=programasUsuarioAutenticado();
    programasExigirPermiso($usuario,'PLANEACION_ALIMENTARIA_GESTIONAR');
    $programaId=minutaId($_POST['programaId']??'','programa');
    $modalidadId=minutaId($_POST['modalidadId']??'','modalidad');
    $contexto=minutaContexto($programaId,$modalidadId);
    mlArchivo($_FILES['archivo']??[]);
    $lectura=mlLeer($_FILES['archivo']['tmp_name'],$contexto);
    $mensaje=$lectura['lecturaValida']
        ? 'Archivo de minutas leído estructuralmente; aún no está autorizado para importar'
        : 'Archivo leído con errores estructurales; no está autorizado para importar';
    programasResponder('si',$mensaje,array_merge(['contexto'=>$contexto],$lectura),[
        'archivoLeido'=>true,
        'lecturaValida'=>$lectura['lecturaValida'],
        'estadoLectura'=>$lectura['estadoLectura']
    ]);
} catch (Throwable $e) {
    programasManejarError($e,'No fue posible leer el archivo de minutas');
}
?>
