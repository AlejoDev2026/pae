# RT-02 — Matriz de pruebas pendiente de ejecución funcional

| Caso | Evidencia esperada |
|---|---|
| Crear y editar ruta | 201/200, auditoría y programa inalterable. |
| Código duplicado / mismo código en otro programa | 409 en el mismo programa; éxito en otro. |
| Asociación individual y múltiple | Todas las filas creadas o ninguna. |
| Sede ajena, inactiva o duplicada | 409 con conflictos, sin inserciones parciales. |
| Traslado y retiro | Historial retirado con motivo/usuario/fecha y nueva asociación vigente. |
| Reasociación | Nueva fila vigente después del retiro. |
| Inactivar ruta | Éxito vacía; 409 y número de sedes si conserva asociaciones. |
| Concurrencia | Dos asociaciones/traslados simultáneos dejan una única asociación vigente. |
| Sesión y permiso | 401 sin token; 403 sin permiso; éxito con permiso. |
| Historial | El listado operativo no cuenta asociaciones obsoletas; se pueden retirar. |

Ejecución realizada en esta entrega: lint de los ocho archivos con PHP 8 local y
con PHP 7.2.34. No se ejecutaron pruebas funcionales contra MySQL ni se alteraron
datos locales o de producción.
