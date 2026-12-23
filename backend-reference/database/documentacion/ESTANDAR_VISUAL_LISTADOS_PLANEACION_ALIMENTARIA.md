# Estándar visual de listados — Planeación Alimentaria

`CoberturasListado.jsx` es la referencia visual obligatoria para los próximos
listados de Planeación Alimentaria: rutas normales y especiales, calendario y
novedades.

## Estructura

- Vista exterior: `w-full p-4 sm:p-6 lg:p-8`, sin desplazamiento horizontal.
- Superficie principal: card blanca `rounded-2xl`, `p-5 sm:p-6`, sombra ligera
  y altura disponible.
- Encabezado: icono `h-11 w-11` en `bg-blue-50 text-blue-800`, título compacto,
  contexto `código · nombre · año` y botón de regreso a la ficha a la derecha.
- Filtros: `rounded-2xl border border-slate-200 bg-slate-50 p-4`; controles
  `h-11 rounded-xl border-slate-300`; buscador flexible y acción primaria azul.

## Tabla

- Contenedor: `overflow-hidden rounded-2xl border border-slate-200`.
- Área de datos: scroll vertical interno y encabezado `sticky top-0 z-10`.
- Encabezado: `border-b border-slate-200 bg-slate-100 text-slate-600`, texto en
  escritura natural (sin mayúsculas sostenidas), celdas `px-5 py-4`.
- Cuerpo: usar únicamente `tbody className="divide-y divide-slate-100"` y filas
  `hover:bg-blue-50/40`.
- No usar `border-t`, `border-b` ni `divide-y` sin un color explícito en tablas.
  Además revisar `border-collapse`, `border-color` y estilos heredados antes de
  intentar corregir una línea oscura añadiendo borde al contenedor.
- El pie siempre informa el número de registros y contiene paginación operable.

Los modales conservan el patrón institucional ya existente; este estándar no
altera contratos de servicios, validaciones ni reglas de negocio.
