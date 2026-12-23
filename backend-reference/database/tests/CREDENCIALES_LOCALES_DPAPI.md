# Credenciales locales DPAPI

Las suites de integración local deben recuperar la contraseña exclusivamente
desde `%LOCALAPPDATA%\PAE\credencial-local.xml` mediante `Import-Clixml`.
El archivo es una `PSCredential` protegida por DPAPI y solo es descifrable por
el mismo usuario Windows que la creó.

## Patrón obligatorio

1. Importar la credencial en el mismo proceso PowerShell que ejecutará PHP y
   MariaDB.
2. Validar que `UserName` sea `pae_local` y cargar la contraseña solo en
   `PAE_TEST_DB_PASS` del entorno del proceso.
3. Fijar explícitamente `PAE_TESTING=1`, `localhost`, `3306` y `accionpo_pae`.
4. Antes de cualquier escritura, comprobar `DATABASE()`, `CURRENT_USER()`,
   `@@port` y que el motor sea MariaDB.
5. Ante archivo ausente, error de descifrado o identidad distinta, abortar. No
   usar credenciales alternativas, no reintentar contra producción y no
   imprimir la contraseña.

`ejecutar_rm0305.ps1` es la implementación de referencia para nuevas suites.
No versionar XML DPAPI, contraseñas ni salidas que las contengan.
