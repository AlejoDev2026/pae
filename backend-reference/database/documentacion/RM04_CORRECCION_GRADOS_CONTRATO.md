# RM-04 — Corrección directa de grados nutricionales

## Archivos PHP para publicar

Destino: `servicesPae/PlaneacionAlimentaria/Programas/`.

- Modificado: `PlaneacionProgramasHelper.php`
- Nuevo: `PlaneacionProgramaModalidadGrupoRangosDetalle.php`
- Nuevo: `PlaneacionProgramaModalidadGrupoRangosGuardar.php`

No hay migración SQL ni cambios de estructura.

## Contratos

### Consulta

`GET PlaneacionProgramaModalidadGrupoRangosDetalle.php?programaId={id}&configuracionNutricionalId={id}`

Devuelve `rangos`, conteos de asociaciones activas por sede/jornada, historial,
coberturas y gramajes. `requiereConfirmacionCompartida` es verdadero cuando
hay más de una asociación operativa activa. `bloqueada` es verdadero si hay
historial, coberturas o gramajes.

### Guardado

`POST PlaneacionProgramaModalidadGrupoRangosGuardar.php`

```json
{
  "programaId": 5,
  "configuracionNutricionalId": 12,
  "rangos": [
    {"edadMinima": 0, "edadMaxima": 5},
    {"edadMinima": 6, "edadMaxima": 10}
  ],
  "confirmarCompartida": true
}
```

El servicio valida rangos, orden y ausencia de superposición; bloquea,
revalida dependencias dentro de la transacción, reemplaza los intervalos,
actualiza auditoría de la configuración y hace `COMMIT` solo al completar
todas las inserciones. Mantiene intacto el bloqueo
`configuracion_nutricional_compartida` del Guardar general RM-04.

## F12

1. Consultar Detalle y validar rangos/conteos en Response.
2. Con una asociación única y sin dependencias, guardar múltiples rangos y
   verificar POST, HTTP 200, JSON y recarga.
3. Con varias asociaciones activas, repetir sin confirmación: esperar 409
   `confirmacion_compartida_requerida`; confirmar y repetir.
4. Con historial, Coberturas o gramajes, esperar 409
   `rangos_requieren_versionamiento` y confirmar que no hubo cambios.
