<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionModalidadesHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada(); $idModalidad = modalidadesIdEntrada($entrada['idModalidad'] ?? '');
    if (!modalidadesPorId($idModalidad)) programasFallar('La modalidad no existe', 404, 'modalidad_no_encontrada');
    $datos = modalidadesValidarDatos($entrada);
    if (programasFila('SELECT id FROM PlaneacionModalidadesAlimentarias WHERE codigo = ? AND id <> ? LIMIT 1', 'si', [$datos['codigo'], $idModalidad])) programasFallar('El codigo de modalidad ya se encuentra registrado', 409, 'codigo_duplicado');
    modalidadesEjecutar('UPDATE PlaneacionModalidadesAlimentarias SET codigo = ?, nombre = ?, descripcion = ?, updatedBy = ?, updatedAt = NOW() WHERE id = ?', 'sssii', [$datos['codigo'], $datos['nombre'], $datos['descripcion'] !== '' ? $datos['descripcion'] : null, $usuario['id'], $idModalidad]);
    programasResponder('si', 'Modalidad actualizada correctamente', modalidadesPorId($idModalidad));
} catch (Throwable $error) { programasManejarError($error, 'No fue posible actualizar la modalidad'); }
?>
