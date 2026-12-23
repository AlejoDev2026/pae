<?php
declare(strict_types=1);
require_once __DIR__ . '/../Programas/PlaneacionProgramasHelper.php';

function territoriosId(string $nombre): int {
    $valor = programasTexto(programasParametro($nombre, ''));
    if (!preg_match('/^[1-9][0-9]*$/', $valor)) programasFallar('El parametro ' . $nombre . ' es obligatorio y debe ser valido', 422, 'parametro_invalido');
    $id = (int)$valor;
    if ($id <= 0) programasFallar('El parametro ' . $nombre . ' es obligatorio', 422, 'parametro_invalido');
    return $id;
}

function territoriosEstado(): int {
    $estado = programasTexto(programasParametro('estado', ''));
    if ($estado !== '0' && $estado !== '1') programasFallar('El estado no es valido', 422, 'estado_invalido');
    return (int)$estado;
}

function territoriosEstadoFiltro() {
    $estado = programasTexto(programasParametro('estado', ''));
    if ($estado === '') return '';
    if ($estado !== '0' && $estado !== '1') programasFallar('El estado no es valido', 422, 'estado_invalido');
    return (int)$estado;
}

function territoriosFormatearDepartamento(array $fila): array {
    return ['id' => (int)$fila['id'], 'codigoDane' => $fila['codigoDane'], 'nombre' => $fila['nombre'], 'estado' => (int)$fila['estado']];
}

function territoriosFormatearDepartamentoHabilitado(array $fila): array {
    return ['id' => (int)$fila['id'], 'codigoDane' => $fila['codigoDane'], 'nombre' => $fila['nombre']];
}

function territoriosFormatearMunicipio(array $fila): array {
    return ['id' => (int)$fila['id'], 'codigoDane' => $fila['codigoDane'], 'nombre' => $fila['nombre'], 'estado' => (int)$fila['estado']];
}

function territoriosProgramaActivo(int $idPrograma): array {
    $programa = programasPorId($idPrograma);
    if (!$programa) programasFallar('El programa no existe', 404, 'programa_no_encontrado');
    if (!$programa['estado']) programasFallar('El programa seleccionado esta inactivo', 409, 'programa_inactivo');
    return $programa;
}

function territoriosResponderError(Throwable $error, string $mensaje): void { programasManejarError($error, $mensaje); }
?>
