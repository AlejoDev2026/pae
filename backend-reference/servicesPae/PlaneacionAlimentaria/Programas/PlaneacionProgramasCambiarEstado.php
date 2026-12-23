<?php
require_once __DIR__ . '/PlaneacionProgramasHelper.php';
try {
    programasValidarMetodo('POST');
    programasUsuarioAutenticado();
    $entrada = programasEntrada();
    $idPrograma = (int)($entrada['idPrograma'] ?? 0);
    $estado = isset($entrada['estado']) ? (int)$entrada['estado'] : -1;
    if (!programasPorId($idPrograma)) programasFallar('El programa no existe', 404, 'programa_no_encontrado');
    if (!in_array($estado, [0, 1], true)) programasFallar('El estado no es valido', 422, 'estado_invalido');
    programasEjecutar('UPDATE PlaneacionProgramas SET estado = ?, updatedAt = NOW() WHERE id = ?', 'ii', [$estado, $idPrograma]);
    programasResponder('si', $estado === 1 ? 'Programa activado correctamente' : 'Programa desactivado correctamente', programasPorId($idPrograma));
} catch (Throwable $error) { programasManejarError($error, 'No fue posible cambiar el estado del programa'); }
?>
