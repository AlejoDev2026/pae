-- Propuesta de permiso general de Planeación Alimentaria.
-- No asigna el permiso a perfiles no aprobados. El administrador lo recibe
-- por la regla existente que concede todos los permisos activos.
START TRANSACTION;

INSERT INTO Permisos (codigo,modulo,accion,nombre,descripcion,estado)
VALUES ('PLANEACION_ALIMENTARIA_GESTIONAR','planeacion_alimentaria','gestionar','Gestionar Planeación Alimentaria','Administra programas, modalidades, preparaciones, menús y ciclos alimentarios.',1)
ON DUPLICATE KEY UPDATE modulo=VALUES(modulo),accion=VALUES(accion),nombre=VALUES(nombre),descripcion=VALUES(descripcion),estado=1;

-- Asignaciones a roles no administrativos: pendientes de aprobación funcional.
-- Cuando se aprueben, usar RolesPermisos por código, sin identificadores fijos:
-- INSERT IGNORE INTO RolesPermisos (idRol,idPermiso)
-- SELECT r.id,p.id FROM Roles r CROSS JOIN Permisos p
-- WHERE r.codigo IN ('<ROL_APROBADO>') AND p.codigo='PLANEACION_ALIMENTARIA_GESTIONAR';

COMMIT;
