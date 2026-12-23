# RM-04 — edición de rangos nutricionales: requisito pendiente de servicio

## Hallazgo

`PlaneacionProgramaSedesModalidadesGruposDatos.php` entrega los rangos reales
de cada configuración nutricional en `configuracionesNutricionales` y en
`disponibilidadNutricional`. El detalle operativo por sede entrega
`programaModalidadGrupoId`, por lo que React puede enlazar ambos contratos y
mostrar los grados registrados, incluidos varios intervalos.

Sin embargo, el servicio publicado
`PlaneacionProgramaSedesModalidadesGruposGuardar.php` delega en
`psmgNutricional()`. Cuando ya existe una configuración nutricional activa,
esa función compara los rangos recibidos contra los existentes y rechaza toda
diferencia con `409 configuracion_nutricional_compartida`.

No hay endpoint publicado que permita versionar esa configuración nutricional,
evaluar sus referencias operativas, cerrar su vigencia y crear una nueva sin
alterar sedes o jornadas que comparten el contexto. Por tanto, React no debe
intentar eludir esa validación ni enviar rangos parciales: podría provocar un
rechazo o afectar asociaciones de forma no controlada.

## Cambio de backend requerido antes de habilitar edición

Debe diseñarse y probarse un servicio transaccional de versionamiento
nutricional que:

1. bloquee la configuración nutricional y sus asociaciones operativas;
2. informe cuántas sedes y jornadas activas la comparten;
3. solicite confirmación explícita y fecha efectiva;
4. cierre y cree versiones sin solapar vigencias;
5. preserve todos los rangos (`edadMinima`, `edadMaxima`), historial y
   referencias; y
6. rechace cambios cuando existan Coberturas u otras dependencias que no se
   hayan adaptado a RM-04.

Archivos que previsiblemente requerirán publicación cuando ese diseño sea
aprobado:

- `PlaneacionProgramaSedesModalidadesGruposGuardar.php`
- `PlaneacionProgramaSedesModalidadesGruposHelper.php`
- un nuevo endpoint específico de versionamiento nutricional, si se aprueba.

No se propone SQL ni se modifica PHP con este hallazgo.
