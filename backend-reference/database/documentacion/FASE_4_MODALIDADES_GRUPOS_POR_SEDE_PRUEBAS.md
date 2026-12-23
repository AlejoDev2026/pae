# Fase 4 — Modalidades y grupos por sede: pruebas funcionales pendientes

Estado: **implementada localmente, pendiente de pruebas funcionales y de
aprobación**. No publicar React todavía.

## Archivos creados

- `src/pages/PlaneacionAlimentaria/services/sedesModalidadesGruposService.js`
- `src/pages/PlaneacionAlimentaria/Programas/ProgramaSedesModalidadesGrupos.jsx`

## Archivos modificados

- `src/main.jsx`
- `src/pages/PlaneacionAlimentaria/PlaneacionLayout.jsx`

La ruta local es:

```text
/planeacion/programas/:idPrograma/modalidades-grupos
```

La interfaz usa exclusivamente estos servicios publicados de RM-04:

- `PlaneacionProgramaSedesModalidadesGruposListar.php`
- `PlaneacionProgramaSedesModalidadesGruposDatos.php`
- `PlaneacionProgramaSedesModalidadesGruposDetalle.php`
- `PlaneacionProgramaSedesModalidadesGruposGuardar.php`
- `PlaneacionProgramaSedesModalidadesGruposRetirar.php`
- `PlaneacionProgramaSedesModalidadesGruposHistorial.php`

No se alteraron SQL, PHP, Coberturas, Instituciones y Sedes, Menús, Ciclos,
Gramajes, Calendarios, Rutas ni módulos operativos.

## Guion de prueba con F12

1. Abrir la ruta para un programa con al menos tres sedes vinculadas. En
   **Network**, confirmar `Listar` con `programaId`, HTTP 200 y JSON con
   `rpta: "si"`.
2. Buscar por institución, sede y código DANE; usar el botón de limpiar y
   confirmar que no genera solicitudes de escritura.
3. Abrir cada una de tres sedes. Confirmar solicitudes GET a `Datos` y
   `Detalle`, con el mismo `programaId` y el `sedeId` correcto.
4. En sede A, configurar AM y PM; en sede B, una modalidad distinta; en sede
   C, reutilizar un grupo ya empleado. Revisar en Payload que se envía el
   `programaSedeId` devuelto por Listar, no un ID supuesto.
5. Para una combinación nutricional nueva, registrar rangos de edad. Para una
   combinación existente, confirmar que la UI no envía rangos y que no permite
   alterar los compartidos.
6. Intentar repetir un grupo dentro de la misma jornada. Debe recibir el error
   funcional JSON del servicio y no cambiar la pantalla como si hubiera
   guardado.
7. Actualizar la página: verificar que Detalle reconstruye jornadas, modalidad
   y grupos persistidos.
8. Retirar primero un grupo no único y luego una jornada, indicando fecha.
   Revisar HTTP/JSON, Payload y que el historial conserva la versión cerrada.
   Intentar retirar el último grupo: debe ser rechazado por el servicio.
9. Abrir Historial y validar GET, HTTP 200 y respuesta JSON. Revisar Console:
   no debe haber errores JavaScript, CORS ni JSON inválido.

Registrar para cada caso URL, método, status HTTP, request payload, response
JSON y evidencia visual. La Fase 4 no se considera finalizada hasta revisar y
aprobar esas evidencias.
