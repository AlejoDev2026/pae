<?php
require_once __DIR__ . '/PlaneacionInstitucionesHelper.php';
try { programasValidarMetodo('GET'); programasUsuarioAutenticado(); $departamentoId = institucionesId('departamentoId'); $filas = programasConsultar('SELECT id, codigoDane, nombre FROM PlaneacionMunicipios WHERE departamentoId = ? AND estado = 1 ORDER BY nombre', 'i', [$departamentoId]); programasResponder('si', 'Municipios consultados correctamente', array_map(function ($fila) { return ['id' => (int)$fila['id'], 'codigoDane' => $fila['codigoDane'], 'nombre' => $fila['nombre']]; }, $filas)); } catch (Throwable $error) { institucionesResponderError($error, 'No fue posible consultar los municipios'); }
?>
