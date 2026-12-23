# CAL-02 — Servicios del Calendario Alimentario

Servicios: `PlaneacionCalendarioListar.php`, `PlaneacionCalendarioMenusDisponibles.php`, `PlaneacionCalendarioDetalle.php`, `PlaneacionCalendarioGuardar.php`, `PlaneacionCalendarioRetirar.php`, `PlaneacionCalendarioMover.php` y `PlaneacionCalendarioHistorial.php`.

Todos requieren Bearer autenticado, permiso de Planeación Alimentaria y `programaId`. Las consultas usan `GET`; las escrituras usan `POST` JSON. Las respuestas siguen `{rpta,mensaje,data}` y los conflictos de concurrencia responden HTTP 409.

Ejemplos: `Listar?programaId=3&modalidadId=2&fechaDesde=2027-01-01&fechaHasta=2027-01-31`; `Guardar` recibe `{programaId,modalidadId,menuModalidadId,fecha,programacionIdEsperada,motivo}`; `Retirar` recibe `{programaId,programacionId,motivo}`; `Mover` recibe `{programaId,programacionId,fechaDestino,programacionDestinoIdEsperada,motivo}`.

Disponibilidad: `disponibleOperativamente` y `disponibleProgramacion` solo dependen del programa activo, fecha dentro de su vigencia, modalidad del catálogo activa, asociación programa-modalidad activa/vigente, menú activo y asociación menú-modalidad activa/vigente. Cada valor se verifica explícitamente; un estado ausente o nulo nunca se interpreta como activo. Gramajes, ingredientes, preparaciones y confirmaciones no bloquean la programación: se expresan mediante `estadoConfiguracion`, `requiereRevision` y `motivosRevision`.

Estados devueltos: `CONFIRMADA`, `PENDIENTE_CONFIGURACION`, `PENDIENTE_CONFIRMACION`, `REQUIERE_RECONFIRMACION` y `NO_DISPONIBLE`. Un menú sin preparaciones devuelve `PENDIENTE_CONFIGURACION`. La última confirmación histórica se compara con la revisión de la fecha solicitada; por ello no se reutiliza una confirmación entre fechas con grupos aplicables distintos.

Códigos funcionales principales: `fecha_fuera_vigencia_programa`, `modalidad_no_operativa`, `menu_no_disponible`, `contexto_invalido`, `conflicto_programacion`, `programacion_no_vigente` y `programacion_duplicada`. Las excepciones técnicas no se convierten en indicadores y llegan al manejador institucional.

## Pruebas ejecutadas contra hosting (F12)

Las operaciones principales de los ocho servicios publicados se validaron contra el hosting con una sesión autenticada: autenticación, consultas mensuales, validación de vigencias, menús disponibles y búsqueda, programación con configuraciones pendientes, prevención de duplicados, reemplazos, traslados, retiros, historial, auditoría y solicitudes simultáneas desde la misma sesión. Las programaciones creadas para estas pruebas fueron retiradas lógicamente.

También se ejecutó lint con PHP 7.2.34 y revisión estática de parámetros de búsqueda, disponibilidad y bloqueo operativo.

## Validaciones complementarias pendientes

Permanecen por documentar con evidencia específica: calendario vacío, todos los estados visuales de configuración, asociaciones históricas, autenticación y permisos por rol, confirmaciones invalidadas, casos límite de rango y errores técnicos controlados. Estas verificaciones no implican modificar servicios ya publicados.
