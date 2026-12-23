param([string] $PhpPath = 'E:\herramientas\php-7.2.34\php.exe')

$ErrorActionPreference = 'Stop'

# Estándar local reutilizable: DPAPI no expone ni persiste la contraseña. No
# existe ruta alternativa a una conexión de producción.
function Initialize-PaeLocalTesting {
    $credentialPath = Join-Path $env:LOCALAPPDATA 'PAE\credencial-local.xml'
    if (-not (Test-Path -LiteralPath $credentialPath)) { throw 'No existe la credencial DPAPI local requerida.' }
    try { $credential = Import-Clixml -LiteralPath $credentialPath } catch { throw 'No fue posible descifrar la credencial DPAPI local con el usuario Windows actual.' }
    if ($credential -isnot [System.Management.Automation.PSCredential]) { throw 'La credencial DPAPI local no tiene el tipo PSCredential esperado.' }
    if ($credential.UserName -ne 'pae_local') { throw 'La credencial DPAPI no corresponde al usuario local de pruebas autorizado.' }
    $password = $credential.GetNetworkCredential().Password
    if ([string]::IsNullOrEmpty($password)) { throw 'La credencial DPAPI local no contiene una contraseña utilizable.' }
    $env:PAE_TESTING = '1'; $env:PAE_TEST_DB_HOST = 'localhost'; $env:PAE_TEST_DB_PORT = '3306'
    $env:PAE_TEST_DB_NAME = 'accionpo_pae'; $env:PAE_TEST_DB_USER = 'pae_local'; $env:PAE_TEST_DB_PASS = $password
}

function Invoke-LocalMariaDb([string] $sql) {
    $client = 'E:\xampp\mysql\bin\mariadb.exe'
    if (-not (Test-Path -LiteralPath $client)) { throw 'No se encontró el cliente MariaDB local de XAMPP.' }
    & $client --protocol=tcp -h $env:PAE_TEST_DB_HOST -P $env:PAE_TEST_DB_PORT -u $env:PAE_TEST_DB_USER "-p$env:PAE_TEST_DB_PASS" --batch --skip-column-names -e $sql $env:PAE_TEST_DB_NAME
    if ($LASTEXITCODE -ne 0) { throw 'La conexión a MariaDB local no fue validada.' }
}

Initialize-PaeLocalTesting
$identity = @(Invoke-LocalMariaDb 'SELECT DATABASE(),CURRENT_USER(),@@port,@@version_comment')
if ($identity.Count -ne 1) { throw 'No fue posible determinar la identidad de la instancia local.' }
$parts = $identity[0] -split "`t"
if ($parts.Count -lt 4 -or $parts[0] -ne 'accionpo_pae' -or $parts[1] -notlike 'pae_local@*' -or $parts[2] -ne '3306' -or $parts[3] -notmatch 'MariaDB') { throw 'La instancia conectada no corresponde exclusivamente a MariaDB local autorizada.' }
Write-Output 'Instancia local MariaDB validada.'

if (-not (Test-Path -LiteralPath $PhpPath)) { throw 'No se encontró el intérprete PHP seleccionado.' }
$php = $PhpPath; $runner = 'backend-reference\database\tests\ejecutar_endpoint_rm0305.php'; $fixture = 'backend-reference\database\tests\RM-03.05_fixture_local.sql'
Invoke-LocalMariaDb ("source E:/proyectos 2026/pae/$fixture") | Out-Null
$matrix = @{ programaId = 5; menuId = 1; menuPreparacionId = 1; menuModalidadId = 1; fechaReferencia = '2030-06-01' } | ConvertTo-Json -Compress
$encoded = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($matrix))
$out = & $php $runner 'backend-reference\servicesPae\PlaneacionAlimentaria\Programas\PlaneacionMenuPreparacionGramajesMatriz.php' $encoded GET
$r = $out | ConvertFrom-Json
if ($r.rpta -ne 'si') { throw "Matriz falló: $out" }
Write-Output "OK matriz hash=$($r.data.configuracionHash)"
