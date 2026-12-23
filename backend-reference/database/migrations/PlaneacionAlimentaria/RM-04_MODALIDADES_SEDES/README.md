# RM-04 — Modalidades y grupos por sede

## Propósito

Separa la configuración **operativa** por sede de la configuración nutricional
global existente. Conserva `PlaneacionProgramaModalidades`,
`PlaneacionProgramaModalidadGruposBeneficiarios` y sus rangos de edad como el
contexto nutricional reutilizable por programa/modalidad.

El nuevo modelo es:

```text
PlaneacionProgramaSedes
  -> PlaneacionProgramaSedesJornadasModalidades
       -> PlaneacionProgramaSedeJornadaModalidadGrupos
            -> PlaneacionCoberturas
```

`PlaneacionJornadasAlimentarias` es un catálogo propio de Planeación. No usa
`JornadasDespacho` ni ninguna estructura de Despachos.

## Archivos y orden obligatorio

1. `01_VerificacionesPrevias.sql` — solo lectura. Complete los `programaId`
   autorizados en la tabla temporal y guarde el resultado.
2. Respalde `accionpo_pae`, incluyendo `SHOW CREATE TABLE` de las tablas que
   el primer script enumera.
3. `02_LimpiezaControlada.sql` — DML transaccional y limitado a esos programas.
   No continuar si su salida no informa `COMMIT`.
4. `03_Estructura.sql` — DDL aditivo y adaptación de Coberturas vacías.
5. `04_DatosIniciales.sql` — inserta AM, PM y Jornada única de forma idempotente.
6. `05_VerificacionesPosteriores.sql` — solo lectura; todas las consultas de
   inconsistencia deben devolver cero filas.

`06_Reversion.sql` no es una limpieza de datos: queda deshabilitado por defecto
y solo sirve dentro de una ventana controlada, antes de publicar consumidores
nuevos y con las nuevas tablas vacías.

## Decisiones de diseño

- Una jornada activa aparece una sola vez por vínculo `PlaneacionProgramaSedes`.
  Por tanto, cada jornada tiene exactamente una modalidad activa por sede.
- Un grupo operativo referencia una configuración nutricional existente
  (`programaModalidadGrupoId`); no duplica rangos de edad ni gramajes.
- Coberturas conserva sus campos de lectura `programaId`, `sedeId`,
  `modalidadId` y `grupoBeneficiarioId`, y gana las claves del contexto
  operativo. La nueva llave única incluye jornada.
- Los servicios deberán validar estado y vigencia por fecha. Las restricciones
  SQL evitan incoherencias referenciales y duplicados activos; no sustituyen
  esa validación funcional.

## Alcance de la limpieza

El script 02 elimina únicamente configuraciones de Ficha Técnica de los
programas escritos explícitamente por el operador: rutas de distribución,
vínculos programa-sede/institución, modalidades, grupos/rangos, coberturas,
menús, ciclos, calendario, gramajes y confirmaciones. Conserva programas,
catálogos maestros, territorios, instituciones, sedes, ingredientes,
preparaciones maestras y datos ajenos a Planeación.

No se ejecutó ningún archivo de esta carpeta durante su creación.

## Correcciones RM-04

- `01` ahora informa motores, todos los conteos de limpieza, contratos de
  columnas/índices/FKs y coberturas ajenas que impedirían el DDL global.
- `02` usa un único procedimiento: valida antes de abrir la transacción, tiene
  `EXIT HANDLER FOR SQLEXCEPTION`, ejecuta `ROLLBACK` y propaga el error. Ningún
  `DELETE` queda fuera de esa unidad protegida.
- `03` verifica índices padres con orden exacto, motores InnoDB y la llave
  existente de Coberturas antes del primer `CREATE`/`ALTER`.
- La unicidad del grupo operativo es
  `(programaSedeJornadaModalidadId, grupoBeneficiarioId, vigente)`: una versión
  nutricional distinta no permite duplicar un grupo lógico. Sí puede aparecer
  en otra jornada o en otra sede.
- `03` agrega, solo si no existe una llave única equivalente, el índice soporte
  `uq_PlaneacionProgramaSedes_id_programa_sede (id, programaId, sedeId)`. Es
  necesario para la FK compuesta operativa; no instala RT-01 ni tablas de rutas.
  `06` lo retira al revertir la estructura, bajo sus mismas protecciones.

## Vigencias, cobertura y servicios futuros

Los servicios deberán trabajar en transacción y con bloqueos `FOR UPDATE`:

1. Validar que programa, vínculo programa-sede, jornada, modalidad y grupo
   nutricional estén operativos.
2. Exigir `vigenciaDesde` dentro de la vigencia de los padres y que no se
   superponga con la versión activa del mismo contexto. SQL protege
   estados y duplicados; la comparación de intervalos corresponde al servicio.
3. Al sustituir una versión operativa de grupo, cerrar la anterior
   (`estado=0`, `vigente=NULL`, `cerradoAt`) y crear la nueva. La cobertura no
   se duplica: se actualiza contra su versión optimista, registra el evento en
   `PlaneacionCoberturasHistorial` y conserva el identificador de configuración
   que originó cada evento. Si la cobertura debe cambiar de grupo operativo,
   el servicio crea una nueva revisión de historial dentro de la misma
   transacción; no borra el evento anterior.

## Casos de prueba posteriores a la implementación de servicios

1. En una sede, asociar AM y PM con la misma modalidad y el mismo grupo:
   ambas asociaciones y sus coberturas deben permitirse.
2. En dos sedes, asociar el mismo grupo en AM: debe permitirse.
3. En una sede/jornada/modalidad, intentar asociar dos veces el mismo grupo,
   incluso con otra `programaModalidadGrupoId`: debe rechazarse.
4. Configurar grupos distintos en dos sedes: una sede no debe crear ni alterar
   configuraciones de la otra.
5. Intentar cobertura sin grupo operativo vigente o con versión concurrente
   desactualizada: debe rechazarse sin crear historial parcial.

## Recuperación y reversión

DDL no participa en una transacción única. Ante fallo parcial de `03`, detener
las escrituras, no repetir el archivo, capturar `SHOW CREATE TABLE` y ejecutar
`05` para identificar el último paso aplicado. La **reversión estructural**
solo se permite con `06`, autorización explícita, tablas nuevas vacías y sin
consumidores externos. La **recuperación de datos** es independiente: se hace
restaurando el respaldo lógico validado previo a `02`; `06` no repone datos.

## Entorno local autorizado

Validar únicamente en XAMPP local con `PAE_TESTING=1`, host `localhost`, puerto
`3306`, base `accionpo_pae` y usuario `pae_local`. La contraseña se recibe por
variables de proceso. Verificar `SELECT VERSION()` en `01`; los scripts usan
MariaDB/MySQL con InnoDB, `SIGNAL`, procedimientos, `CHECK` y `PREPARE`,
compatibles con el motor local/producción de referencia, no con PHP.
# Implementacion posterior: Fase 3

La implementacion PHP que consume esta estructura esta documentada en
`FASE_3_SERVICIOS_PHP.md`. La referencia estructural generada contra XAMPP
local tras aplicar y validar RM-04 se conserva en
`07_ReferenciaEstructuraLocal_RM04.sql`; contiene solo DDL de las tablas
afectadas, no datos de prueba ni credenciales.

