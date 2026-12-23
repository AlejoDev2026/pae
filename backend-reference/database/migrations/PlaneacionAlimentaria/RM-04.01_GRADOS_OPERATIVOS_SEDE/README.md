# RM-04.01 — Grados operativos por sede

## Hallazgo y solución

La tabla `PlaneacionProgramaSedeJornadaModalidadGrupos` es la ubicación correcta: su fila representa exactamente la asociación operativa Programa + Sede + Jornada + Modalidad + Grupo y conserva `programaModalidadGrupoId` como referencia nutricional compartida.

Se agregan `gradoMinimo` y `gradoMaximo` nullable en esa tabla, con una restricción que exige ambos valores o ninguno y valida el orden. No se alteran gramajes, menús, coberturas, configuraciones nutricionales ni sus rangos de edad.

## Decisión de migración de datos

No se inicializan grados desde `PlaneacionProgramaModalidadGrupoRangosEdad`: sus columnas son edades y el proyecto no contiene una equivalencia escolar certificada. El archivo `03_MigracionDatos.sql` es deliberadamente no destructivo y deja los valores en `NULL`; `01` identifica rangos múltiples, inexistentes y candidatos que requieren validación funcional externa.

## Orden

1. Respaldar y ejecutar `01_VerificacionesPrevias.sql` en local.
2. Revisar el resultado y ejecutar `02_Estructura.sql` una sola vez.
3. Ejecutar `03_MigracionDatos.sql` y `04_VerificacionesPosteriores.sql`.
4. `05_Reversion.sql` permanece deshabilitado y solo permite revertir si no existen grados registrados.

No se ejecutó ningún script ni se modificó PHP, React, contratos o producción en esta entrega.

## Compatibilidad de motor

El paquete usa `CHECK`, `DROP CONSTRAINT`, `SIGNAL` y procedimientos, compatibles
con MariaDB local 10.11.19 y con producción MariaDB 11.4.14 (versión documentada
en el proyecto). `01_VerificacionesPrevias.sql` expone la versión efectiva y
`@@check_constraint_checks`; si no está activo, `02_Estructura.sql` se detiene
antes del `ALTER TABLE`.

## Impacto posterior previsto

Los servicios deberán leer/escribir los grados en la asociación operativa y permitir guardarlos sin crear ni actualizar una cobertura. La importación deberá usar los mismos campos operativos por fila. Ese trabajo queda expresamente fuera de este paquete.
