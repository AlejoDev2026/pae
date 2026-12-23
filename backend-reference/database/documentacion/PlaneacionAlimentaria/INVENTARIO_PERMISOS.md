# Inventario de configuraciÃ³n de permisos

Fecha de referencia: 2026-10-26.  
Origen: archivos de esquema y migraciones locales; no se consultÃ³ ni modificÃ³ una base de datos real.

## Estructuras verificadas

- `Roles`: catÃ¡logo de roles, con `id`, `codigo`, `nombre`, `esAdministrador` y `estado`.
- `Permisos`: catÃ¡logo de permisos con identificador estable `codigo`, `modulo`, `accion`, nombre, descripciÃ³n y estado.
- `RolesPermisos`: relaciÃ³n muchos a muchos entre roles y permisos.
- `UsuariosPermisos`: sobrescrituras individuales por usuario con el campo `permitido`.
- `usuarios.rol`: relaciÃ³n hacia `Roles.id` introducida por la migraciÃ³n de roles.

## Roles de referencia

| Id | CÃ³digo | Nombre |
| --- | --- | --- |
| 1 | `ADMINISTRADOR` | Administrador |
| 2 | `INVENTARIO_ADMIN` | Inventario administrativo |
| 3 | `OPERATIVO_BODEGA` | Operativo de bodega |
| 4 | `DESPACHOS` | Despachos |
| 5 | `AUDITOR` | Consulta / AuditorÃ­a |

## CÃ³digos de permisos encontrados

- `dashboard.ver`, `usuarios.administrar`.
- `despachos.ver`, `despachos.gestionar`, `despachos.informes`.
- `compras.cargar`.
- `inventario.catalogos.*`, `inventario.entradas.*`, `inventario.operacion.*`, `inventario.control.*`, `inventario.configuracion.*`.
- `alistamiento.administrar`, `alistamiento.ejecutar`.
- `conteos.administrar`, `conteos.ejecutar`, `reportes.exportar`.

PlaneaciÃ³n Alimentaria no tiene permisos propios en esta etapa: el acceso temporal queda habilitado para cualquier sesiÃ³n PAE vÃ¡lida. No se crearon ni modificaron permisos.

## Consultas de verificaciÃ³n para ejecuciÃ³n futura autorizada y solo lectura

```sql
SELECT id, codigo, nombre, esAdministrador, estado
FROM Roles
ORDER BY id;

SELECT id, codigo, modulo, accion, nombre, estado
FROM Permisos
ORDER BY modulo, codigo;

SELECT rp.idRol, r.codigo AS rol, p.codigo AS permiso
FROM RolesPermisos rp
INNER JOIN Roles r ON r.id = rp.idRol
INNER JOIN Permisos p ON p.id = rp.idPermiso
ORDER BY r.id, p.codigo;

SELECT up.idUsuario, up.idPermiso, p.codigo AS permiso, up.permitido
FROM UsuariosPermisos up
INNER JOIN Permisos p ON p.id = up.idPermiso
ORDER BY up.idUsuario, p.codigo;
```

Fuentes: `backend-reference/database/migrations/2026-09-01_roles_permisos.sql`, `2026-10-22_permisos_personalizados_usuarios.sql`, `2026-10-22_permisos_inventario_detallados.sql` y `servicesPae/auth/permisos.php`.
