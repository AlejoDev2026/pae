<?php
require_once __DIR__ . '/PlaneacionInstitucionesHelper.php';
try { programasValidarMetodo('GET'); programasUsuarioAutenticado(); $filas = programasConsultar('SELECT id, codigoDane, nombre FROM PlaneacionDepartamentos WHERE estado = 1 ORDER BY nombre'); programasResponder('si', 'Departamentos consultados correctamente', array_map(function ($fila) { return ['id' => (int)$fila['id'], 'codigoDane' => $fila['codigoDane'], 'nombre' => $fila['nombre']]; }, $filas)); } catch (Throwable $error) { institucionesResponderError($error, 'No fue posible consultar los departamentos'); }
?>
