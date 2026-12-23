# Bloque 1 — Etapas 9 y 10 — entrega técnica 1

Esta entrega corresponde al registro inicial del backend de menús y ciclos.
El estado definitivo de la Etapa 10 ya está desplegado y validado; consultar
`DESPLIEGUE_PLANEACION_MENUS_CICLOS.md` para el resultado de producción.

## Servicios de menús

- `PlaneacionMenusListar.php` — `GET programaId, modalidadId, q?`; retorna los menús del contexto y `totalPreparaciones`.
- `PlaneacionMenuDetalle.php` — `GET menuId`; retorna `menu` y sus `preparaciones` vigentes.
- `PlaneacionMenuPreparacionesDisponibles.php` — `GET programaId, modalidadId, q?`; retorna preparaciones activas vinculadas al ciclo vigente de la modalidad.
- `PlaneacionMenuGuardar.php` — `POST { programaId, modalidadId, menuId?, nombre, descripcion?, preparacionIds: number[] }`; retorna `{ menuId }`.
- `PlaneacionMenuCambiarEstado.php` — `POST { menuId, estado: 0|1 }`; retorna el estado aplicado.

## Servicios de ciclos

- `PlaneacionCiclosListar.php` — `GET programaId, modalidadId`; retorna ciclos y posiciones vigentes.
- `PlaneacionCicloDetalle.php` — `GET cicloId`; retorna `ciclo` y `posiciones` ordenadas.
- `PlaneacionCicloMenusDisponibles.php` — `GET programaId, modalidadId`; retorna menús activos del contexto.
- `PlaneacionCicloGuardar.php` — `POST { programaId, modalidadId, cicloId?, nombre, descripcion?, duracion, posiciones: [{ posicion, menuId }] }`; retorna `{ cicloId }`.
- `PlaneacionCicloCambiarEstado.php` — `POST { cicloId, estado: 0|1 }`.
- `PlaneacionCicloEstablecerGeneral.php` — se conserva temporalmente y responde HTTP `410 Gone`; la clasificación de ciclos fue retirada.

Todas las respuestas usan el envoltorio existente: `rpta`, `mensaje`, `data` y, cuando corresponde, `contexto` como propiedad superior. Los errores funcionales conservan código HTTP y `tipoError` mediante el manejador compartido.

## Integridad

- El helper valida programa, modalidad y ciclo vigente con bloqueo `FOR UPDATE` durante escritura.
- Las preparaciones deben estar activas y vinculadas a la misma modalidad; los menús deben ser activos y del mismo contexto.
- Las ediciones conservan historia: asociaciones retiradas pasan a `estado=0`, `vigente=NULL`, sin borrado físico.
- No se puede inactivar un menú usado por un ciclo activo.
- Se permiten múltiples ciclos activos en un mismo contexto programa-modalidad.
- No se aplican restricciones nuevas sobre gramajes: siguen siendo editables independientemente de menús y ciclos.
- Las claves de contexto permiten que una etapa posterior relacione ciclos con rutas normales o especiales por programa-modalidad, sin acoplar todavía logística.
- Los indicadores derivados de configuración no alteran el estado administrativo: gramajes pendientes no inactivan un menú ni un ciclo.

## Estado definitivo de la Etapa 10

- Se eliminó la clasificación `GENERAL` y `ALTERNATIVO` mediante la migración
  ejecutada en producción.
- Los ciclos son plantillas opcionales, con nombre, duración, descripción,
  estado y menús asignados por día; los menús pueden repetirse.
- Las asociaciones históricas se conservan.
- El calendario alimentario será posteriormente la fuente definitiva de la
  programación y de los cálculos de despachos.
- Las 13 pruebas funcionales F12 y la interfaz React fueron aprobadas por el
  usuario.

## Permisos

El mecanismo reutilizable `exigirPermiso()` existe, pero las migraciones de permisos revisadas no definen un código de permiso para administrar o consultar menús y ciclos de Planeación Alimentaria. No se agregó uno por no inventar identificadores ni modificar globalmente autenticación. Debe definirse y asignarse el código aprobado antes del despliegue; mientras tanto estos servicios conservan el mismo control de sesión aplicado por los demás servicios de Planeación.
