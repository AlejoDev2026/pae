# CAL-08 — Varios menús por fecha

Esta migración cambia únicamente la unicidad operativa de `PlaneacionProgramaCalendarioMenus`: de una programación vigente por programa/modalidad/fecha a una por programa/modalidad/fecha/menú. No inserta, actualiza ni elimina programaciones; preserva tanto las vigentes como el historial.

## Orden coordinado de publicación

1. Publicar primero los servicios PHP CAL-08 y el frontend que envían `operacion: AGREGAR|REEMPLAZAR` y no envían `programacionDestinoIdEsperada`.
2. Mantener una ventana de mantenimiento que bloquee escrituras del calendario hasta que todas las instancias de aplicación tengan esa versión. Las versiones CAL-02 no son compatibles: omiten la operación o pretenden reemplazar al mover.
3. Ejecutar `CAL-08.01_VerificacionesPrevias.sql` y aprobar los resultados.
4. Ejecutar `CAL-08.02_MigrarUnicidad.sql` una sola vez y después `CAL-08.03_VerificacionesPosteriores.sql`.
5. Habilitar escrituras y probar altas de menús iguales/diferentes, reemplazo, retiro y traslado concurrente.

La reversión (`CAL-08.04_Reversion.sql`) no elimina registros. Solo puede restaurar la llave anterior si no existen fechas con más de un menú vigente; está deshabilitada de forma predeterminada.
