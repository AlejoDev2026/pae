<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionModalidadesHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada();
    $idPrograma = modalidadesIdEntrada($entrada['idPrograma'] ?? '', 'programa'); $modalidadId = modalidadesIdEntrada($entrada['modalidadId'] ?? '', 'modalidad');
    global $conexion; $conexion->begin_transaction();
    if (!programasFila('SELECT id FROM PlaneacionProgramas WHERE id = ? FOR UPDATE', 'i', [$idPrograma])) programasFallar('El programa no existe', 404, 'programa_no_encontrado');
    if (!programasFila('SELECT id FROM PlaneacionModalidadesAlimentarias WHERE id = ? FOR UPDATE', 'i', [$modalidadId])) programasFallar('La modalidad no existe', 404, 'modalidad_no_encontrada');
    $vinculo = programasFila('SELECT id, vinculadoAt FROM PlaneacionProgramaModalidades WHERE programaId = ? AND modalidadId = ? AND estado = 1 AND vigente = 1 FOR UPDATE', 'ii', [$idPrograma, $modalidadId]);
    if (!$vinculo) programasFallar('La modalidad no tiene una vinculacion activa con el programa indicado', 409, 'modalidad_no_vinculada');
    // Cuando existan grupos o coberturas, su validación de dependencias vigentes va aquí, antes del cierre.
    modalidadesEjecutarVinculo('UPDATE PlaneacionProgramaModalidades SET estado = 0, vigente = NULL, desvinculadoAt = NOW(), updatedBy = ?, updatedAt = NOW() WHERE id = ? AND estado = 1 AND vigente = 1', 'ii', [$usuario['id'], (int)$vinculo['id']]);
    $cerrado = programasFila('SELECT desvinculadoAt FROM PlaneacionProgramaModalidades WHERE id = ?', 'i', [(int)$vinculo['id']]);
    $conexion->commit(); programasResponder('si', 'Modalidad desvinculada correctamente del programa', ['programaId' => $idPrograma, 'modalidadId' => $modalidadId, 'programaModalidadId' => (int)$vinculo['id'], 'estado' => 0, 'vigente' => null, 'desvinculadoAt' => $cerrado['desvinculadoAt'] ?? null]);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible desvincular la modalidad del programa'); }
?>
