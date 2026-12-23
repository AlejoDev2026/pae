# CAL-01 — Calendario Alimentario

Estado: aplicada y validada estructuralmente en el entorno intervenido.

## Ejecución validada

La migración fue ejecutada y verificada satisfactoriamente sobre MariaDB `11.4.14`.

- Se creó `PlaneacionProgramaCalendarioMenus`.
- Se verificaron 18 columnas, una clave primaria `AUTO_INCREMENT`, una restricción única, cinco índices secundarios no únicos, tres claves foráneas y una restricción `CHECK`.
- El conteo inicial de programaciones es cero.
- Los conteos de estructuras existentes se conservaron sin diferencias: 4 programas, 13 asociaciones programa-modalidad, 4 menús y 7 asociaciones menú-modalidad.

La referencia consolidada posterior a la ejecución es
`accionpo_pae_estructura_CAL-01_2026-12-12.sql`. Las exportaciones y migraciones anteriores se conservan como referencias históricas.

## Objetivo

Incorporar la estructura mínima para programar un menú por fecha, programa y modalidad. El calendario sustituye funcionalmente a Ciclos Alimentarios, pero esta migración no elimina ni modifica las tablas de ciclos existentes.

## Estructura incorporada

`PlaneacionProgramaCalendarioMenus` conserva la programación vigente y su historial lógico. La relación operativa se identifica con `menuModalidadId`, que apunta a la asociación exacta entre menú y modalidad. No se almacenan estados de confirmación ni de configuración: estos se calcularán dinámicamente en los servicios posteriores.

La unicidad `(programaId, modalidadId, fecha, vigente)` permite una sola programación vigente por programa, modalidad y fecha. Las filas retiradas usan `estado = 0`, `vigente = NULL` y `retiradoAt` informado, por lo que no impiden nuevas programaciones y mantienen trazabilidad.

## Dependencias

- `PlaneacionProgramaModalidades(id, programaId, modalidadId)`.
- `PlaneacionProgramaMenusModalidades(id, menuId, programaModalidadId, programaId, modalidadId)`.
- La propia tabla mediante `programacionOrigenId` para encadenar reemplazos y traslados.

Las claves referenciadas existen como llaves únicas en la estructura RM-02 de referencia. La migración no tiene ninguna relación con `PlaneacionProgramaCiclos` ni `PlaneacionProgramaCiclosMenus`.

## Requisitos previos

1. Respaldar la base de datos `accionpo_pae` con el mecanismo aprobado del entorno.
2. Ejecutar `CAL-01.01_VerificacionesPrevias.sql` en la base objetivo.
3. Confirmar que la base seleccionada es `accionpo_pae`, que la tabla destino no existe, que las tablas padre son InnoDB y que las dos llaves únicas compuestas aparecen en el resultado.
4. Confirmar que `foreign_key_checks` está habilitado. Si el motor expone `check_constraint_checks`, debe estar habilitado; si no existe, detener la ejecución y validar la compatibilidad efectiva de CHECK antes de continuar.
5. Detener la ejecución si falta una tabla padre, una llave única, existe una tabla destino previa, los tipos no son compatibles o existen diferencias con los resultados esperados.

## Orden de ejecución

1. `CAL-01.01_VerificacionesPrevias.sql`.
2. Revisar y aprobar sus resultados.
3. `CAL-01.02_CrearEstructura.sql`.
4. `CAL-01.03_VerificacionesPosteriores.sql`.

No ejecutar dos veces el archivo de creación. No usa `CREATE TABLE IF NOT EXISTS` precisamente para no ocultar una estructura previa incompatible.

## Resultados esperados

- Una tabla nueva InnoDB con collation `utf8mb4_unicode_ci`.
- Dieciocho columnas, PK `id` AUTO_INCREMENT, una llave única de programación vigente, cinco índices secundarios, tres claves foráneas y una restricción CHECK.
- Cero registros iniciales.
- Sin cambios en tablas existentes, datos, servicios PHP ni componentes React.

## Trazabilidad futura

Los servicios de CAL-02 deberán efectuar reemplazos, retiros y cambios de fecha en una transacción: cerrar la programación anterior, registrar usuario, fecha y motivo, crear la nueva programación y enlazarla por `programacionOrigenId`. No se permiten eliminaciones físicas de programación operativa.

## Reversión

`CAL-01.04_Reversion.sql` viene deshabilitado mediante `@autorizarReversion := 0`. Solo puede habilitarse explícitamente con valor `1`, tras aprobación independiente, durante una ventana controlada y sin escrituras concurrentes sobre la tabla. Además exige `DATABASE() = 'accionpo_pae'`, `FOREIGN_KEY_CHECKS = 1`, existencia de la tabla, conteo válido igual a cero y ausencia de dependencias externas. La propia FK autorreferenciada no se considera una dependencia externa. Con datos, dependencias o cualquier condición incumplida, se detiene sin ejecutar DDL; se requiere respaldo validado y procedimiento explícito de recuperación antes de cualquier retiro físico.

## Compatibilidad

El DDL usa sintaxis compatible con el entorno local XAMPP/MariaDB y con MySQL/MariaDB de producción que soporte restricciones `CHECK`. Las verificaciones previas exponen la versión efectiva del motor para confirmar este requisito antes de la creación. Las validaciones críticas de negocio continuarán implementándose en PHP durante CAL-02; el CHECK solo protege las combinaciones internas de estado de la programación.
