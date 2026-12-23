<?php
require_once __DIR__ . '/PlaneacionProgramasHelper.php';
try {
    programasValidarMetodo('POST');
    programasUsuarioAutenticado();
    $entrada = programasEntrada();
    $idPrograma = (int)($entrada['idPrograma'] ?? 0);
    if (!programasPorId($idPrograma)) programasFallar('El programa no existe', 404, 'programa_no_encontrado');
    $datos = programasValidarDatos($entrada);
    if (programasFila('SELECT id FROM PlaneacionProgramas WHERE nombre = ? AND anioEscolar = ? AND id <> ? LIMIT 1', 'sii', [$datos['nombre'], $datos['anioEscolar'], $idPrograma])) {
        programasFallar('Ya existe un programa con ese nombre para el ano escolar indicado', 409, 'programa_duplicado');
    }
    programasEjecutar('UPDATE PlaneacionProgramas SET nombre = ?, anioEscolar = ?, fechaInicio = ?, fechaFin = ?, descripcion = ?, estado = ?, updatedAt = NOW() WHERE id = ?', 'sisssii', [$datos['nombre'], $datos['anioEscolar'], $datos['fechaInicio'], $datos['fechaFin'], $datos['descripcion'] !== '' ? $datos['descripcion'] : null, $datos['estado'], $idPrograma]);
    programasResponder('si', 'Programa actualizado correctamente', programasPorId($idPrograma));
} catch (Throwable $error) { programasManejarError($error, 'No fue posible actualizar el programa'); }
?>
