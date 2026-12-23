<?php
require_once __DIR__ . '/PlaneacionInstitucionesHelper.php';
try { programasValidarMetodo('GET'); programasUsuarioAutenticado(); $institucion = institucionesPorId(institucionesId('idInstitucion')); if (!$institucion) programasFallar('La institucion no existe', 404, 'institucion_no_encontrada'); programasResponder('si', 'Institucion consultada correctamente', $institucion); } catch (Throwable $error) { institucionesResponderError($error, 'No fue posible consultar la institucion'); }
?>
