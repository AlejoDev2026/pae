<?php
declare(strict_types=1);
require_once __DIR__.'/PlaneacionProgramaMinutasValidacionHelper.php';
try{programasValidarMetodo('POST');$u=programasUsuarioAutenticado();programasExigirPermiso($u,'PLANEACION_ALIMENTARIA_GESTIONAR');$p=minutaId($_POST['programaId']??'','programa');$m=minutaId($_POST['modalidadId']??'','modalidad');$ctx=minutaContexto($p,$m);mlArchivo($_FILES['archivo']??[]);$lectura=mlLeer($_FILES['archivo']['tmp_name'],$ctx);$validacion=mvValidar($lectura,$ctx);programasResponder('si',$validacion['archivoValido']?'Archivo validado; queda disponible para futura vista previa y no está autorizado para importar':'Archivo validado con errores; no está autorizado para importar',array_merge(['archivoLeido'=>$lectura['archivoLeido'],'lecturaValida'=>$lectura['lecturaValida'],'contexto'=>$ctx],$validacion));}catch(Throwable$e){programasManejarError($e,'No fue posible validar el archivo de minutas');}
?>
