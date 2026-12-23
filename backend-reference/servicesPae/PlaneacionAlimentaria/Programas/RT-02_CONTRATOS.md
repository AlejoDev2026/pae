# RT-02 — Contratos de servicios de rutas

Todos los servicios usan Bearer Token, requieren `PLANEACION_ALIMENTARIA_GESTIONAR` y responden JSON institucional. Las mutaciones usan transacción, bloquean el programa y no realizan actualizaciones parciales.

| Servicio | Método | Parámetros | Regla principal |
|---|---|---|---|
| `PlaneacionRutasListar.php` | GET | `programaId`; `q`, `estado` | Rutas e indicadores sin efecto de filtros. |
| `PlaneacionRutasGuardar.php` | POST | `programaId`, `codigo`, `nombre`; `descripcion`, `rutaId` | Código único por programa; no cambia asociaciones. |
| `PlaneacionRutasEstado.php` | POST | `programaId`, `rutaId`, `estado` | No inactiva rutas con sedes vigentes. |
| `PlaneacionRutasSedesListar.php` | GET | `programaId`, `rutaId`; `q` | Disponibles, asociadas, otras rutas y obsoletas. |
| `PlaneacionRutasSedesAsociar.php` | POST | `programaId`, `rutaId`, `programaSedeIds[]` | Asociación múltiple atómica. |
| `PlaneacionRutasSedesTrasladar.php` | POST | `programaId`, `rutaOrigenId`, `rutaDestinoId`, `asociaciones:[{asociacionId}]`, `motivo` | Retiro lógico e inserción histórica nueva. |
| `PlaneacionRutasSedesRetirar.php` | POST | `programaId`, `asociacionIds[]`, `motivo` | Retiro lógico, con fecha, usuario y motivo. |

Ejemplos: `{"programaId":5,"codigo":"R-01","nombre":"Ruta norte"}` y `{"programaId":5,"rutaId":12,"programaSedeIds":[41,42]}`. Errores funcionales usan 401, 403, 404, 409 o 422 e incluyen `rpta:"no"` y `tipoError`.

## Integración pendiente con desvinculaciones

`PlaneacionProgramaSedesDesvincular.php` e `PlaneacionProgramaInstitucionesDesvincular.php` hoy no retiran asociaciones de ruta. La integración mínima propuesta —pendiente de aprobación— es retirar lógicamente las asociaciones dentro de sus transacciones, después de los bloqueos actuales, usando motivo institucional. RT-02 detecta esas asociaciones obsoletas, las excluye de indicadores operativos y permite regularizarlas explícitamente; no modifica los servicios existentes.
