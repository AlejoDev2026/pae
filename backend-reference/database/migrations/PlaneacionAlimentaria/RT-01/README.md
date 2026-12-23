# RT-01 — Rutas de distribución por programa

Estado: ejecutado y validado en producción (MariaDB 11.4.14).

## Evidencia de ejecución

RT-01 fue ejecutada una sola vez sobre `accionpo_pae`. Las verificaciones previas,
la creación y las verificaciones posteriores aprobaron 1 precondición, 1 índice
de soporte, 2 tablas y 3 claves foráneas. El resultado posterior fue: 4
programas, 13 instituciones activas, 24 sedes activas, 0 rutas y 0 asociaciones.
No volver a ejecutar `RT-01.02_CrearEstructura.sql`.

## Relación existente confirmada

La unidad elegible para una ruta no es una sede global, sino un vínculo activo de `PlaneacionProgramaSedes`:

`PlaneacionProgramas` → `PlaneacionProgramaInstituciones` → `PlaneacionProgramaSedes` → `PlaneacionSedesEducativas`.

`PlaneacionProgramaSedes` conserva `programaId`, `institucionId`, `sedeId` y `programaInstitucionId`. Su FK compuesta hacia `PlaneacionProgramaInstituciones` preserva que institución y programa correspondan. La sede se relaciona históricamente con la institución mediante `PlaneacionSedesInstituciones`; las sedes e instituciones tienen sus estados propios y la sede contiene municipio, código DANE y zona.

La base local revisada tenía 5 programas, 13 vínculos activos programa–institución y 24 vínculos activos programa–sede. Los nombres y claves se tomaron de esa estructura, no de supuestos.

## Diseño RT-01

- `PlaneacionRutasDistribucion`: rutas normales por programa; código único dentro del programa, nombre, descripción opcional, estado y auditoría.
- `PlaneacionRutasDistribucionSedes`: historial lógico de asociaciones entre una ruta y el vínculo concreto `PlaneacionProgramaSedes`.
- La migración agrega `uq_PlaneacionProgramaSedes_id_programa_sede (id, programaId, sedeId)`. Es soporte referencial, sin datos ni cambio semántico: permite una FK compuesta desde la asociación para garantizar que programa y sede sean exactamente los del vínculo seleccionado.
- La asociación también tiene FK compuesta a `(rutaId, programaId)`. En conjunto, ambas FKs impiden persistir una sede de otro programa en una ruta.
- `uq_PRutasDistribucionSedes_activa (programaId, sedeId, vigente)` permite una sola asociación activa de una sede por programa —incluso si su vínculo de programa se recrea en el futuro— y deja historial al retirar (`estado = 0`, `vigente = NULL`, `retiradoAt` informado).

No se modifican `RutasDespacho`, `RutasAgrupadas`, `RutasAgrupadasColegios`, `DetalleRutaProducto`, el Calendario Alimentario ni los datos existentes.

## Orden de ejecución

1. Respaldar `accionpo_pae` mediante el proceso aprobado.
2. Ejecutar `RT-01.01_VerificacionesPrevias.sql`.
3. Revisar que se cumplan todas las condiciones del final del script.
4. Ejecutar una única vez `RT-01.02_CrearEstructura.sql`.
5. Ejecutar de inmediato `RT-01.03_VerificacionesPosteriores.sql`.

No ejecutar el archivo de creación dos veces. No usa `IF NOT EXISTS` para evitar ocultar una estructura previa incompatible.

## Protecciones preventivas

`RT-01.02` exige antes de cualquier DDL: base `accionpo_pae`, `FOREIGN_KEY_CHECKS = 1`, `CHECK_CONSTRAINT_CHECKS = 1`, inexistencia de ambas tablas destino e inexistencia del índice de soporte. También comprueba el tipo exacto `int(10) unsigned` de todas las columnas padre referenciadas. Todos los nombres de tablas y referencias FK están calificados con `accionpo_pae`. Cada `ALTER` o `CREATE` se ejecuta mediante `PREPARE` condicional y el siguiente paso exige la verificación estructural del anterior; si falla una condición, solo devuelve una consulta informativa.

El DDL de MariaDB realiza commits implícitos. Ante un fallo parcial no se debe repetir el archivo: detener escrituras, respaldar el estado, ejecutar `RT-01.03` para identificar lo creado y escalar la recuperación. `RT-01.04` solo puede usarse tras autorización explícita, con ambas tablas vacías y con la estructura exacta comprobada.

## Resultados esperados

- Dos tablas nuevas InnoDB, `utf8mb4_unicode_ci`, sin registros iniciales.
- Una ruta no puede repetir código dentro de su programa.
- Una sede vinculada al programa no puede tener dos rutas normales activas en ese mismo programa.
- No es posible asociar mediante FK una ruta de un programa con una sede vinculada a otro.
- La inactivación de una ruta con asociaciones activas se validará en RT-02, dentro de transacción; RT-01 no instala triggers ni altera la operación existente.

## Reversión

`RT-01.04_Reversion.sql` está deshabilitado con `@rt_autorizar_reversion := 0`. Solo puede habilitarse en una ventana controlada, con aprobación independiente, sin escrituras concurrentes y con ambas tablas sin registros. Si alguna condición falla, no ejecuta DDL.

La reversión elimina primero las asociaciones, luego las rutas y finalmente el índice de soporte agregado a `PlaneacionProgramaSedes`.

Antes de cualquier `DROP`, el script comprueba la autorización, base, controles FK, ambas tablas vacías, estructura, tipos/engine/collation, CHECK, claves foráneas, composición del índice de soporte y ausencia de FKs externas, incluso hacia el índice de soporte. Cada `DROP` o `ALTER` es condicional y exige la comprobación de la operación previa. No deshabilita controles referenciales ni elimina registros para permitir la reversión.

## Alcance de RT-02

Las FKs garantizan la pertenencia estructural al programa, pero no la disponibilidad operativa de una sede. Los servicios deberán validar en transacción: programa activo, ruta activa, vínculo programa–institución activo y vigente, vínculo programa–sede activo y vigente, y sede e institución operativas.

RT-02 también deberá definir el retiro o cierre lógico de asociaciones de ruta cuando una sede se desvincule del programa, para no dejar asociaciones activas obsoletas que bloqueen una futura asignación.
