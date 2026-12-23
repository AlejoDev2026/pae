<?php
declare(strict_types=1);
require_once __DIR__.'/PlaneacionProgramaMinutasImportacionHelper.php';
try{programasValidarMetodo('POST');$u=programasUsuarioAutenticado();programasExigirPermiso($u,'PLANEACION_ALIMENTARIA_GESTIONAR');if(($_POST['confirmarImportacion']??'')!=='SI')programasFallar('Debes confirmar explícitamente la importación',422,'confirmacion_requerida');$p=minutaId($_POST['programaId']??'','programa');$m=minutaId($_POST['modalidadId']??'','modalidad');$c=minutaContexto($p,$m);mlArchivo($_FILES['archivo']??[]);$clave=miDato('claveIdempotencia');$ha=miDato('huellaArchivo');$hc=miDato('huellaComparacion');if(!preg_match('/^[a-f0-9]{64}$/',$ha)||!preg_match('/^[a-f0-9]{64}$/',$hc))programasFallar('Las huellas no son válidas',422,'huella_invalida');$r=miImportar($c,$u,$_FILES['archivo']['tmp_name'],$clave,$ha,$hc);programasResponder('si','Importación realizada correctamente',$r);}catch(Throwable$e){programasManejarError($e,'No fue posible importar la minuta');}
?>
