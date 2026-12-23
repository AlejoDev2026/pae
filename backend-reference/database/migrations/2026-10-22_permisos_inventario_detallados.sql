START TRANSACTION;

INSERT INTO Permisos (codigo, modulo, accion, nombre, descripcion) VALUES
('inventario.catalogos.bodegas', 'inventario.catalogos', 'administrar', 'Administrar bodegas', 'Acceso a Bodegas.'),
('inventario.catalogos.ubicaciones', 'inventario.catalogos', 'administrar', 'Administrar ubicaciones', 'Acceso a Ubicaciones.'),
('inventario.catalogos.tipos_producto', 'inventario.catalogos', 'administrar', 'Administrar tipos de producto', 'Acceso a Tipos de producto.'),
('inventario.catalogos.productos', 'inventario.catalogos', 'administrar', 'Administrar productos', 'Acceso a Productos.'),
('inventario.catalogos.embalajes', 'inventario.catalogos', 'administrar', 'Administrar embalajes', 'Acceso a Embalajes.'),
('inventario.catalogos.codigos_barras', 'inventario.catalogos', 'administrar', 'Administrar códigos de barras', 'Acceso a Códigos de barras.'),
('inventario.entradas.ver', 'inventario.operacion', 'ver', 'Consultar entradas de inventario', 'Consulta el listado y detalle de entradas de inventario.'),
('inventario.entradas.gestionar', 'inventario.operacion', 'gestionar', 'Gestionar entradas de inventario', 'Crea, edita borradores y finaliza entradas de inventario.'),
('inventario.operacion.inicial', 'inventario.operacion', 'gestionar', 'Gestionar inventario inicial', 'Acceso a Inventario inicial.'),
('inventario.operacion.salidas', 'inventario.operacion', 'gestionar', 'Gestionar salidas', 'Acceso a Salidas.'),
('inventario.operacion.traslados', 'inventario.operacion', 'gestionar', 'Gestionar traslados', 'Acceso a Traslados.'),
('inventario.operacion.ajustes', 'inventario.operacion', 'gestionar', 'Gestionar ajustes', 'Acceso a Ajustes de inventario.'),
('inventario.control.existencias', 'inventario.control', 'ver', 'Consultar existencias', 'Acceso a Existencias y saldos.'),
('inventario.control.lotes', 'inventario.control', 'ver', 'Consultar lotes', 'Acceso a Lotes y vencimientos.'),
('inventario.control.kardex', 'inventario.control', 'ver', 'Consultar kardex', 'Acceso a Movimientos y kardex.'),
('conteos.administrar', 'inventario.control', 'administrar', 'Administrar conteos físicos', 'Crea, analiza, exporta y finaliza conteos físicos.'),
('conteos.ejecutar', 'inventario.control', 'ejecutar', 'Ejecutar conteos físicos', 'Registra y envía conteos físicos asignados.'),
('inventario.configuracion.tipos_documento', 'inventario.configuracion', 'administrar', 'Administrar tipos de documento', 'Acceso a Tipos de documento.'),
('inventario.configuracion.operadores', 'inventario.configuracion', 'administrar', 'Administrar operadores', 'Acceso a Operadores.')
ON DUPLICATE KEY UPDATE
    modulo = VALUES(modulo),
    accion = VALUES(accion),
    nombre = VALUES(nombre),
    descripcion = VALUES(descripcion),
    estado = 1;

INSERT IGNORE INTO RolesPermisos (idRol, idPermiso)
SELECT 2, id FROM Permisos
WHERE codigo LIKE 'inventario.catalogos.%'
   OR codigo LIKE 'inventario.entradas.%'
   OR codigo LIKE 'inventario.operacion.%'
   OR codigo LIKE 'inventario.control.%'
   OR codigo IN ('conteos.administrar', 'conteos.ejecutar')
   OR codigo LIKE 'inventario.configuracion.%';

INSERT IGNORE INTO RolesPermisos (idRol, idPermiso)
SELECT 3, id FROM Permisos WHERE codigo IN ('inventario.operacion.inicial', 'inventario.operacion.salidas', 'inventario.operacion.traslados', 'inventario.control.existencias', 'inventario.control.lotes', 'inventario.control.kardex', 'conteos.ejecutar');

COMMIT;
