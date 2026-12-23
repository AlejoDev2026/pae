<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionProgramasHelper.php';

try {
    programasValidarMetodo('POST');
    $usuario = programasUsuarioAutenticado();
    $entrada = programasEntrada();
    $programaTexto = programasTexto($entrada['idPrograma'] ?? '');
    $institucionTexto = programasTexto($entrada['institucionId'] ?? '');
    foreach (['programa' => $programaTexto, 'institucion' => $institucionTexto] as $campo => $valor) {
        if (!preg_match('/^[1-9][0-9]*$/', $valor)) programasFallar('La ' . $campo . ' es obligatoria y debe ser valida', 422, $campo . '_invalido');
    }
    $idPrograma = (int)$programaTexto; $institucionId = (int)$institucionTexto;
    global $conexion;
    $conexion->begin_transaction();

    // Orden fijo de bloqueos: programa, institución, territorio, vínculo activo.
    $programa = programasFila('SELECT id, codigo, nombre, estado FROM PlaneacionProgramas WHERE id = ? FOR UPDATE', 'i', [$idPrograma]);
    if (!$programa) programasFallar('El programa no existe', 404, 'programa_no_encontrado');
    if (!(int)$programa['estado']) programasFallar('El programa se encuentra inactivo', 422, 'programa_inactivo');
    $institucion = programasFila('SELECT id, nombre, municipioId, estado FROM PlaneacionInstitucionesEducativas WHERE id = ? FOR UPDATE', 'i', [$institucionId]);
    if (!$institucion) programasFallar('La institucion no existe', 404, 'institucion_no_encontrada');
    if (!(int)$institucion['estado']) programasFallar('La institucion se encuentra inactiva', 422, 'institucion_inactiva');
    $territorio = programasFila('SELECT pm.id FROM PlaneacionProgramaMunicipios pm INNER JOIN PlaneacionMunicipios m ON m.id = pm.municipioId INNER JOIN PlaneacionProgramaDepartamentos pd ON pd.programaId = pm.programaId AND pd.departamentoId = m.departamentoId AND pd.estado = 1 WHERE pm.programaId = ? AND pm.municipioId = ? AND pm.estado = 1 FOR UPDATE', 'ii', [$idPrograma, (int)$institucion['municipioId']]);
    if (!$territorio) programasFallar('La institucion no pertenece a un municipio activo del programa', 409, 'institucion_fuera_territorio');
    $activo = programasFila('SELECT id FROM PlaneacionProgramaInstituciones WHERE programaId = ? AND institucionId = ? AND estado = 1 AND vigente = 1 FOR UPDATE', 'ii', [$idPrograma, $institucionId]);
    if ($activo) programasFallar('La institucion ya se encuentra vinculada al programa', 409, 'institucion_ya_vinculada');

    $insertado = programasEjecutar('INSERT INTO PlaneacionProgramaInstituciones (programaId, institucionId, estado, vigente, vinculadoAt, desvinculadoAt, createdBy, updatedBy, createdAt, updatedAt) VALUES (?, ?, 1, 1, NOW(), NULL, ?, ?, NOW(), NOW())', 'iiii', [$idPrograma, $institucionId, $usuario['id'], $usuario['id']]);
    $conexion->commit();
    programasResponder('si', 'Institucion vinculada correctamente', ['programa' => ['id' => (int)$programa['id'], 'codigo' => $programa['codigo'], 'nombre' => $programa['nombre']], 'institucion' => ['id' => (int)$institucion['id'], 'nombre' => $institucion['nombre']], 'programaInstitucionId' => $insertado['insertId'], 'estado' => 1, 'vigente' => 1], [], 201);
} catch (Throwable $error) {
    programasManejarError($error, 'No fue posible vincular la institucion al programa');
}
?>
