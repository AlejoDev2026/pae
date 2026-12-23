-- RM-04.01. No convierte edades en grados escolares.
-- No hay una fuente que demuestre equivalencia entre edadMinima/edadMaxima y
-- gradoMinimo/gradoMaximo; por seguridad se preservan los nuevos campos NULL.
USE `accionpo_pae`;

SELECT COUNT(*) AS asociacionesSinGradosIniciales
FROM PlaneacionProgramaSedeJornadaModalidadGrupos
WHERE gradoMinimo IS NULL AND gradoMaximo IS NULL;

SELECT 'SIN_DML: se requiere una fuente escolar explícita para una carga histórica controlada.' AS resultado;
