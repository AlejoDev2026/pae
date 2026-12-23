# RM-03.05 — paquete y orden de despliegue

Estado: **LISTO PARA AUTORIZACIÓN DE MIGRACIÓN Y DESPLIEGUE**. No habilita una
operación de producción sin autorización expresa.

## Migraciones

No hay migraciones RM-02 pendientes para este despliegue. La verificación
directa de producción confirmó MariaDB 11.4.13, las cuatro tablas RM-02, las
seis restricciones CHECK, índices, claves foráneas y `menuModalidadId` con su
FK de ciclos. Tampoco hay menús, gramajes ni ciclos históricos pendientes.

**No ejecutar** `2026-12-10_RM-02_02_estructura.sql` ni
`2026-12-10_RM-02_03_migracion_datos.sql`. Los scripts RM-02 se conservan como
trazabilidad y recuperación histórica, no como parte de este paquete.

## Archivos PHP a desplegar

Destino: `servicesPae/PlaneacionAlimentaria/Programas/`.

- `PlaneacionProgramasHelper.php`
- `PlaneacionMenuGramajesHelper.php`
- `PlaneacionMenuConfirmacionesHelper.php`
- `PlaneacionMenuPreparacionGramajesMatriz.php`
- `PlaneacionMenuPreparacionGramajesGuardar.php`
- `PlaneacionMenuPreparacionRevision.php`
- `PlaneacionMenuPreparacionConfirmar.php`
- `PlaneacionMenuPreparacionConfirmacionAnular.php`
- `PlaneacionMenuPreparacionConfirmacionDetalle.php`
- `PlaneacionMenuPreparacionConfirmacionesHistorial.php`
- `PlaneacionMenuPreparacionIngredientesAgregar.php`
- `PlaneacionMenuPreparacionIngredientesRetirar.php`
- `PlaneacionMenuIndicadores.php`
- `PlaneacionCicloGuardar.php`

No incluir `backend-reference/database/tests/`, el XML DPAPI ni `conexion.php`.

## Frontend, compatibilidad y exclusiones

No se requiere publicar React: `menusCiclosService.js` ya consume
`PlaneacionCicloGuardar.php` con el contrato vigente y RM-03.05 no modifica
rutas, props ni contratos públicos del frontend. Los PHP definitivos son
compatibles con PHP 8.4.28: usan sintaxis y extensiones estándar ya presentes
en el servicio (`mysqli`, JSON y funciones de fecha), sin dependencias nuevas.

Excluir `conexion.php`, configuraciones locales, XML DPAPI, credenciales,
fixtures y cualquier herramienta bajo `backend-reference/database/tests/`.

## Respaldo y reversión de archivos

Antes de publicar, respaldar los archivos PHP listados y registrar sus hashes.
Si falla una prueba posterior, restaurar exactamente esos archivos; no hay DDL
ni DML de reversión aplicable en este despliegue.

## Verificación posterior

1. Ejecutar RM-02.04 sin hallazgos estructurales.
2. Con sesión administradora, consultar matriz y revisión de una preparación.
3. Confirmar una configuración completa y repetir la confirmación.
4. Validar un cambio con hash obsoleto y verificar que no modifica datos.
5. Comprobar rechazo de un usuario sin permiso y bloqueo con ciclo activo.
6. Revisar historial: hash, instantánea, anulación y auditoría.

## Compatibilidad real PHP 7.2.34

El aplicativo objetivo usa PHP 7.2.34 bajo LiteSpeed. El intérprete de validación es `E:\herramientas\php-7.2.34\php.exe`. El archivo `PlaneacionMenuPreparacionGramajesGuardar.php` aprobado corresponde al adjunto corregido, usa una función anónima compatible y superó lint; la matriz local RM-03.05 aprobó con hash `a9300ffd657e633867b81abe56228027a2c3de64e3b52945b387d3b79f71a228`.
