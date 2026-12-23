# RM-04 — Fase 3: servicios PHP

Los servicios se ubican en `servicesPae/PlaneacionAlimentaria/Programas` y reutilizan la conexión, autenticación Bearer, respuestas JSON y permisos de Planeación existentes. Las mutaciones requieren `PLANEACION_ALIMENTARIA_GESTIONAR`.

| Ruta | Método | Responsabilidad |
| --- | --- | --- |
| `PlaneacionProgramaSedesModalidadesGruposListar.php` | GET | Sedes activamente vinculadas y su estado de configuración. |
| `PlaneacionProgramaSedesModalidadesGruposDatos.php` | GET | Jornadas, modalidades y grupos maestros disponibles. |
| `PlaneacionProgramaSedesModalidadesGruposDetalle.php` | GET | Configuración activa exclusivamente de una sede. |
| `PlaneacionProgramaSedesModalidadesGruposGuardar.php` | POST | Guarda, sin duplicar, jornadas, modalidad y grupos de una sede. |
| `PlaneacionProgramaSedesModalidadesGruposRetirar.php` | POST | Retira un grupo o una jornada con cierre histórico. |
| `PlaneacionProgramaSedesModalidadesGruposHistorial.php` | GET | Versiones activas e históricas de la sede. |

## Contratos

Todos responden con `rpta`, `mensaje`, `data` y, ante error funcional, `tipoError`.

Consultas: `?programaId=5` para listado y datos; `?programaId=5&sedeId=1` para detalle e historial. El detalle operativo se limita al `programaSedeId` vigente; el historial conserva las asociaciones de vínculos anteriores.

Guardar recibe la configuración deseada por sede:

```json
{
  "programaId": 5,
  "sedeId": 1,
  "programaSedeId": 31,
  "jornadas": [{
    "jornadaId": 1,
    "modalidadId": 2,
    "vigenciaDesde": "2030-01-01",
    "vigenciaHasta": null,
    "grupos": [
      {"grupoBeneficiarioId": 2, "rangos": [{"edadMinima": 0, "edadMaxima": 5}]}
    ]
  }]
}
```

`rangos` es obligatorio solo al crear una configuración nutricional global por primera vez. Cuando ésta ya existe puede omitirse; si se incluye, debe coincidir exactamente. Así una modificación de sede nunca altera una configuración nutricional compartida.

Retirar recibe `programaId`, `sedeId`, `programaSedeId`, `tipo` (`GRUPO` o `JORNADA`), `asociacionId` y `vigenciaHasta`. El cierre conserva la fila con `estado=0`, `vigente=NULL`, `cerradoAt`; las activas son siempre `estado=1`, `vigente=1`. No permite retirar el último grupo de una jornada activa: debe retirarse explícitamente la jornada completa.

`Datos` incorpora `configuracionesNutricionales` y `disponibilidadNutricional`. Cada elemento contiene `configuracionNutricionalId`, modalidad, grupo, rangos, vigencia y `requiereConfiguracionInicial`; React debe solicitar rangos solamente cuando ese indicador sea `true`.

## Reglas y dependencias pendientes

Las escrituras se ejecutan en una transacción y bloquean programa, vínculo vigente de sede, jornada y asociaciones activas. Una segunda modalidad activa para la misma sede/jornada queda impedida por validación y por `uq_PPSJM_jornada_activa`. Un grupo repetido en la misma jornada se rechaza; puede repetirse entre jornadas o sedes. Las vigencias operativas se validan contra programa, jornada y configuración nutricional. Si cambian fecha o modalidad se cierra la versión anterior el día inmediatamente anterior al inicio de la siguiente, evitando solapamientos inclusivos y sin cron.

No se crean coberturas. Si el retiro afecta un grupo referenciado por `PlaneacionCoberturas`, se rechaza hasta la Fase 5. Los servicios de Coberturas, Menús/Gramajes y Ciclos todavía consultan el contexto nutricional global y deberán adaptarse para recibir la asociación operativa (`programaSedeJornadaModalidadId` y grupo) antes de habilitar sus escrituras.

La referencia DDL vigente es `03_Estructura.sql`; una vez terminadas y verificadas las pruebas locales, el volcado estructural local se incorpora como referencia de esquema aplicada.
