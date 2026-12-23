# Contrato funcional PHP 4.2 — lectura de MINUTA por bloques

La futura lectura procesa las filas en su orden original y conserva el número de fila para cualquier error.

1. Mantiene contexto de menú y preparación.
2. Un menú vacío hereda el último menú válido.
3. Una preparación vacía hereda la última preparación válida del menú actual.
4. Un cambio real de menú reinicia el contexto de preparación.
5. Repetir explícitamente el mismo menú no reinicia la preparación.
6. Una nueva preparación actualiza el contexto de preparación.
7. Una fila completamente vacía se omite sin crear registros.
8. Una fila parcialmente diligenciada se valida y reporta con su fila original.
9. Productos y cantidades no se heredan.
10. Una referencia inválida no puede asignar ingredientes al bloque anterior.
11. La normalización produce registros completos de menú, preparación, producto y cantidades por grupo.
12. No se ejecuta importación mientras exista algún error.

La estructura técnica del archivo versión 2, en `CONFIGURACION`, vincula cada columna dinámica con el ID maestro, código y nombre real del grupo beneficiario.

## Respuesta de lectura 4.2.1

El servicio no importa ni escribe información. La respuesta incluye `archivoLeido`,
`lecturaValida` y `estadoLectura` (`LECTURA_ESTRUCTURAL_VALIDA`,
`LECTURA_CON_ERRORES` o `ARCHIVO_SIN_REGISTROS`). Conserva `errores`,
`filasNormalizadas`, `filasValidas` y `gruposDeclarados`.

Cada error estructural aporta, cuando aplica, `hoja`, `fila`, `columna`, `celda`,
`campo`, `valorRecibido`, `codigo` y `mensaje`. Las filas con errores no se
incluyen en `filasValidas`; las cantidades conservan su valor original.

## Validación integral 4.2.2

`PlaneacionProgramaMinutasValidar.php` vuelve a leer el archivo en el servidor.
Su respuesta agrega `validacionCompleta`, `archivoValido`, `estadoValidacion`,
`grupos`, `registrosValidados` y un resumen. Los registros validados conservan
la fila original, identidad de menú existente o temporal, preparación, producto,
unidad de gramaje, grupos, cantidades originales y trazabilidad de herencia.
No autoriza importación ni ejecuta escrituras.

Pendiente de validación con el cliente: facilidad de búsqueda y visualización de productos dentro de la lista desplegable. No se modifica en PHP 4.1.1 el catálogo, sus filtros, sus referencias ni el mecanismo de listas.
