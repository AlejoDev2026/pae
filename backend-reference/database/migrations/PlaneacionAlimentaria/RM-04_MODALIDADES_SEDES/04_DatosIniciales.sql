-- RM-04.04 — Datos iniciales del catálogo propio de jornadas.
USE `accionpo_pae`;
START TRANSACTION;
INSERT INTO PlaneacionJornadasAlimentarias (codigo,nombre,descripcion,estado,createdAt,updatedAt)
VALUES
  ('AM','AM','Jornada de la mañana',1,NOW(),NOW()),
  ('PM','PM','Jornada de la tarde',1,NOW(),NOW()),
  ('JORNADA_UNICA','Jornada única','Jornada única escolar',1,NOW(),NOW())
ON DUPLICATE KEY UPDATE nombre=VALUES(nombre),descripcion=VALUES(descripcion),estado=VALUES(estado),updatedAt=NOW();
COMMIT;

SELECT id,codigo,nombre,estado FROM PlaneacionJornadasAlimentarias
WHERE codigo IN ('AM','PM','JORNADA_UNICA') ORDER BY FIELD(codigo,'AM','PM','JORNADA_UNICA');
