-- ETAPA 10: elimina la clasificación GENERAL / ALTERNATIVO.
-- No elimina ciclos, códigos, posiciones, asociaciones, estados ni trazabilidad.
-- Ejecutar únicamente después de publicar los servicios PHP compatibles.

ALTER TABLE PlaneacionProgramaCiclos
    DROP INDEX uq_PPCiclo_general_activo,
    DROP COLUMN generalActivoContexto,
    DROP COLUMN tipo;
