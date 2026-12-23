-- Otorga al rol DESPACHOS (id 4) gestión completa, exclusivamente, de Entradas de inventario.
-- Es una migración incremental: puede ejecutarse con seguridad en bases donde
-- 2026-09-01_roles_permisos.sql ya fue aplicada.

START TRANSACTION;

INSERT INTO Permisos (codigo, modulo, accion, nombre, descripcion) VALUES
    ('inventario.entradas.ver', 'inventario.operacion', 'ver', 'Consultar entradas de inventario', 'Consulta el listado y detalle de entradas de inventario.'),
    ('inventario.entradas.gestionar', 'inventario.operacion', 'gestionar', 'Gestionar entradas de inventario', 'Crea, edita borradores y finaliza entradas de inventario.')
ON DUPLICATE KEY UPDATE
    modulo = VALUES(modulo),
    accion = VALUES(accion),
    nombre = VALUES(nombre),
    descripcion = VALUES(descripcion),
    estado = 1;

INSERT IGNORE INTO RolesPermisos (idRol, idPermiso)
SELECT roles.idRol, permisos.id
FROM (
    SELECT 2 AS idRol
    UNION ALL SELECT 3
    UNION ALL SELECT 4
) AS roles
CROSS JOIN Permisos AS permisos
WHERE permisos.codigo IN ('inventario.entradas.ver', 'inventario.entradas.gestionar')
  AND permisos.estado = 1;

COMMIT;
