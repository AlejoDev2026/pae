<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramasHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada();
    $ids = ['programa' => programasTexto($entrada['idPrograma'] ?? ''), 'institucion' => programasTexto($entrada['institucionId'] ?? ''), 'sede' => programasTexto($entrada['sedeId'] ?? '')];
    foreach ($ids as $campo => $valor) if (!preg_match('/^[1-9][0-9]*$/', $valor)) programasFallar('La ' . $campo . ' es obligatoria y debe ser valida', 422, $campo . '_invalido');
    $idPrograma=(int)$ids['programa']; $institucionId=(int)$ids['institucion']; $sedeId=(int)$ids['sede']; global $conexion; $conexion->begin_transaction();
    // Mismo orden base de bloqueo que la vinculación: programa, institución, sede, ciclo padre, vínculo.
    if (!programasFila('SELECT id FROM PlaneacionProgramas WHERE id=? FOR UPDATE','i',[$idPrograma])) programasFallar('El programa no existe',404,'programa_no_encontrado');
    if (!programasFila('SELECT id FROM PlaneacionInstitucionesEducativas WHERE id=? FOR UPDATE','i',[$institucionId])) programasFallar('La institucion no existe',404,'institucion_no_encontrada');
    if (!programasFila('SELECT id FROM PlaneacionSedesEducativas WHERE id=? FOR UPDATE','i',[$sedeId])) programasFallar('La sede no existe',404,'sede_no_encontrada');
    $vinculo = programasFila('SELECT ps.id,ps.programaInstitucionId,ps.vinculadoAt FROM PlaneacionProgramaSedes ps INNER JOIN PlaneacionProgramaInstituciones pi ON pi.id=ps.programaInstitucionId AND pi.programaId=ps.programaId AND pi.institucionId=ps.institucionId WHERE ps.programaId=? AND ps.institucionId=? AND ps.sedeId=? AND ps.estado=1 AND ps.vigente=1 FOR UPDATE','iii',[$idPrograma,$institucionId,$sedeId]);
    if (!$vinculo) programasFallar('La sede no tiene una vinculacion activa con el programa y la institucion indicados',409,'sede_no_vinculada');
    $padre = programasFila('SELECT id FROM PlaneacionProgramaInstituciones WHERE id=? AND programaId=? AND institucionId=? FOR UPDATE','iii',[(int)$vinculo['programaInstitucionId'],$idPrograma,$institucionId]);
    if (!$padre) programasFallar('El ciclo institucional padre no es coherente',409,'ciclo_padre_invalido');
    programasEjecutar('UPDATE PlaneacionProgramaSedes SET estado=0,vigente=NULL,desvinculadoAt=NOW(),updatedBy=?,updatedAt=NOW() WHERE id=? AND estado=1 AND vigente=1','ii',[$usuario['id'],(int)$vinculo['id']]);
    $fecha = programasFila('SELECT desvinculadoAt FROM PlaneacionProgramaSedes WHERE id=?','i',[(int)$vinculo['id']]); $conexion->commit();
    programasResponder('si','Sede desvinculada correctamente',['programaId'=>$idPrograma,'institucionId'=>$institucionId,'sedeId'=>$sedeId,'programaSedeId'=>(int)$vinculo['id'],'programaInstitucionId'=>(int)$vinculo['programaInstitucionId'],'estado'=>0,'vigente'=>null,'desvinculadoAt'=>$fecha['desvinculadoAt'] ?? null]);
} catch(Throwable $error) { programasManejarError($error,'No fue posible desvincular la sede del programa'); }
?>
