# SQL 3.1 — Control de importaciones masivas de minutas

Este paquete crea `PlaneacionProgramaMinutasImportaciones`, tabla de control transaccional para la futura importación PHP 4.4. No almacena XLSX ni duplica configuraciones de menú; `resultado` conserva el resultado consolidado y la correspondencia entre identidades temporales y menús definitivos.

## Orden de ejecución

1. Realizar respaldo verificable de `accionpo_pae`.
2. Ejecutar `01_Verificacion_Previa.sql` y comprobar tipos, motor InnoDB y relación compuesta de contexto.
3. Ejecutar `02_Crear_Control_Importaciones.sql` una sola vez.
4. Ejecutar `03_Verificacion_Posterior.sql` y conservar la evidencia.

No ejecutar en producción sin autorización expresa. Este paquete no fue ejecutado por Codex.

## Idempotencia

`uq_PPMI_idempotencia` bloquea solicitudes simultáneas de la misma operación. PHP 4.4 debe bloquear la fila dentro de su transacción, verificar que programa, asociación, usuario y huellas coincidan, y devolver el resultado existente si su estado es `COMPLETADA`. Una clave reutilizada con contexto o huellas distintos debe rechazarse. Una falla debe efectuar rollback completo: el registro de control no debe quedar bloqueando reintentos. `createdBy` es `INT` firmado, igual a `usuarios.id`.

Los índices de contexto/estado y programa/fecha soportan bloqueo, trazabilidad y consulta administrativa. Las FKs usan `RESTRICT` para preservar el historial.

## Reversión

`04_Reversion.sql` elimina la tabla únicamente si está vacía. Si hay registros, se bloquea para preservar auditoría; requiere autorización expresa una decisión distinta.

## Retiro transaccional futuro

El importador deberá, en la misma transacción: bloquear contexto y asociaciones, invalidar confirmaciones vigentes, cerrar ingredientes/preparaciones mediante estado y vigencia, conservar gramajes y confirmaciones históricas, aplicar nuevas asociaciones/gramajes y confirmar la configuración final. Reutilizar: `pmcMenuPreparacionDelMenu`, `pmgContexto`, `pmgIngredientes`, `pmgGrupos`, `pmcfRevision`, `pmcfConfirmacion`, `pmcfInvalidar`, `pmcEjecutar` y `pmgCantidad`. La administración individual conserva sus restricciones.
