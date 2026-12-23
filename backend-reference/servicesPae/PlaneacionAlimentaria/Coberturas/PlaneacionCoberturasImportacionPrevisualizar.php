<?php
declare(strict_types=1);

require_once __DIR__ . '/PlaneacionCoberturasHelper.php';

try {
    programasValidarMetodo('POST');
    $usuario = programasUsuarioAutenticado(); $entrada = programasEntrada();
    $programaId = coberturasId($entrada['programaId'] ?? '', 'programa');
    coberturasProgramaOperativo($programaId);
    $resultado = coberturasValidarFilasImportacion($entrada, $programaId, (int)$usuario['id']);
    if (!$resultado['valido']) {
        unset($resultado['filas']);
        programasResponder('si', 'La plantilla tiene errores y no puede previsualizarse', $resultado);
        exit;
    }

    $resumen = ['crear'=>0, 'actualizar'=>0, 'sinCambios'=>0, 'omitirVacia'=>0, 'errores'=>0, 'conflictos'=>0];
    $filas = [];
    foreach ($resultado['filas'] as $fila) {
        $actual = $fila['cantidadActual']; $excel = $fila['cantidadExcel'];
        if ($excel === null) { $accion = 'OMITIR_VACIA'; $diferencia = null; $resumen['omitirVacia']++; }
        elseif ($actual === null) { $accion = 'CREAR'; $diferencia = null; $resumen['crear']++; }
        elseif ($actual === $excel) { $accion = 'SIN_CAMBIOS'; $diferencia = 0; $resumen['sinCambios']++; }
        else { $accion = 'ACTUALIZAR'; $diferencia = $excel - $actual; $resumen['actualizar']++; }
        $filas[] = ['fila'=>$fila['fila'], 'sedeId'=>$fila['sedeId'], 'jornadaId'=>$fila['jornadaId'], 'modalidadId'=>$fila['modalidadId'], 'grupoBeneficiarioId'=>$fila['grupoBeneficiarioId'], 'programaSedeJornadaModalidadId'=>$fila['programaSedeJornadaModalidadId'], 'programaSedeJornadaModalidadGrupoId'=>$fila['programaSedeJornadaModalidadGrupoId'], 'sede'=>$fila['sede'], 'jornada'=>$fila['jornada'], 'modalidad'=>$fila['modalidad'], 'grupo'=>$fila['grupo'], 'cantidadActual'=>$actual, 'cantidadExcel'=>$excel, 'diferencia'=>$diferencia, 'accion'=>$accion];
    }
    programasResponder('si', 'Previsualización de importación preparada', ['valido'=>true, 'totalFilas'=>$resultado['totalFilas'], 'resumen'=>$resumen, 'filas'=>$filas, 'advertencia'=>'Esta previsualización es de solo lectura. La importación definitiva volverá a validar asociaciones y versiones.']);
} catch (Throwable $error) {
    programasManejarError($error, 'No fue posible preparar la previsualización de coberturas');
}
?>
