<?php
declare(strict_types=1);
require_once __DIR__ . '/PlaneacionIngredientesIntegralesHelper.php';
try { programasValidarMetodo('GET'); programasUsuarioAutenticado(); $id = ingredientesId(programasParametro('productoId', ''), 'producto', 2147483647); $producto = integralProductoPorId($id); if (!$producto) programasFallar('El producto comercial no existe', 404, 'producto_no_encontrado'); programasResponder('si', 'Producto comercial consultado correctamente', $producto); } catch (Throwable $error) { programasManejarError($error, 'No fue posible consultar el producto comercial'); }
?>
