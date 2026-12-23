# Protocolo de pruebas
Antes de pruebas de escritura, comprobar PAE_TESTING=1, host localhost, puerto 3306, base accionpo_pae y usuario local dedicado autorizado; abortar ante discrepancia. Verificar foreign_key_checks=1. No usar producción como entorno de pruebas destructivas.
SQL: validar estructura, índices, FKs, duplicados, huérfanos, conteos y reglas específicas; distinguir consultas de lectura y escritura. PHP: php -l con versión objetivo, casos positivos/negativos, permisos, transacciones, concurrencia e idempotencia cuando aplique. React: build, lint del alcance, pruebas visuales y funcionales.
F12: entregar script completo listo para pegar, indicando pantalla inicial, precondiciones, datos de prueba, resultado esperado y efectos. Reutilizar servicios autenticados existentes; cuando corresponda, localizar módulo cargado con performance.getEntriesByType('resource') e import dinámico de su URL real. No inventar funciones ni endpoints. No mostrar tokens. Usar console.table y aserciones explícitas; no considerar HTTP 200 suficiente si los datos son incorrectos. Para escrituras, pedir autorización y definir limpieza o reversión.
Registrar cada caso con identificador, esperado, observado, PASS/FAIL/NO EJECUTADO. No declarar fase completa con pruebas obligatorias pendientes. Entregar una prueba o bloque coherente a la vez cuando el usuario solicite paso a paso.

## Estados de validación
- NO EJECUTADA: no hay indicio de ejecución.
- EJECUTADA, EVIDENCIA PENDIENTE DE INCORPORAR: ejecutada según el usuario o un registro; el resultado completo no está en el repositorio.
- NO VERIFICADA POR EL AGENTE ACTUAL: el agente no tiene acceso a la evidencia. No equivale a no ejecutada ni a fallida.
- BLOQUEADA: no puede ejecutarse por una causa identificada, que debe indicarse.
- APROBADA: evidencia verificada y aprobación del usuario para el alcance.
- COMPLETADA: fase con todas sus pruebas obligatorias APROBADAS y cierre aprobado por el usuario.
No sustituir un estado APROBADO o COMPLETADA por uno pendiente solo porque el agente actual no accede a la evidencia histórica.

## Evidencias externas y política de pruebas
Son evidencia válida las conversaciones de ChatGPT del proyecto, las consultas SQL ejecutadas en phpMyAdmin, las consolas F12, las respuestas reales de servicios PHP, las capturas de pantalla y las validaciones funcionales del usuario. Su ausencia en el repositorio no implica que las pruebas no se ejecutaron.
Las pruebas automatizadas son preferibles, pero no son obligatorias cuando existen pruebas funcionales reproducibles contra servicios reales, con evidencia verificable y aprobación del usuario.
No repetir pruebas aprobadas sin justificación técnica. No crear fixtures, arneses ni herramientas sin necesidad funcional demostrada y autorización. La validación estática (lint, revisión de código) no equivale a validación funcional. Todo defecto corregido requiere una prueba de regresión pertinente.
Para PHP, el intérprete de compatibilidad es `E:/herramientas/php-7.2.34/php.exe`.
