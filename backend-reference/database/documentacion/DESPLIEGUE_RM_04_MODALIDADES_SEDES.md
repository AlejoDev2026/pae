# RM-04 — Paquete definitivo de despliegue: modalidades y grupos por sede

Estado: **listo para revisión y ejecución manual autorizada**. Este documento
no autoriza ni ejecuta cambios en producción.

## Alcance comprobado

RM-04 modifica exclusivamente estructuras de **Planeación Alimentaria**:

- crea `PlaneacionJornadasAlimentarias`,
  `PlaneacionProgramaSedesJornadasModalidades` y
  `PlaneacionProgramaSedeJornadaModalidadGrupos`;
- agrega el índice de soporte de Planeación sobre `PlaneacionProgramaSedes`
  solamente si no existe una llave única equivalente;
- adapta las llaves y referencias de `PlaneacionCoberturas` y
  `PlaneacionCoberturasHistorial`.

No contiene referencias SQL a Inventarios, Logística, Despachos,
`JornadasDespacho`, bodegas ni rutas de Despachos. Las tablas
`PlaneacionRutasDistribucion` y `PlaneacionRutasDistribucionSedes`, si están
instaladas, se consideran únicamente dentro de la limpieza de los programas
objetivo y pertenecen a Planeación Alimentaria. RM-04 no crea, modifica ni
elimina tablas de otros módulos.

La limpieza afecta datos de Ficha Técnica de Planeación de los programas que
el operador escriba explícitamente. Por eso **no se deben reutilizar IDs
locales**: los `programaId` se consultan en producción en el paso 1 y se
copian manualmente en los scripts 01, 02 y 05.

## Prerrequisitos bloqueantes

1. Ventana de mantenimiento: detener escrituras de Ficha Técnica/Planeación
   para los programas objetivo durante 02–05. No publicar los PHP nuevos antes
   de terminar 05.
2. Ejecutar `01_VerificacionesPrevias.sql` en phpMyAdmin y conservar su
   resultado. Debe confirmar base `accionpo_pae`, controles referenciales
   activos, InnoDB en todas las tablas de limpieza, contratos de columnas,
   índices y FKs requeridos.
3. Los programas objetivo deben existir en producción y ser los únicos
   autorizados. No se continúa con tabla temporal vacía, IDs inexistentes ni
   dependencias externas no revisadas.
4. `PlaneacionCoberturas` y `PlaneacionCoberturasHistorial` no pueden tener
   filas de programas fuera del objetivo: 03 adapta su estructura global y el
   script 02 se bloquea si esas filas existen.
5. RM-02 debe estar ya aplicado: 03 exige el índice
   `uq_PPModalidadGrupo_id_contexto_completo`, la llave
   `uq_PlaneacionProgramaModalidades_id_programa_modalidad`, las FKs base y la
   llave actual de Coberturas. La evidencia histórica de
   `DESPLIEGUE_RM_03_05.md` confirma RM-02 en producción; aun así la decisión
   definitiva es el resultado actual de 01/03, no esa evidencia.
6. RT-01 ya fue aplicado y validado en producción (MariaDB 11.4.14). No
   ejecutar ninguno de sus scripts como parte de RM-04. RM-04 tolera que sus
   tablas de rutas existan o no existan.
7. El permiso `PLANEACION_ALIMENTARIA_GESTIONAR` debe existir y estar asignado
   a los perfiles no administradores que operarán el módulo. La migración
   `2026-12-09_permiso_planeacion_alimentaria_gestionar.sql` no forma parte de
   RM-04 porque modifica el catálogo general de permisos; si falta, detener y
   resolverla como despliegue autorizado separado.

## Respaldo obligatorio

Antes de 02, desde phpMyAdmin exportar `accionpo_pae` en SQL con estructura y
datos, sin compresión si se requiere recuperación inmediata. Guardar fuera del
hosting con fecha, hora Colombia y hash. Además guardar el resultado de:

```sql
USE `accionpo_pae`;
SHOW CREATE TABLE `PlaneacionProgramaSedes`;
SHOW CREATE TABLE `PlaneacionProgramaModalidades`;
SHOW CREATE TABLE `PlaneacionProgramaModalidadGruposBeneficiarios`;
SHOW CREATE TABLE `PlaneacionCoberturas`;
SHOW CREATE TABLE `PlaneacionCoberturasHistorial`;
```

El archivo local `respaldos-locales/accionpo_pae_RM-04_previa_2026-12-16.sql`
es evidencia de prueba local, no respaldo válido de la producción que se vaya
a intervenir.

## Orden manual exacto en phpMyAdmin

Los scripts están en `database/migrations/PlaneacionAlimentaria/RM-04_MODALIDADES_SEDES/`.
Todos comienzan con `USE accionpo_pae`; ejecutar uno por uno, nunca como
importación masiva.

1. En `01_VerificacionesPrevias.sql`, descomentar y completar únicamente:

   ```sql
   INSERT INTO rm04_programas_objetivo (programaId) VALUES (<id_produccion>);
   ```

   Usar IDs leídos de su primera consulta de producción. Revisar todos los
   resultados bloqueantes y guardar evidencia.
2. Generar y verificar el respaldo anterior.
3. Copiar exactamente la misma lista de IDs autorizados en
   `02_LimpiezaControlada.sql`; ejecutar. Continuar solo si informa
   `RM-04 limpieza confirmada: una única transacción protegida.`. Ante error,
   el procedimiento ejecuta `ROLLBACK`; no corregir ni repetir a ciegas.
4. Ejecutar una sola vez `03_Estructura.sql`. Es DDL con commits implícitos.
   Si falla, detener, impedir escrituras, tomar un nuevo `SHOW CREATE TABLE`,
   ejecutar 05 para diagnosticar y restaurar el respaldo si corresponde. No
   reimportar 03.
5. Ejecutar `04_DatosIniciales.sql`; crea/actualiza idempotentemente AM, PM y
   JORNADA_UNICA en el catálogo propio de Planeación.
6. Copiar la misma lista de IDs en `05_VerificacionesPosteriores.sql` y
   ejecutar. Todas las consultas que buscan inconsistencias, duplicados y
   residuos del objetivo deben devolver cero filas; los tres códigos de
   jornada deben existir una sola vez y activos.

No ejecutar `06_Reversion.sql` durante un despliegue exitoso. `07` es una
referencia local de estructura, nunca un script de importación.

## Publicación PHP, después de 05

Destino único: `servicesPae/PlaneacionAlimentaria/Programas/`.

| Acción | Archivo |
| --- | --- |
| Modificar | `PlaneacionProgramasHelper.php` |
| Nuevo | `PlaneacionProgramaSedesModalidadesGruposHelper.php` |
| Nuevo | `PlaneacionProgramaSedesModalidadesGruposListar.php` |
| Nuevo | `PlaneacionProgramaSedesModalidadesGruposDatos.php` |
| Nuevo | `PlaneacionProgramaSedesModalidadesGruposDetalle.php` |
| Nuevo | `PlaneacionProgramaSedesModalidadesGruposGuardar.php` |
| Nuevo | `PlaneacionProgramaSedesModalidadesGruposRetirar.php` |
| Nuevo | `PlaneacionProgramaSedesModalidadesGruposHistorial.php` |

No publicar React aún. Tampoco publicar `conexion.php`, respaldos, pruebas,
credenciales, archivos de Inventario, Logística o Despachos.

Antes de copiar, respaldar los ocho archivos existentes/destino del hosting y
comparar hashes. El helper modificado incorpora los dos POST de RM-04 a la
exigencia de `PLANEACION_ALIMENTARIA_GESTIONAR`; los otros siete archivos
consumen únicamente las estructuras RM-04 y el helper común existente.
Los ocho archivos pasaron lint con PHP 7.2.34 en
`E:\herramientas\php-7.2.34\php.exe`.

## Verificación inmediata posterior

1. Reejecutar 05 y archivar la salida.
2. Con un token administrador, comprobar GET `Listar`, `Datos`, `Detalle` e
   `Historial` con IDs existentes de producción. Deben responder HTTP 200 y
   JSON con `rpta`, `mensaje` y `data`.
3. Con un token sin el permiso, probar `Guardar` y `Retirar`: deben responder
   403 JSON `permiso_denegado`, sin cambios en base.
4. Antes de habilitar React, hacer las pruebas funcionales publicadas desde
   F12: Network, Console, método, URL, cabecera Bearer, cuerpo JSON, estado
   HTTP y contrato JSON. No declarar cerrado el despliegue solo por lint.

## Reversión y recuperación

Si aún no se publicaron los PHP RM-04 y las cuatro tablas operativas están
vacías, `06_Reversion.sql` puede usarse únicamente con autorización explícita:
dejar `@rm04_autorizar_reversion = 0` hasta esa aprobación. El archivo exige
base correcta, FKs activas, Coberturas e historial vacíos, tablas nuevas
vacías y ausencia de dependencias externas; con cualquier condición incumplida
no ejecuta DDL.

`06` solo revierte estructura; **no recupera los datos borrados por 02**. Para
recuperar datos o ante fallo parcial de DDL, restaurar el respaldo de
producción validado y luego publicar de nuevo los PHP anteriores. Si ya hay
registros operativos o consumidores nuevos, no ejecutar 06: escalar una
recuperación controlada desde el respaldo.
