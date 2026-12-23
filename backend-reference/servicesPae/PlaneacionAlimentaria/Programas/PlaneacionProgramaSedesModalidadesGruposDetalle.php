<?php
declare(strict_types=1); require_once __DIR__ . '/PlaneacionProgramaSedesModalidadesGruposHelper.php';
try { programasValidarMetodo('GET'); programasUsuarioAutenticado(); $p=psmgId(programasParametro('programaId',''),'programa');$s=psmgId(programasParametro('sedeId',''),'sede'); programasResponder('si','Configuracion de sede consultada correctamente',['programaId'=>$p,'sedeId'=>$s,'jornadas'=>psmgDetalle($p,$s)]); } catch(Throwable $e){programasManejarError($e,'No fue posible consultar la configuracion de la sede');}
?>
