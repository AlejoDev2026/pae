<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionGramajesHelper.php';
try {
    programasValidarMetodo('GET');
    programasUsuarioAutenticado();
    $programaId = gramajesId(programasParametro('programaId', ''), 'programa');
    $programa = programasPorId($programaId);
    if (!$programa) programasFallar('El programa no existe', 404, 'programa_no_encontrado');
    if ((int)$programa['estado'] !== 1) programasFallar('El programa no está operativo', 409, 'programa_no_operativo');
    $modalidades = programasConsultar('SELECT pm.modalidadId AS id,pm.id AS programaModalidadId,m.codigo,m.nombre FROM PlaneacionProgramaModalidades pm INNER JOIN PlaneacionModalidadesAlimentarias m ON m.id=pm.modalidadId AND m.estado=1 WHERE pm.programaId=? AND pm.estado=1 AND pm.vigente=1 ORDER BY m.nombre', 'i', [$programaId]);
    $modalidadId = null;
    $grupos = [];
    if (array_key_exists('modalidadId', $_GET) || array_key_exists('modalidadId', programasEntrada())) {
        $modalidadId = gramajesId(programasParametro('modalidadId'), 'modalidad');
        gramajesContexto($programaId, $modalidadId);
        $grupos = array_map(function ($grupo) { return ['id' => (int)$grupo['id'], 'nombre' => $grupo['nombre']]; }, gramajesGrupos($programaId, $modalidadId));
    }
    $preparaciones = $modalidadId === null ? [] : programasConsultar('SELECT p.id,p.nombre,p.estado,COUNT(pp.productoId) AS productosAsociados FROM PlaneacionProgramaModalidadPreparaciones v INNER JOIN PlaneacionPreparaciones p ON p.id=v.preparacionId LEFT JOIN PlaneacionPreparacionesProductos pp ON pp.preparacionId=p.id WHERE v.programaModalidadId=? AND v.programaId=? AND v.modalidadId=? AND v.estado=1 AND v.vigente=1 GROUP BY p.id,p.nombre,p.estado ORDER BY p.nombre', 'iii', [gramajesContexto($programaId,$modalidadId)['programaModalidadId'],$programaId,$modalidadId]);
    foreach ($preparaciones as &$preparacion) { $preparacion = ['id'=>(int)$preparacion['id'],'nombre'=>$preparacion['nombre'],'productosAsociados'=>(int)$preparacion['productosAsociados'],'estado'=>(int)$preparacion['estado']]; }
    foreach ($modalidades as &$modalidad) { $modalidad = ['id'=>(int)$modalidad['id'],'programaModalidadId'=>(int)$modalidad['programaModalidadId'],'codigo'=>$modalidad['codigo'],'nombre'=>$modalidad['nombre']]; }
    programasResponder('si', 'Configuración de gramajes consultada correctamente', ['programa'=>$programa,'modalidadSeleccionadaId'=>$modalidadId,'modalidades'=>$modalidades,'gruposBeneficiarios'=>$grupos,'preparaciones'=>$preparaciones]);
} catch (Throwable $e) { programasManejarError($e, 'No fue posible consultar la configuración de gramajes'); }
?>
