<?php
require_once __DIR__ . '/PlaneacionInstitucionesHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $datos = institucionesValidarDatos(programasEntrada());
    if (programasFila('SELECT id FROM PlaneacionInstitucionesEducativas WHERE municipioId = ? AND nombre = ? LIMIT 1', 'is', [$datos['municipioId'], $datos['nombre']])) programasFallar('Ya existe una institucion con ese nombre en el municipio seleccionado', 409, 'institucion_duplicada');
    if ($datos['codigoDane'] !== '' && programasFila('SELECT id FROM PlaneacionInstitucionesEducativas WHERE codigoDane = ? LIMIT 1', 's', [$datos['codigoDane']])) programasFallar('El codigo DANE ya se encuentra registrado', 409, 'codigo_dane_duplicado');
    global $conexion; $conexion->begin_transaction();
    $resultado = programasEjecutar('INSERT INTO PlaneacionInstitucionesEducativas (municipioId, codigoDane, nombre, tipoZona, direccion, telefono, correoInstitucional, observaciones, estado, createdBy, updatedBy, createdAt, updatedAt) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW(), NOW())', 'isssssssiii', [$datos['municipioId'], $datos['codigoDane'] !== '' ? $datos['codigoDane'] : null, $datos['nombre'], $datos['tipoZona'], $datos['direccion'] !== '' ? $datos['direccion'] : null, $datos['telefono'] !== '' ? $datos['telefono'] : null, $datos['correoInstitucional'] !== '' ? $datos['correoInstitucional'] : null, $datos['observaciones'] !== '' ? $datos['observaciones'] : null, $datos['estado'], $usuario['id'], $usuario['id']]);
    $conexion->commit(); programasResponder('si', 'Institucion creada correctamente', institucionesPorId($resultado['insertId']), [], 201);
} catch (Throwable $error) { institucionesResponderError($error, 'No fue posible crear la institucion'); }
?>
