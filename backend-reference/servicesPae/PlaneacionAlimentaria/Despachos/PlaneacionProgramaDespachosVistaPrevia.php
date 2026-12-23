<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramaDespachosCalculoHelper.php';
try {
    programasValidarMetodo('POST');
    $usuario=programasUsuarioAutenticado();
    programasExigirPermiso($usuario,'PLANEACION_ALIMENTARIA_GESTIONAR');
    $resultado=dsp22CalcularVistaPrevia(programasEntrada());
    programasResponder($resultado['rpta'],$resultado['mensaje'],$resultado['data']);
} catch (Throwable $error) { programasManejarError($error,'No fue posible calcular la vista previa del despacho'); }
?>
