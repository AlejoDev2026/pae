<?php
require_once __DIR__ . '/PlaneacionInstitucionesHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada(); $idInstitucion = institucionesIdEntrada($entrada['idInstitucion'] ?? '', 'institucion'); if (!institucionesPorId($idInstitucion)) programasFallar('La institucion no existe', 404, 'institucion_no_encontrada'); $datos = institucionesValidarDatos($entrada);
    if (programasFila('SELECT id FROM PlaneacionInstitucionesEducativas WHERE municipioId = ? AND nombre = ? AND id <> ? LIMIT 1', 'isi', [$datos['municipioId'], $datos['nombre'], $idInstitucion])) programasFallar('Ya existe una institucion con ese nombre en el municipio seleccionado', 409, 'institucion_duplicada');
    if ($datos['codigoDane'] !== '' && programasFila('SELECT id FROM PlaneacionInstitucionesEducativas WHERE codigoDane = ? AND id <> ? LIMIT 1', 'si', [$datos['codigoDane'], $idInstitucion])) programasFallar('El codigo DANE ya se encuentra registrado', 409, 'codigo_dane_duplicado');
    programasEjecutar('UPDATE PlaneacionInstitucionesEducativas SET municipioId = ?, codigoDane = ?, nombre = ?, tipoZona = ?, direccion = ?, telefono = ?, correoInstitucional = ?, observaciones = ?, estado = ?, updatedBy = ?, updatedAt = NOW() WHERE id = ?', 'isssssssiii', [$datos['municipioId'], $datos['codigoDane'] !== '' ? $datos['codigoDane'] : null, $datos['nombre'], $datos['tipoZona'], $datos['direccion'] !== '' ? $datos['direccion'] : null, $datos['telefono'] !== '' ? $datos['telefono'] : null, $datos['correoInstitucional'] !== '' ? $datos['correoInstitucional'] : null, $datos['observaciones'] !== '' ? $datos['observaciones'] : null, $datos['estado'], $usuario['id'], $idInstitucion]);
    programasResponder('si', 'Institucion actualizada correctamente', institucionesPorId($idInstitucion));
} catch (Throwable $error) { institucionesResponderError($error, 'No fue posible actualizar la institucion'); }
?>
