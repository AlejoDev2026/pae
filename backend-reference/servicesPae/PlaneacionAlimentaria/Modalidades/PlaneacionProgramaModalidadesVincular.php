<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionModalidadesHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada();
    $idPrograma = modalidadesIdEntrada($entrada['idPrograma'] ?? '', 'programa'); $modalidadId = modalidadesIdEntrada($entrada['modalidadId'] ?? '', 'modalidad');
    global $conexion; $conexion->begin_transaction();
    $programa = programasFila('SELECT id, estado FROM PlaneacionProgramas WHERE id = ? FOR UPDATE', 'i', [$idPrograma]);
    if (!$programa) programasFallar('El programa no existe', 404, 'programa_no_encontrado');
    if (!(int)$programa['estado']) programasFallar('El programa se encuentra inactivo', 422, 'programa_inactivo');
    $modalidad = programasFila('SELECT id, estado FROM PlaneacionModalidadesAlimentarias WHERE id = ? FOR UPDATE', 'i', [$modalidadId]);
    if (!$modalidad) programasFallar('La modalidad no existe', 404, 'modalidad_no_encontrada');
    if (!(int)$modalidad['estado']) programasFallar('La modalidad se encuentra inactiva', 409, 'modalidad_inactiva');
    if (programasFila('SELECT id FROM PlaneacionProgramaModalidades WHERE programaId = ? AND modalidadId = ? AND estado = 1 AND vigente = 1 FOR UPDATE', 'ii', [$idPrograma, $modalidadId])) programasFallar('La modalidad ya se encuentra vinculada activamente al programa', 409, 'modalidad_ya_vinculada');
    $resultado = modalidadesEjecutarVinculo('INSERT INTO PlaneacionProgramaModalidades (programaId, modalidadId, estado, vigente, vinculadoAt, desvinculadoAt, createdBy, updatedBy, createdAt, updatedAt) VALUES (?, ?, 1, 1, NOW(), NULL, ?, ?, NOW(), NOW())', 'iiii', [$idPrograma, $modalidadId, $usuario['id'], $usuario['id']]);
    $conexion->commit(); programasResponder('si', 'Modalidad vinculada correctamente al programa', ['programaId' => $idPrograma, 'modalidadId' => $modalidadId, 'programaModalidadId' => $resultado['insertId'], 'estado' => 1, 'vigente' => 1], [], 201);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible vincular la modalidad al programa'); }
?>
