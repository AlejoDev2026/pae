<?php
require_once __DIR__ . '/PlaneacionInstitucionesHelper.php';
try {
    programasValidarMetodo('POST'); $usuario = programasUsuarioAutenticado(); $filas = programasEntrada()['filas'] ?? [];
    if (!is_array($filas) || count($filas) < 1 || count($filas) > 500) programasFallar('No hay filas validas para importar', 422, 'archivo_invalido');
    $resultado = ['procesados' => 0, 'creadas' => [], 'existentesOmitidas' => [], 'pendientesRevision' => [], 'rechazadas' => []]; global $conexion;
    foreach (institucionesValidarFilasImportacion($filas) as $fila) {
        $resultado['procesados']++; $base = ['filaExcel'=>$fila['filaExcel'], 'nombre'=>$fila['nombre'], 'mensaje'=>implode(' · ', $fila['errores'])];
        if ($fila['estadoValidacion'] !== 'NUEVO') { $grupo = $fila['estadoValidacion'] === 'EXISTENTE' ? 'existentesOmitidas' : ($fila['estadoValidacion'] === 'REVISAR' ? 'pendientesRevision' : 'rechazadas'); $resultado[$grupo][] = $base + ['institucion'=>$fila['institucionEncontrada']]; continue; }
        $conexion->begin_transaction();
        try {
            $actual = institucionesValidarFilasImportacion([$fila])[0];
            if ($actual['estadoValidacion'] !== 'NUEVO') { $conexion->rollback(); $grupo = $actual['estadoValidacion'] === 'EXISTENTE' ? 'existentesOmitidas' : ($actual['estadoValidacion'] === 'REVISAR' ? 'pendientesRevision' : 'rechazadas'); $resultado[$grupo][] = $base + ['mensaje'=>implode(' · ', $actual['errores']), 'institucion'=>$actual['institucionEncontrada']]; continue; }
            $insertado = programasEjecutar('INSERT INTO PlaneacionInstitucionesEducativas (municipioId,codigoDane,nombre,tipoZona,direccion,telefono,correoInstitucional,observaciones,estado,createdBy,updatedBy,createdAt,updatedAt) VALUES (?,?,?,?,?,?,?,?,1,?,?,NOW(),NOW())', 'isssssssii', [(int)$actual['municipioId'], $actual['codigoDane'] ?: null, $actual['nombre'], $actual['tipoZona'], $actual['direccion'] ?: null, $actual['telefono'] ?: null, $actual['correoInstitucional'] ?: null, $actual['observaciones'] ?: null, $usuario['id'], $usuario['id']]);
            $conexion->commit(); $resultado['creadas'][] = $base + ['idInstitucion'=>$insertado['insertId'], 'mensaje'=>'Institución creada correctamente'];
        } catch (Throwable $error) { $conexion->rollback(); error_log('[PlaneacionInstitucionesImportar] fila '.$fila['filaExcel'].': '.$error->getMessage()); $resultado['rechazadas'][] = $base + ['mensaje'=>'No fue posible guardar esta institución']; }
    }
    programasResponder('si', 'Importación procesada', $resultado);
} catch (Throwable $error) { institucionesResponderError($error, 'No fue posible importar las instituciones'); }
?>
