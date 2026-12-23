<?php
require_once __DIR__ . '/PlaneacionProgramasHelper.php';
try {
    programasValidarMetodo('POST');
    programasUsuarioAutenticado();
    $datos = programasValidarDatos(programasEntrada());
    if (programasFila('SELECT id FROM PlaneacionProgramas WHERE nombre = ? AND anioEscolar = ? LIMIT 1', 'si', [$datos['nombre'], $datos['anioEscolar']])) {
        programasFallar('Ya existe un programa con ese nombre para el ano escolar indicado', 409, 'programa_duplicado');
    }
    global $conexion;
    $conexion->begin_transaction();
    $idPrograma = 0;
    for ($intento = 0; $intento < 3; $intento++) {
        $codigo = programasCodigoNuevo($datos['anioEscolar']);
        if (programasFila('SELECT id FROM PlaneacionProgramas WHERE codigo = ? LIMIT 1', 's', [$codigo])) continue;
        $resultado = programasEjecutar('INSERT INTO PlaneacionProgramas (codigo, nombre, anioEscolar, fechaInicio, fechaFin, descripcion, estado, createdAt, updatedAt) VALUES (?, ?, ?, ?, ?, ?, ?, NOW(), NOW())', 'ssisssi', [$codigo, $datos['nombre'], $datos['anioEscolar'], $datos['fechaInicio'], $datos['fechaFin'], $datos['descripcion'] !== '' ? $datos['descripcion'] : null, $datos['estado']]);
        $idPrograma = $resultado['insertId'];
        break;
    }
    if ($idPrograma <= 0) throw new RuntimeException('No fue posible generar un codigo unico para el programa');
    $conexion->commit();
    programasResponder('si', 'Programa creado correctamente', programasPorId($idPrograma), [], 201);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible crear el programa'); }
?>
