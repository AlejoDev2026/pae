# Reglas de negocio aprobadas
## Programas y vigencias
Fecha de referencia de edad: fechaInicio del programa. vigenciaDesde obligatoria; vigenciaHasta opcional dentro del período. No superposición por programa-modalidad-período según regla aprobada. Evaluación dinámica sin cron. Conservar historia.
## Configuración por sede (RM-04)
Sede → jornada → modalidad → grupo. Jornadas AM, PM, JORNADA_UNICA. Un grupo maestro puede vincularse a varias jornadas; cada jornada admite uno, varios o todos los grupos. Unicidad activa por sede-jornada-modalidad-grupo. No usar configuración global como sustituto de la sede. Tablas: PlaneacionJornadasAlimentarias, PlaneacionProgramaSedesJornadasModalidades, PlaneacionProgramaSedeJornadaModalidadGrupos. Filtrar por programaSedeId vigente. Versionar cambios; retiro no amplía vigencia; no retirar último grupo según regla aprobada. Grados mínimo y máximo: ambos nulos o ambos presentes, mínimo <= máximo; grados parciales HTTP 422 tipoError grados_parciales. Edición exclusiva de grados no crea nueva cobertura ni historial de cobertura.
## Reactivación RM-04.05
Solo históricos cerrados por INACTIVACION, con fecha de cierre y sin reactivación posterior. Validar programa, sede vigente, modalidad maestra y activa, jornada, grupo, configuración nutricional exacta, grados, vigencias, compatibilidad y ausencia de equivalente activo. Conservar asociación y cobertura originales. Registrar motivo y auditoría; grupoOrigenReactivacionId y coberturaOrigenReactivacionId; origen de historial REACTIVACION. tipoCierre distingue INACTIVACION, VERSIONAMIENTO y CAMBIO_CONFIGURACION. No confundir reactivación con versionamiento.
## Rutas
Asignar, retirar y trasladar sedes por programa; traslado normal no debe generar estado irregular. Conservar historial y evitar duplicar cantidades. No afectar Logística.
## Menús y calendario
Preparaciones maestras como plantillas básicas. Configurar ingredientes y gramajes en contexto de menú, modalidad y grupo; conservar trazabilidad y confirmación. Mantener ciclos por modalidad e historia. No fusionar menús por nombre automáticamente. Confirmar esquema real antes de cambiar composición o cantidades.
## Despachos
Mantener integridad de cabecera, detalle y snapshots; coherencia de parámetros JSON, idempotencia, transacciones y recuperación histórica. No inventar fórmulas, redondeos o contratos: recuperar especificación DSP-01 y verificar código vigente antes de intervenir.
