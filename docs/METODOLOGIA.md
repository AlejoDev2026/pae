# Metodología obligatoria
1. Identificar módulo, fase, alcance, reglas y criterios de aceptación. Solicitar aprobación antes de ampliar alcance.
2. SQL: inspeccionar esquema y dependencias; diseñar migración cuando aplique; respaldo, aplicación, validación y reversión; probar localmente.
3. PHP: implementar servicios y validaciones según contrato aprobado; revisar sintaxis, transacciones y errores; probar localmente.
4. React: implementar únicamente sobre contratos validados; conservar diseño aprobado; probar por consola F12 y visualmente.
5. Entregar evidencia, pendientes y estado. Esperar aprobación del usuario para marcar COMPLETADA y avanzar.
No acumular despliegues indefinidamente; preparar paquete por módulo. No convertir pruebas o documentación en ciclos innecesarios de retrabajo. Si una capa no aplica, justificarlo. Separar implementación, validación local y despliegue autorizado. No reducir requisitos para ahorrar consumo.

## Optimización del trabajo
- Inspeccionar solo los archivos necesarios para la fase autorizada. Evitar exploraciones repetitivas del repositorio.
- No repetir validaciones sin cambios que lo justifiquen. No ampliar el alcance por iniciativa propia.
- No crear documentación redundante ni convertir una corrección puntual en refactorización general.
- Mantener la calidad sin ciclos innecesarios de retrabajo. Entregar resultados concretos y verificables.
- Al terminar cada intervención, registrar en `docs/ESTADO_ACTUAL.md`: módulo, fase y subfase, alcance, archivos modificados, pruebas y resultados, evidencias disponibles, bloqueos, estado de aprobación y siguiente paso.
