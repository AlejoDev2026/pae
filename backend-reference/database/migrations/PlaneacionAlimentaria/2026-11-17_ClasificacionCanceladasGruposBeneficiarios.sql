-- Clasificación posterior a la migración aditiva de vigencias.
-- NO EJECUTAR sin revisar dependencias operativas y resultados de auditoría.
-- Este script no incluye DDL y puede revertirse con ROLLBACK antes del COMMIT.

START TRANSACTION;

-- Solo se clasifican los IDs previamente auditados que aún cumplen las condiciones.
UPDATE `PlaneacionProgramaModalidadGruposBeneficiarios`
SET `cancelada` = 1, `canceladaAt` = `cerradoAt`
WHERE `id` IN (1, 2, 3, 5)
  AND `estado` = 0
  AND `vigente` IS NULL
  AND `cerradoAt` IS NOT NULL
  AND DATE(`cerradoAt`) < `vigenciaDesde`;

UPDATE `PlaneacionProgramaModalidadGruposBeneficiarios`
SET `cancelada` = 0, `canceladaAt` = NULL
WHERE `id` IN (4, 6, 7, 8);

-- Confirmar clasificación y períodos antes de COMMIT.
SELECT c.id, c.vigenciaDesde, c.vigenciaHasta, c.estado, c.vigente,
       c.cerradoAt, c.cancelada, c.canceladaAt,
       p.fechaInicio AS programaFechaInicio, p.fechaFin AS programaFechaFin
FROM `PlaneacionProgramaModalidadGruposBeneficiarios` c
INNER JOIN `PlaneacionProgramas` p ON p.id = c.programaId
WHERE c.id IN (1, 2, 3, 4, 5, 6, 7, 8)
ORDER BY c.id;

-- Si cualquier resultado no coincide con la auditoría o se descubre una dependencia:
-- ROLLBACK;
-- Si la revisión es aprobada explícitamente:
-- COMMIT;
