# DSP-01 — Generar despacho (Planeación Alimentaria)

## Alcance autorizado

Primera etapa de despachos, dentro del detalle del programa. Genera y guarda una
copia autónoma de la necesidad alimentaria calculada a partir de la información
vigente. No envía a Logística, no crea órdenes de salida, no reserva ni descuenta
inventarios. La pantalla posterior "Despachos generados" editará exclusivamente
la copia guardada; no se implementa en esta etapa.

**Cero ALTER, INSERT, UPDATE o DELETE sobre tablas preexistentes.** Todas las
claves foráneas son internas a las nueve tablas nuevas y RESTRICT en ambos
sentidos. Los IDs de origen se validan en el servicio y se guardan como referencias
de trazabilidad, no como FK hacia las fuentes. Esto evita imponer restricciones
nuevas a los módulos existentes y permite consultar el despacho aunque cambien
los datos maestros. La integridad de las referencias al momento de generación
es una responsabilidad explícita del backend.

Fuente revisada: accionpo_pae (5)(1).sql, respaldo del 22 de diciembre de 2026.
Solo se inspeccionaron definiciones; no se importó el respaldo. Se verificaron
28 tablas fuente y 189 columnas necesarias. Los IDs de ProductosCatalogo y
usuarios son INT firmado; los IDs de Planeación son INT UNSIGNED. No se
incluyen datos del respaldo en este paquete.

## Estructura

| Tabla (prefijo PlaneacionDespachosGenerados) | Propósito |
|---|---|
| Sin sufijo | Encabezado, contexto, fechas, selección original, huella, token, estado y auditoría. |
| Rutas | Rutas seleccionadas, identificación y nombres originales, selección completa/parcial. |
| Sedes | Una sola fila por sede real del despacho, ruta y datos de institución/municipio. |
| Consumos | Una fila por sede, fecha, modalidad, jornada y grupo; menú de calendario y cobertura original e inicial ajustada. |
| ConsumoPreparaciones | Preparaciones de cada consumo y confirmación nutricional congelada con hash y snapshot. |
| DetallesNutricionales | Ingrediente representado por su producto real, gramaje, unidad, cobertura y necesidad calculada. |
| SedeProductosComerciales | Estructura reservada para una conversión comercial demostrada; sin datos durante DSP-01. |
| SedeProductos | Consolidado por sede, producto real y unidad; necesidad original, recalculada y final, ajustes futuros, eventual aporte a salida comercial. |
| Historial | Auditoría del despacho; antes/después, usuario y motivo cuando corresponda. |

No se guarda otro consolidado general. Se consulta sumando filas por sede.
No se implementan triggers ni se cambian tablas de menú, coberturas, grupos,
rutas, calendario, productos o Logística.

### Resolución de productos y equivalencias comerciales

Los productos de los gramajes se identifican por
PlaneacionProgramaMenusPreparacionesProductos.productoId -> ProductosCatalogo.id.
La unidad se obtiene de PlaneacionProductosUnidadesGramaje.unidadMedidaId ->
PlaneacionUnidadesMedida. No hay una relación inequívoca con PlaneacionIngredientes.
Tampoco puede inferirse un factor de conversión por el nombre, el código,
idEmbalaje, textos de presentación ni por similitud de catálogos.

Decisión de alcance de esta propuesta: generar la necesidad en la unidad
nutricional configurada, incluyendo ceros, sin impedir que se guarde el despacho
por falta de equivalencias comerciales. Se genera con estadoConversion=PENDIENTE.
SedeProductosComerciales permanece vacía y los campos de conversión de
SedeProductos se dejan NULL; no se crea equivalencia ficticia, unidad comercial,
empaque o redondeo. PENDIENTE es informativo y no impide consultar el despacho
GENERADO. Sí impide tratarlo como una salida comercial lista para Logística.
La conversión comercial debe definirse y probarse en una etapa posterior sin
alterar módulos aprobados. Los campos reservados no autorizan desarrollar esa
funcionalidad ahora. Si una equivalencia futura necesita variaciones por fecha,
grupo o preparación, no se aplicará el vínculo de un único aporte por
sede-producto: esa fase deberá extender SOLO las tablas nuevas.

Cuando se implemente esa etapa, consolidar aportes exactos compatibles en la
misma sede (producto comercial + presentación + unidad de salida + tipo de
cantidad). Para ENTERA aplicar CEILING una única vez al agregado por sede, nunca
por grupo, ingrediente, preparación, fecha ni producto de origen. Para DECIMAL
no redondear a entero. Sumar resultados de las sedes sin redondear de nuevo.
El tratamiento de divisiones no exactas y su precisión deberá documentarse en
esa fase. No activar la conversión hasta contar con equivalencias verificadas.

## Contrato para el futuro PHP

### 1. Selección y vista previa (solo lectura)

- Ruta desde ficha técnica del programa: Generar despacho. Un programa fijo
  determinado por ruta de navegación; no se añade filtro de programa.
- Una modalidad del programa, activa; no mezclar modalidades. Jornada opcional
  como filtro de alcance, no confundir modalidad con jornada.
- Las fechas de consumo se seleccionan individualmente desde el calendario;
  no inventar ciclos ni interpretar todos los días entre dos fechas seleccionadas.
  Guardar lista exacta en parametrosGeneracion, además de sus límites en encabezado.
  fechaDespacho es documental; fechaRequerida queda nullable hasta Logística.
- Seleccionar varias rutas completas o sólo las sedes necesarias de ellas.
  También aceptar selección directa de sedes del programa (sin inventar una ruta).
  Normalizar la unión por sedeId y no contar nuevamente la misma sede.
  Si la sede tiene una ruta aplicable, guardar su vínculo y snapshot; si existen
  dos rutas activas incompatibles para la sede, error, nunca elegir arbitrariamente.
  La modalidad, jornada y fechas deben aplicar para los consumos de esa sede.
- Consultar programa, vínculo de sede/institución vigente, rutas y asignaciones
  activas, jornada-modalidad, grupos operativos, configuración técnica vigente
  y calendario con claves completas del contexto. No filtrar por nombre/código.
- Fecha de consumo dentro de programa y vigencias de relaciones operativas y
  técnicas. Para fechas actuales/futuras utilizar las coberturas y confirmaciones
  vigentes al generar, dejando constancia de cuándo fueron capturadas (no se
  afirma disponer de una proyección futura). Para fechas pasadas no reconstruir
  historial por aproximación: bloquear si no existe evidencia inequívoca de
  los datos aplicables; mientras el modelo actual no la garantice, no habilitar
  generación retroactiva. No cambiar cobertura ni confirmación para resolverlo.
- Resolver exactamente una fila de calendario por fecha/programa/modalidad,
  menú activo y asociación menú-modalidad correspondiente.
- Leer preparaciones e ingredientes vigentes del menú y confirmar la vigencia
  y correspondencia exacta de la confirmación. Reutilizar la validación del
  snapshot/hash institucional. No reconstruir confirmaciones ni confirmarlas.
- Cada gramaje se busca por menuPreparacionProductoId, menuPreparacionId,
  menuId, menuModalidadId, programaModalidadId, programaId, modalidadId,
  programaModalidadGrupoId y grupoBeneficiarioId. La fila actual se identifica
  por el contrato institucional de gramajes; no asumir estado/vigente (en el
  dump esa tabla NO tiene esas columnas), no confundir id con gramajeOrigenId.
  DetallesNutricionales.gramajeOrigenId guarda el ID de la fila aplicada, no
  el anterior de la cadena de gramajes. El identificador de preparación/producto,
  así como los IDs técnicos del grupo y confirmación, son los realmente aplicados.
- Exigir exactamente una cobertura activa de la asociación operativa. Cantidad
  0 es válida; ausencia es error. Gramaje NULL, negativo o ausente es error;
  0 es válido. Unidad/factor base ausente, inactiva o ambiguo es error.
  No exigir rangos de edad ni exactamente cinco grupos.
- Los casos que no aplican a la modalidad deben indicarse en la vista previa;
  nunca omitir silenciosamente una combinación esperada sin cobertura,
  menú o configuración. Si una sede seleccionada no tiene ningún consumo
  aplicable, informar para que se retire de la selección. No generar despachos
  vacíos; sí se permiten necesidades cero si hay consumos reales.
- Cantidad nutricional = gramaje bruto por beneficiario x cobertura de ese
  consumo. Usar aritmética decimal exacta (SQL DECIMAL o equivalente
  probado; no float). Guardar tanto resultado como sus dos operandos.
  Consolidar por sede + productoId + unidadNutricionalId. No sumar unidades
  diferentes. Mostrar totales de sedes, fechas, grupos, raciones y productos,
  sin confundir raciones con personas únicas en todo el periodo.
- Consultar coincidencias usando programaId, sedeOrigenId, fechaConsumo,
  modalidadId, jornadaId, grupoBeneficiarioId de consumos activos, con sede
  activa y encabezado no ANULADO. No incluir ruta en identidad. Mostrar
  despachos encontrados para que el usuario acepte expresamente si desea
  generar con coincidencias. No prohibir una segunda operación deliberada.
- Orden canónico estable, hash SHA-256 sobre selección normalizada, consumo,
  fuente aplicada (IDs, versiones, valores, snapshots y hashes de confirmación),
  unidad, cálculos y conflictos encontrados. No incluir timestamps de llamada,
  orden de entrada ni texto volátil. Devolver hashGeneracion, resumen y
  errores/coincidencias; la vista previa no persiste ni escribe.

### 2. Generación autenticada

- Reutilizar autorización y roles institucionales de Planeación Alimentaria,
  nunca autorizar por los IDs enviados sin verificar contexto.
- Recibir la selección, hashGeneracion revisado, token UUID de operación y
  aceptación explícita de coincidencias si las hubiera. El servidor recalcula;
  el cliente no puede dictar gramajes, cobertura, cantidades, nombres o IDs
  resultantes. No reutilizar automáticamente el token para otra generación.
- Consultar primero el token del mismo usuario y programa. Si ya existe con
  igual selección normalizada y huella, devolver el despacho guardado sin
  duplicarlo (aunque las fuentes hayan cambiado); si difiere, HTTP 409.
  El índice único protege reintentos simultáneos. No impedir nuevas solicitudes
  con la misma selección y un token nuevo. Comparar UUID y hash canónicos.
- Serializar generaciones del mismo programa mediante el mecanismo de bloqueo
  institucional o un bloqueo por programa/DB con timeout y liberación segura.
  Hacer revalidación de las fuentes dentro de una sola transacción InnoDB,
  utilizando lecturas/bloqueos coherentes según los helpers actuales; revisar
  bloqueos en orden estable y evitar mantenerlos durante interacción de UI.
  Recalcular también coincidencias bajo esa serialización. Si cambia la
  huella, responder HTTP 409 vista_previa_desactualizada y no guardar nada.
  No insertar nada en fuentes. Manejar excepción/rollback y colisión de token;
  al reintentar se verifica el registro de la misma operación antes de recalcular.
- Crear encabezado con código único, estado GENERADO y estadoConversion PENDIENTE.
  Guardar selección normalizada, fechas elegidas, consentimiento de coincidencias
  y sus identificadores en parámetros JSON. generatedBy se corresponde con
  generadoBy del esquema y el usuario autenticado (no un ID enviado por el cliente).
- Insertar rutas -> sedes -> consumos -> preparaciones -> detalles -> consolidado
  nutricional por sede -> historial GENERACION. No insertar filas comerciales
  ficticias; sus campos en productos quedan NULL. EstadoRegistro ACTIVO,
  incluido=1, cobertura ajustada=original, necesidad recalculada=original,
  cantidadFinalNutricional=necesidad original, saldoDisponible y ajusteManual NULL.
  Versión inicial 1, createdBy/updatedBy = usuario autenticado. Un evento de
  generación con resumen verificable; commit único. Ante cualquier error:
  rollback de todas las escrituras del nuevo despacho.
- Los snapshots de cantidades, datos maestros y valores originales no se
  reescriben después del commit. Los cambios futuros solo se harán en campos
  ajustados, estado/versiones, datos de retiro e historial. No borrado físico.

### 3. Consulta posterior

Usar sólo tablas nuevas para mostrar los datos guardados, sin reconstruir a
partir de menús, cobertura o rutas actuales. Para el resumen nutricional de
un despacho no anulado, consultar productos y sedes activos. Mantener unidad
en la agrupación, no excluir filas con cantidad cero.

Ejemplo de consulta (reemplazar el parámetro en servicio preparado):

```sql
SELECT p.productoOrigenId, p.productoCodigo, p.productoNombre,
       p.unidadNutricionalId, p.unidadCodigo, p.unidadSimbolo,
       SUM(p.necesidadNutricionalOriginal) AS necesidadOriginal,
       SUM(p.necesidadNutricionalRecalculada) AS necesidadRecalculada,
       SUM(CASE WHEN p.incluido=1 THEN p.cantidadFinalNutricional ELSE 0 END) AS cantidadFinal
FROM `accionpo_pae`.`PlaneacionDespachosGeneradosSedeProductos` p
JOIN `accionpo_pae`.`PlaneacionDespachosGeneradosSedes` s
  ON s.id=p.despachoSedeId AND s.despachoId=p.despachoId
JOIN `accionpo_pae`.`PlaneacionDespachosGenerados` d ON d.id=p.despachoId
WHERE d.id=? AND d.estadoProceso<>'ANULADO'
  AND p.estadoRegistro='ACTIVO' AND s.estadoRegistro='ACTIVO'
GROUP BY p.productoOrigenId,p.productoCodigo,p.productoNombre,
         p.unidadNutricionalId,p.unidadCodigo,p.unidadSimbolo
ORDER BY p.productoNombre,p.productoOrigenId,p.unidadNutricionalId;
```

El original global incluye solo las filas activas de la consulta anterior;
para auditoría completa consultar todas las filas (incluidas las retiradas).
La futura edición de cantidades, exclusión de ingredientes, retiro de
consumos/preparaciones, saldos, informes y envío a Logística quedan fuera
de DSP-01. No habilitar estado PREPARADO hasta definir sus validaciones.

## Aplicación y reversión controlada

1. Codex revisa el paquete y compara con el esquema local y el respaldo real.
2. Respaldo local, confirmar PAE_TESTING=1, localhost, usuario y base dedicados.
   Si faltan fuentes locales, detener y reportar; no aplicar otras migraciones
   sin autorización. No conectar a producción.
3. Ejecutar 01_Verificacion_Previa.sql. Cero discrepancias, 28 tablas InnoDB,
   cero objetos DSP-01 e identificadores de rutinas temporales libres.
4. Ejecutar 02_Crear_Estructura.sql. Crea SOLO los nueve objetos de tabla.
5. Ejecutar 03_Verificacion_Posterior.sql. Nueve tablas, 222 columnas, 11 FK
   internas RESTRICT, 30 CHECK explícitos (el motor puede mostrar otros checks
   implícitos); cero registros y cero rutinas temporales. Comparar todas
   las columnas/índices/FK con el script 02. Verificar que SHA/definiciones
   de tablas fuente no hayan cambiado.
6. Probar integridad y reversión exclusivamente en entorno de prueba; 04
   no forma parte de la instalación ordinaria. Debe bloquearse ante cualquier
   registro, incluso en tabla hija, y ante dependencias externas. En caso
   de éxito, reaplicar 01 → 02 → 03 y dejar local aplicado para revisión.
7. Solo tras aprobación del usuario, subir el SQL a cPanel siguiendo el
   mismo orden (01 → 02 → 03). **No ejecutar 04 en producción con datos.**

Las creaciones y eliminaciones DDL no son transaccionales en MariaDB/MySQL.
Si falla 02, no intentar repetirlo automáticamente: detener, comprobar qué
tablas y rutinas quedaron, y usar 04 exclusivamente si son estructuras nuevas,
reconocidas y vacías. La creación se niega a sobrescribir tablas existentes.
Ejecutar en ventana sin escritores de DSP-01, con CREATE ROUTINE y privilegios
DDL suficientes; si phpMyAdmin muestra error en CREATE/CALL, no continuar.
El procedimiento temporal se elimina al finalizar correctamente; si quedó
uno por una ejecución interrumpida, revisarlo y eliminar exclusivamente ese
procedimiento DSP-01 antes de reintentar. Nunca desactivar FK.

## Estado de la etapa

Diseño SQL / paquete: preparado para revisión. Validación estática realizada
contra el dump: referencias, tipos, índices padres de FKs, nombres de
restricciones y ausencia de ALTER/DELETE/UPDATE/INSERT sobre fuentes. En este
entorno no hay servidor MariaDB/MySQL disponible; falta ejecución real local.
No declarar fase COMPLETADA hasta recibir el informe de Codex, revisar
resultados y obtener aprobación de usuario. No iniciar PHP ni React todavía.
