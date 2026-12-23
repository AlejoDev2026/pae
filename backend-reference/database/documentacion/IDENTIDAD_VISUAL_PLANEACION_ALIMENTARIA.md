# Identidad visual obligatoria — Planeación Alimentaria

Esta guía es la referencia obligatoria para todo módulo nuevo o ajuste visual de Planeación Alimentaria. La fuente de comparación son los módulos aprobados de **Instituciones educativas** y **Programas**. No se crean variantes visuales locales sin aprobación expresa.

## Superficie y estructura

- Fondo de la vista: `slate-100`.
- Contenedor de módulo: card blanca, `rounded-2xl`, sombra ligera, `p-5 sm:p-6`.
- Cabecera de módulo: icono `h-11 w-11`, `rounded-xl`, `bg-blue-50 text-blue-800`; título `text-xl font-bold text-slate-800`; descripción `text-sm text-slate-500`.
- Separador inferior discreto: `border-slate-100`.
- Acción primaria a la derecha: `bg-blue-800`, hover `bg-blue-900`, `rounded-lg`, `px-4 py-2`, icono y texto.

## Búsqueda, filtros y tablas

- Bloque de búsqueda: `rounded-2xl border-slate-200 bg-slate-50 p-4`.
- Inputs: altura `h-11`, `rounded-xl`, borde `slate-300`, foco azul `blue-800/blue-100`.
- Tablas: borde `slate-200`, `rounded-2xl`, encabezado `bg-slate-100 text-slate-600`, celdas `px-5 py-4`, filas `hover:bg-blue-50/40`.
- Texto informativo se alinea a la izquierda; badges de zona, estado y la columna Acciones se alinean al centro.
- La columna de acciones reserva ancho suficiente y sus botones se centran horizontalmente.
- Acciones siempre llevan icono y texto: Ver (azul), Editar (ámbar), cambio contextual (índigo), Activar/Inactivar (verde/rojo). No usar iconos aislados como acción principal en listados.

## Modales

- Overlay: `bg-slate-950/40`.
- Modal: blanco, `rounded-2xl`, sombra marcada, scroll interno y ancho proporcional al contenido.
- Operaciones principales y detalle usan encabezado azul corporativo `#2446bf`, texto blanco y cierre en la esquina superior derecha.
- El cuerpo usa `p-5`; no usar separadores negros ni bordes pesados.
- Pie de acciones: borde superior `slate-200`; Cancelar secundario bordeado; Confirmar/Guardar azul corporativo, con icono cuando el patrón existente lo usa.
- Los formularios en escritorio usan dos columnas: formulario aproximadamente 65 % y vista previa 35 %. En móvil se apilan sin ocultar la vista previa.

## Formularios y vista previa

- Etiquetas: `text-sm font-bold text-slate-700`.
- Secciones: texto `text-[11px] font-bold uppercase tracking-wide text-slate-400`; son separadores ligeros, no cards.
- Espaciados compactos y consistentes: `gap-3` dentro de filas, `space-y-3/4` entre campos y secciones.
- La vista previa es obligatoria cuando el módulo de referencia la utiliza: panel `bg-[#2446bf]`, `rounded-2xl`, `p-4`, tarjeta interna blanca `rounded-xl p-4`.
- La vista previa se alinea arriba, tiene altura según contenido y refleja el estado React sin consultas adicionales.

## Control de calidad antes de entregar

1. Comparar captura a captura con Instituciones educativas.
2. Verificar icono, tamaños, paleta, radios, encabezados y botones.
3. Verificar alineación de encabezados y celdas de tabla.
4. Revisar modal de crear, editar, detalle, confirmación y operación especial.
5. Probar escritorio y móvil; no aceptar desplazamiento horizontal ni botones sin texto cuando el patrón de referencia lo muestra.
