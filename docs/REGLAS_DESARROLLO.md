# Reglas de desarrollo
- Inspeccionar git status/diff y archivos afectados; no revertir cambios ajenos, no limpiar árbol ni ejecutar comandos destructivos sin autorización.
- Reutilizar autenticación, permisos, contratos y patrones existentes. No introducir dependencias ni refactorizaciones fuera del alcance.
- SQL parametrizado en PHP, validar entradas y permisos del lado servidor; respetar FKs y transacciones. No desactivar integridad para ocultar fallos.
- Conservar diseño aprobado: panel de altura amplia, rutas en una línea, tablas legibles, encabezados sticky cuando aplique, acciones a la derecha, insignias suaves, modales compactos, búsqueda con X para limpiar. Evitar líneas negras y saturación con muchas sedes. No rediseñar módulos ajenos.
- No exponer credenciales, tokens, datos personales ni respaldos en Git o respuestas.
- Coordinar agentes por fase y archivos. Un agente implementa, el otro revisa si se solicita. Antes de cambiar de agente, registrar archivos modificados y pruebas; verificar diff. No hacer commit/push ni despliegue sin autorización.
- Entregar instrucciones completas y ejecutables; no afirmar que se ejecutó una prueba si no se hizo.
