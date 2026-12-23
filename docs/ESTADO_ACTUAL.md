# Estado actual — corte 23/12/2026

Corte consolidado el 23/12/2026 contrastando la documentación con el repositorio local. Solo lectura: no se ejecutaron migraciones, consultas a base de datos, pruebas ni commits en esta intervención.

## Cómo retomar (cualquier agente)

1. Leer `AGENTS.md` (incluye Anexo A con reglas técnicas heredadas) y los documentos de `docs/` que indica.
2. Revisar `git status`. Hay cambios sin commit de otros frentes (Inventario, Planeación, Usuarios/Permisos) que no son de esta fase: preservarlos y no tocarlos.
3. Fase activa: **DSP-01 — Generar despacho, en validación, no completada**. No iniciar minutas masivas ni nuevos PHP/React de despachos hasta que el usuario cierre o redirija DSP-01.

## Confirmado por el usuario (no reabrir sin evidencia o solicitud)

Instituciones y sedes, modalidades/grupos por sede, rutas de distribución, menús/preparaciones/gramajes, calendario alimentario y RM-04.05: completados según historial disponible.

## Frente activo: DSP-01 — Generar despacho

**Punto exacto:** la etapa SQL tiene paquete preparado y la capa PHP/React existe en el repositorio, pero no hay evidencia verificable de cierre de ninguna subetapa. Las pruebas de transacciones (2.3.2.E) son simuladas. La validación local 2.3.3 está bloqueada por diseño. La consulta 12.6.10 no tiene artefacto en el repositorio.

| Componente | Evidencia en el repositorio | Estado verificado | Pendiente |
|---|---|---|---|
| SQL: paquete 00–04 + README | `backend-reference/database/migrations/PlaneacionAlimentaria/DSP-01_GENERAR_DESPACHO/` | Scripts presentes. El README (22/12) declara "preparado para revisión" y "falta ejecución real local". | Informe de ejecución local real y aprobación para aplicar. |
| Esquema de referencia | `backend-reference/database/accionpo_pae.sql` contiene 9 tablas `PlaneacionDespachosGenerados*` | Presente en la referencia. Ausente en el respaldo `respaldos-locales/accionpo_pae (5)(1).sql`, lo cual es esperado antes de aplicar DSP-01. | Confirmar si se aplicó en MariaDB local. No verificado. |
| Respaldo previo | `backend-reference/database/backups/accionpo_pae_pre_DSP01_20261222.sql` (22/12 16:47, ~56 MB) | Existe. Contenido no revisado. | Ninguna. Ver contradicción 8 sobre Git. |
| PHP: servicios | `backend-reference/servicesPae/PlaneacionAlimentaria/Despachos/` (Generar, CalculoHelper, GeneracionHelper, Datos, Helper, VistaPrevia) | Archivos presentes. Lint PHP 7.2.34 reportado, no reejecutado aquí. | Reejecutar `php -l` con `E:/herramientas/php-7.2.34/php.exe`. |
| 2.3.2.D integridad | `backend-reference/database/tests/DSP01_PHP_232D_IntegridadTest.php` (10 casos) | Arnés con datos simulados, sin conexión ni escrituras. Sin resultado registrado. | Ejecutar y registrar salida. |
| 2.3.2.E transacciones | `backend-reference/database/tests/DSP01_PHP_232E_TransaccionTest.php` (14 casos) | Reportado 14/14. Usa `DSP01MysqliSimulado`, no MariaDB real. | Validar contra la base local real, o aceptar explícitamente la evidencia simulada. |
| 2.3.3 validación local | `backend-reference/database/tests/DSP01_PHP_233_ValidacionTest.php` (casos C01–C12) | **NO EJECUTADA.** El arnés siempre termina en BLOQUEADA porque falta configurar identificadores de fixture aislado. Sin escrituras. | Definir fixture aislado con autorización. |
| 12.6.10 coherencia JSON | Sin archivo ni salida en el repositorio | No verificable. Se mencionó una consulta de solo lectura con dos filas. | Aportar salida completa y consulta exacta. |
| React | `src/pages/PlaneacionAlimentaria/Programas/ProgramaGenerarDespacho.jsx`, `src/pages/PlaneacionAlimentaria/services/programaDespachosService.js` | Presentes. No revisados funcionalmente en esta consolidación. | Pruebas F12 (`F12_DSP01_DatosIniciales.js`, `F12_DSP01_VistaPreviaDespacho.js`) y visuales. |

**Conclusión:** DSP-01 sigue **NO COMPLETADA**. Ninguna subetapa tiene evidencia verificable de cierre. No declarar DSP-01 ni PHP 2.3.3 completados.

**Siguiente paso autorizado:** nada ejecutable sin aprobación. Propuesta, pendiente de decisión del usuario:
1. Aportar la salida completa de 12.6.10 y de la ejecución local de 2.3.2.D y 2.3.2.E.
2. Decidir si 2.3.2.E simulado basta o se exige ejecución contra MariaDB local.
3. Autorizar un fixture aislado para 2.3.3. Esto implica escrituras en la base local y requiere autorización expresa.
4. Cerrar DSP-01 solo con evidencia y aprobación del usuario.

## Fases: completadas, pendientes y requieren validación

**Completadas (según historial y confirmación del usuario):** instituciones/sedes (fases 1–3), modalidades (4), grupos beneficiarios (5), RM-04.05, rutas de distribución, menús/preparaciones/gramajes y calendario alimentario (todas el 21/12).

**Requieren validación o reconciliación:**
- RM-02: paquete entregado 10/12, ejecución aplazada. Reconciliar con cambios posteriores.
- RM-04, RM-04.01, RM-04.02: cambios reportados. Consultar evidencia específica.
- RM-03.05: existe evidencia local (`backend-reference/database/tests/RM-03.05_EVIDENCIA_LOCAL.md`, 11/12/2026, todos los casos "Aprobado") y documento de despliegue (`backend-reference/database/documentacion/DESPLIEGUE_RM_03_05.md`). No figura en el historial de fases; falta registrar su estado de cierre y aprobación.
- DSP-01: en validación (ver sección anterior).

**Pendientes:**
- Minutas masivas (carga masiva de minutas): pendiente identificado el 21/12. En la búsqueda del repositorio solo aparecen servicios de descarga y formato de minutas (`backend-reference/servicesPae/PlaneacionAlimentaria/Minutas/`). No se identificó un endpoint ni pantalla de carga masiva. No verificado.
- Pantalla "Despachos generados" (edición de la copia guardada): fuera del alcance de DSP-01 según su especificación.

## Contradicciones y datos no verificables

1. **AGENTS.md:** la versión de trabajo era un puntero de 908 bytes que sustituía 551 líneas de reglas aprobadas (commit HEAD). **Resuelto en esta intervención:** el texto íntegro se conservó como Anexo A dentro de `AGENTS.md`. Sección 16 "Prioridad actual" desactualizada. Sección 15 declara terminados los módulos de Inventario, pero hay cambios sin commit en Inventario de otro frente.
2. **Test 2.3.3:** el estado anterior indicaba que no se había creado. Hoy el archivo existe, pero está bloqueado por diseño. Su existencia no equivale a ejecución ni a aprobación.
3. **Test 2.3.2.E (14/14):** el resultado es real para el arnés, pero el arnés usa un simulador de mysqli. No constituye evidencia de transacciones contra MariaDB.
4. **README DSP-01 frente a ESTADO:** el README (22/12) afirma que no hay servidor MariaDB disponible en ese entorno. Los registros posteriores mencionan consultas locales. No hay bitácora intermedia en el repositorio que concilie ambas afirmaciones.
5. **12.6.10:** citada en registros, sin artefacto ni salida verificable en el repositorio.
6. **`docs/CONTEXTO_PROYECTO.md` frente a `CONTEXTO_PROYECTO_PAE.md`:** el documento raíz tiene numeración duplicada: dos secciones "## 21." (Principios visuales y Roles y permisos) y dos subsecciones "21.1". La sección "Planeación Alimentaria — Etapa 8.6" no tiene línea en blanco previa. No corregido: pendiente de decisión.
7. **Credenciales:** `docs/CONTEXTO_PROYECTO.md` establece "no almacenar credenciales". Existe `backend-reference/database/tests/CREDENCIALES_LOCALES_DPAPI.md` (sin seguimiento en Git). Solo se leyeron los nombres de sus claves, no los valores. Revisar que no contenga secretos antes de cualquier commit.
8. **Respaldos en el árbol de trabajo:** `backend-reference/database/backups/` y `respaldos-locales/` contienen SQL de decenas de MB sin seguimiento en Git. `REGLAS_DESARROLLO.md` prohíbe incluir respaldos en Git. Verificar `.gitignore` antes de cualquier `git add`.
9. **Carpeta vacía:** `PAE_Documentacion_Agentes/` está vacía; su contenido parece estar en `PAE_Documentacion_Agentes.zip` (raíz, sin seguimiento). No inspeccionado.
10. **Carga masiva de minutas:** estado posterior al 21/12 no verificado (ver Pendientes).
11. **Compatibilidad PHP:** `CONTEXTO_PROYECTO_PAE.md` exige PHP 7.2.34 para el backend de producción. Las rutas `E:/xampp/php/php.exe` y `E:/herramientas/php-7.2.34/php.exe` existen. Ningún lint se reejecutó en esta intervención.

## Entrega entre agentes

**Registro 23/12/2026 — consolidación documental**
- Fase: consolidación documental. No es una fase funcional.
- Alcance autorizado: solo documentación. Sin código funcional, migraciones, bases de datos, Logística, producción, commits ni push.
- Archivos modificados: `AGENTS.md` (Anexo A con texto íntegro de la versión HEAD), `docs/ESTADO_ACTUAL.md`, `docs/HISTORIAL_FASES.md` (registro de la consolidación al final).
- Pruebas ejecutadas: ninguna. Solo lectura de archivos, comparación con Git y comprobación de rutas.
- Bloqueos: DSP-01 sin evidencia de cierre; 2.3.3 bloqueada; 12.6.10 sin artefacto.
- Estado de despliegue: sin despliegue. Sin cambios en producción.
- Siguiente acción: esperar aprobación del usuario y su decisión sobre los cuatro puntos de DSP-01.
