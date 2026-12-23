# Despliegue y estado: menus y ciclos alimentarios

El despliegue de menus y ciclos, incluida la simplificacion de ciclos de la
Etapa 10, fue ejecutado y validado en produccion. Este documento conserva el
orden de referencia; no se deben volver a ejecutar las migraciones listadas en
una base ya actualizada.

## Migraciones ejecutadas, en este orden

1. `PlaneacionAlimentaria/2026-11-13_PlaneacionModalidadesProgramas.sql`
2. `PlaneacionAlimentaria/2026-11-16_PlaneacionGruposBeneficiarios.sql`
3. `PlaneacionAlimentaria/2026-12-08_PlaneacionPreparaciones.sql`
4. `PlaneacionAlimentaria/2026-12-08_PlaneacionProgramaModalidadPreparaciones.sql`
5. `PlaneacionAlimentaria/2026-12-08_PlaneacionProgramaGramajes.sql`
6. `PlaneacionAlimentaria/2026-12-09_PlaneacionProgramaMenusCiclos.sql`
7. `PlaneacionAlimentaria/2026-12-09_SimplificarCiclosMenus.sql`
8. `../2026-12-09_permiso_planeacion_alimentaria_gestionar.sql`

El paso 8 registra el permiso y no asigna roles. Propuesta posterior, solo con aprobacion: asignar `PLANEACION_ALIMENTARIA_GESTIONAR` a los roles administrativos aprobados mediante `RolesPermisos`; Administrador lo recibe por su regla global.

## Estado definitivo de los ciclos de menus

- Los ciclos son plantillas opcionales para la programacion alimentaria.
- No existe clasificacion `GENERAL` ni `ALTERNATIVO`; se permiten multiples
  ciclos activos por programa y modalidad.
- Cada ciclo conserva nombre, duracion, descripcion, estado y menus asignados
  por dia. Un menu puede repetirse dentro del mismo ciclo.
- Las asociaciones se conservan historicamente; la simplificacion no elimino
  ciclos existentes, identificadores, posiciones, estados ni trazabilidad.
- El calendario alimentario sera la fuente definitiva para la programacion y
  los calculos de despachos. No iniciar su implementacion desde este alcance.
- `PlaneacionCicloEstablecerGeneral.php` se conserva temporalmente para
  compatibilidad y responde HTTP `410 Gone` porque la clasificacion fue
  retirada.

## Validacion aprobada

Se aprobaron 13 de 13 pruebas funcionales F12 de la simplificacion. La
interfaz React de ciclos de menus tambien fue aprobada visual y funcionalmente
por el usuario.

## PHP a subir o reemplazar

Subir todo el directorio `servicesPae/PlaneacionAlimentaria/Programas/`, especialmente:

- `PlaneacionMenusCiclosHelper.php`
- `PlaneacionMenusListar.php`, `PlaneacionMenuDetalle.php`, `PlaneacionMenuGuardar.php`, `PlaneacionMenuCambiarEstado.php`, `PlaneacionMenuPreparacionesDisponibles.php`
- `PlaneacionCiclosListar.php`, `PlaneacionCicloDetalle.php`, `PlaneacionCicloGuardar.php`, `PlaneacionCicloCambiarEstado.php`, `PlaneacionCicloEstablecerGeneral.php`, `PlaneacionCicloMenusDisponibles.php`
- `PlaneacionProgramaModalidadPreparacionesHelper.php`, `PlaneacionProgramaModalidadPreparacionesListar.php`, `PlaneacionProgramaModalidadPreparacionesDisponibles.php`, `PlaneacionProgramaModalidadPreparacionesVincular.php`, `PlaneacionProgramaModalidadPreparacionesDesvincular.php`

Dependencias requeridas: el helper de Programas, el archivo de autenticación y `auth/permisos.php` ya existentes en el hosting. No requiere Composer ni paquetes PHP nuevos.

## Prueba F12 no mutante

Pegar este script con sesión iniciada. Reemplazar `programaId` y `modalidadId` por IDs existentes; solo hace GET.

```js
(async () => {
  const programaId = 1, modalidadId = 1;
  const base = `${location.origin}/servicesPae/PlaneacionAlimentaria/Programas/`;
  const token = localStorage.getItem('st') || '';
  const pruebas = [
    ['modalidad-preparaciones', 'PlaneacionProgramaModalidadPreparacionesListar.php'],
    ['menus', 'PlaneacionMenusListar.php'],
    ['ciclos', 'PlaneacionCiclosListar.php'],
    ['menus-disponibles', 'PlaneacionCicloMenusDisponibles.php'],
  ];
  const resultados = [];
  for (const [nombre, archivo] of pruebas) {
    try {
      const u = new URL(base + archivo); u.search = new URLSearchParams({ programaId, modalidadId });
      const r = await fetch(u, { headers: { Authorization: `Bearer ${token}` } });
      const j = await r.json(); const ok = r.ok && j?.rpta === 'si';
      resultados.push({ prueba: nombre, http: r.status, rpta: j?.rpta, aprobado: ok, mensaje: j?.mensaje || '' });
    } catch (e) { resultados.push({ prueba: nombre, http: 'error', rpta: 'no', aprobado: false, mensaje: e.message }); }
  }
  console.table(resultados);
  console.log(`Resumen: ${resultados.filter(x => x.aprobado).length}/${resultados.length} aprobadas.`);
})();
```
