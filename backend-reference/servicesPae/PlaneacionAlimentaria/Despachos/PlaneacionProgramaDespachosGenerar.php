<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramaDespachosGeneracionHelper.php';
try {
    programasValidarMetodo('POST');
    $usuario=programasUsuarioAutenticado();
    programasExigirPermiso($usuario,'PLANEACION_ALIMENTARIA_GESTIONAR');
    $data=dsp23GenerarDespacho(programasEntrada(),$usuario);
    programasResponder('si','Despacho generado correctamente',$data);
} catch(Throwable $error) { programasManejarError($error,'No fue posible generar el despacho'); }
?>
