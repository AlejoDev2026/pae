# Carga masiva de minutas — sincronización local de índices

Fecha: 2026-12-21.

## Alcance aplicado

En el entorno local XAMPP, sobre `accionpo_pae.PlaneacionProgramaMenus`, se retiró exclusivamente la unicidad de los nombres de menú y se conservaron los códigos como únicos.

```sql
USE `accionpo_pae`;

ALTER TABLE `accionpo_pae`.`PlaneacionProgramaMenus`
    DROP INDEX `uq_PPMenu_nombre_programa`,
    DROP INDEX `uq_PPMenu_nombre_contexto`,
    ADD INDEX `idx_PPMenu_nombre_programa` (`programaId`, `nombre`),
    ADD INDEX `idx_PPMenu_nombre_contexto` (`programaModalidadId`, `nombre`);
```

No se modificaron registros, columnas, llaves foráneas, preparaciones, ingredientes, gramajes ni confirmaciones. Los scripts históricos de migración no se alteran.

## Validación local registrada

- Conexión local: `PAE_TESTING=1`, `localhost:3306`, base `accionpo_pae`, usuario `pae_local`.
- `foreign_key_checks=1` y tabla InnoDB antes y después.
- Conteo de `PlaneacionProgramaMenus`: `0` antes y después.
- `uq_PPMenu_codigo` conserva `NON_UNIQUE=0`.
- `idx_PPMenu_nombre_programa` e `idx_PPMenu_nombre_contexto` tienen `NON_UNIQUE=1`.
- Las FK `fk_PPMenu_contexto` y `fk_PPMenu_programa_directo` se conservaron con `RESTRICT`.

## Respaldo local

Antes del cambio se creó `backend-reference/database/respaldos-locales/accionpo_pae_PlaneacionProgramaMenus_pre_minutas_fase3_20261221_042422.sql`.

## Reversión controlada

Ejecutar únicamente si no existen nombres duplicados en los contextos que volverán a ser únicos. La reversión debe abortarse si cualquiera de estas consultas devuelve filas:

```sql
SELECT `programaId`, `nombre`, COUNT(*) AS total
FROM `accionpo_pae`.`PlaneacionProgramaMenus`
GROUP BY `programaId`, `nombre`
HAVING COUNT(*) > 1;

SELECT `programaModalidadId`, `nombre`, COUNT(*) AS total
FROM `accionpo_pae`.`PlaneacionProgramaMenus`
GROUP BY `programaModalidadId`, `nombre`
HAVING COUNT(*) > 1;
```

Si ambas consultas no devuelven filas:

```sql
ALTER TABLE `accionpo_pae`.`PlaneacionProgramaMenus`
    DROP INDEX `idx_PPMenu_nombre_programa`,
    DROP INDEX `idx_PPMenu_nombre_contexto`,
    ADD UNIQUE INDEX `uq_PPMenu_nombre_programa` (`programaId`, `nombre`),
    ADD UNIQUE INDEX `uq_PPMenu_nombre_contexto` (`programaModalidadId`, `nombre`);
```
