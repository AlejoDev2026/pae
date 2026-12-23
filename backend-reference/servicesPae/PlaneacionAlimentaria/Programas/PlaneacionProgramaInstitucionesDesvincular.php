<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramasHelper.php';
try {
    programasValidarMetodo('POST'); $usuario=programasUsuarioAutenticado(); $entrada=programasEntrada();
    $programaTexto=programasTexto($entrada['idPrograma']??''); $institucionTexto=programasTexto($entrada['institucionId']??'');
    foreach(['programa'=>$programaTexto,'institucion'=>$institucionTexto] as $campo=>$valor) if(!preg_match('/^[1-9][0-9]*$/',$valor)) programasFallar('La '.$campo.' es obligatoria y debe ser valida',422,$campo.'_invalido');
    $idPrograma=(int)$programaTexto; $institucionId=(int)$institucionTexto; global $conexion; $conexion->begin_transaction();
    // Orden compatible: programa, institución, ciclo activo y sedes del ciclo.
    if(!programasFila('SELECT id FROM PlaneacionProgramas WHERE id=? FOR UPDATE','i',[$idPrograma])) programasFallar('El programa no existe',404,'programa_no_encontrado');
    if(!programasFila('SELECT id FROM PlaneacionInstitucionesEducativas WHERE id=? FOR UPDATE','i',[$institucionId])) programasFallar('La institucion no existe',404,'institucion_no_encontrada');
    $ciclo=programasFila('SELECT id FROM PlaneacionProgramaInstituciones WHERE programaId=? AND institucionId=? AND estado=1 AND vigente=1 FOR UPDATE','ii',[$idPrograma,$institucionId]);
    if(!$ciclo) programasFallar('La institucion no tiene una vinculacion activa con el programa',409,'institucion_no_vinculada');
    $sedes=programasConsultar('SELECT id FROM PlaneacionProgramaSedes WHERE programaInstitucionId=? AND programaId=? AND institucionId=? AND estado=1 AND vigente=1 FOR UPDATE','iii',[(int)$ciclo['id'],$idPrograma,$institucionId]);
    $actualizadas=programasEjecutar('UPDATE PlaneacionProgramaSedes SET estado=0,vigente=NULL,desvinculadoAt=NOW(),updatedBy=?,updatedAt=NOW() WHERE programaInstitucionId=? AND programaId=? AND institucionId=? AND estado=1 AND vigente=1','iiii',[$usuario['id'],(int)$ciclo['id'],$idPrograma,$institucionId]);
    programasEjecutar('UPDATE PlaneacionProgramaInstituciones SET estado=0,vigente=NULL,desvinculadoAt=NOW(),updatedBy=?,updatedAt=NOW() WHERE id=? AND programaId=? AND institucionId=? AND estado=1 AND vigente=1','iiii',[$usuario['id'],(int)$ciclo['id'],$idPrograma,$institucionId]);
    $fecha=programasFila('SELECT desvinculadoAt FROM PlaneacionProgramaInstituciones WHERE id=?','i',[(int)$ciclo['id']]); $conexion->commit();
    programasResponder('si','Institucion desvinculada correctamente',['programaId'=>$idPrograma,'institucionId'=>$institucionId,'programaInstitucionId'=>(int)$ciclo['id'],'sedesDesvinculadas'=>(int)$actualizadas['affectedRows'],'estado'=>0,'vigente'=>null,'desvinculadoAt'=>$fecha['desvinculadoAt']??null]);
} catch(Throwable $error) { programasManejarError($error,'No fue posible desvincular la institucion del programa'); }
?>
