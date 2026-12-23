<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionUnidadesMedidaHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada();
    if (array_key_exists('esUnidadBase', $entrada) && programasTexto($entrada['esUnidadBase']) !== '') programasFallar('Las nuevas unidades deben ser derivadas; no es posible crear otra unidad base', 422, 'unidad_base_no_permitida');
    $datos = unidadesMedidaValidarDatos($entrada);
    global $conexion; $conexion->begin_transaction();
    if (!unidadesMedidaBaseActiva($datos['dimension'], true)) programasFallar('No existe una unidad base activa para la dimensión indicada', 409, 'unidad_base_no_disponible');
    if (programasFila('SELECT id FROM PlaneacionUnidadesMedida WHERE codigo = ? FOR UPDATE', 's', [$datos['codigo']])) programasFallar('El código de unidad de medida ya se encuentra registrado', 409, 'codigo_duplicado');
    $resultado = unidadesMedidaEjecutar('INSERT INTO PlaneacionUnidadesMedida (codigo,nombre,simbolo,dimension,factorBase,esUnidadBase,estado,createdBy,updatedBy,createdAt,updatedAt) VALUES (?, ?, ?, ?, ?, NULL, 1, ?, ?, NOW(), NOW())', 'sssssii', [$datos['codigo'], $datos['nombre'], $datos['simbolo'], $datos['dimension'], $datos['factorBase'], $usuario['id'], $usuario['id']]);
    $conexion->commit(); programasResponder('si', 'Unidad de medida creada correctamente', unidadesMedidaFormatear(unidadesMedidaPorId($resultado['insertId']), unidadesMedidaDependencias($resultado['insertId'])), [], 201);
} catch (Throwable $error) { programasManejarError($error, 'No fue posible crear la unidad de medida'); }
?>
