<#
 pruebas_seguridad.ps1 - Pruebas HTTP del Componente 4 (laboratorio local en localhost)
 Uso (desde la carpeta del laboratorio):
   powershell -ExecutionPolicy Bypass -File .\pruebas_seguridad.ps1
 Requiere Apache y MariaDB de XAMPP encendidos.
 Respalda la tabla proveedores antes de probar y la restaura al terminar.
 Genera evidencia_pruebas.txt con toda la salida (sirve como evidencia).
#>
param(
    [string]$Base     = "http://localhost/lab_auditoria_c4",
    [string]$MysqlBin = "C:\xampp\mysql\bin",
    [string]$Db       = "logistica_medica",
    [string]$DbUser   = "root"
)

$vuln  = "$Base/proveedor_vulnerable.php"
$seg   = "$Base/proveedor_seguro.php"
$snap  = Join-Path $env:TEMP "proveedores_snapshot.sql"
$log   = Join-Path (Get-Location) "evidencia_pruebas.txt"
$pasan = 0
$fallan = 0

function Invoke-Post {
    param([string]$Url, [hashtable]$Fields, $Session = $null)
    $p = @{ Uri = $Url; Method = 'Post'; Body = $Fields; UseBasicParsing = $true; ErrorAction = 'Stop' }
    if ($Session) { $p.WebSession = $Session }
    try {
        $r = Invoke-WebRequest @p
        return [pscustomobject]@{ Status = [int]$r.StatusCode; Body = [string]$r.Content }
    } catch {
        $status = 0
        $body = $_.Exception.Message
        $resp = $_.Exception.Response
        if ($null -ne $resp) {
            $status = [int]$resp.StatusCode
            if ($resp -is [System.Net.HttpWebResponse]) {
                $reader = New-Object System.IO.StreamReader($resp.GetResponseStream())
                $body = $reader.ReadToEnd()
                $reader.Close()
            } elseif ($_.ErrorDetails -and $_.ErrorDetails.Message) {
                $body = $_.ErrorDetails.Message
            }
        }
        return [pscustomobject]@{ Status = $status; Body = $body }
    }
}

function Get-Page {
    param([string]$Url)
    return [string](Invoke-WebRequest -Uri $Url -UseBasicParsing).Content
}

function Start-Sesion {
    $r = Invoke-WebRequest -Uri $seg -SessionVariable s -UseBasicParsing
    $m = [regex]::Match([string]$r.Content, 'name="csrf_token" value="([0-9a-f]{64})"')
    return [pscustomobject]@{ Session = $s; Token = $m.Groups[1].Value }
}

# POST a la version segura con una sesion y un token CSRF validos
function Post-Seguro {
    param([hashtable]$Fields)
    $s = Start-Sesion
    $Fields['csrf_token'] = $s.Token
    return Invoke-Post $seg $Fields $s.Session
}

function Resumen {
    param([string]$Texto, [int]$Max = 150)
    $t = ($Texto -replace '\s+', ' ').Trim()
    if ($t.Length -gt $Max) { $t = $t.Substring(0, $Max) + '...' }
    return $t
}

function Check {
    param([string]$Nombre, [bool]$Cumple, [string]$Detalle = '')
    if ($Cumple) { $script:pasan++;  Write-Host "[PASA]  $Nombre" -ForegroundColor Green }
    else         { $script:fallan++; Write-Host "[FALLA] $Nombre" -ForegroundColor Red }
    if ($Detalle) { Write-Host "        $Detalle" -ForegroundColor DarkGray }
}

function Restaurar {
    $ruta = $snap -replace '\\', '/'
    & "$MysqlBin\mysql.exe" -u $DbUser $Db -e "source $ruta"
}

Start-Transcript -Path $log -Force | Out-Null
Write-Host "Pruebas de seguridad - Componente 4 - $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"

Write-Host "`n== Respaldo previo de la tabla proveedores ==" -ForegroundColor Cyan
& "$MysqlBin\mysqldump.exe" -u $DbUser "--result-file=$snap" $Db proveedores
if ($LASTEXITCODE -ne 0) {
    Write-Host "No se pudo respaldar la tabla (revise usuario/contrasena de MariaDB). Se cancela." -ForegroundColor Red
    Stop-Transcript | Out-Null
    exit 1
}
Write-Host "Respaldo guardado en $snap"

try {
    # ------------------------------------------------------------------
    Write-Host "`n=== ANTES: proveedor_vulnerable.php ===" -ForegroundColor Yellow

    # V1 - CSRF: POST sin token
    $r = Invoke-Post $vuln @{ id_proveedor = '2'; razon_social = 'Prueba CSRF'; cuenta_bancaria = '99999999999999' }
    $pagina = Get-Page $vuln
    Check "V1 CSRF: acepta un POST sin token y cambia la cuenta bancaria" (($r.Status -eq 200) -and $pagina.Contains('<td class="mono">99999999999999</td>')) "HTTP $($r.Status); cuenta del proveedor 2 ahora: 99999999999999"

    # V2 - SQL Injection: condicion siempre verdadera
    $r = Invoke-Post $vuln @{ id_proveedor = '1 OR 1=1'; razon_social = 'SQLi'; cuenta_bancaria = '1' }
    $pagina = Get-Page $vuln
    $n = ([regex]::Matches($pagina, '<td>SQLi</td>')).Count
    Check "V2 SQL Injection: '1 OR 1=1' modifica todos los proveedores" ($n -ge 2) "filas modificadas: $n"

    # V3 - XSS: el payload regresa sin escapar y queda almacenado
    $payload = '<img src=x onerror=alert(1)>'
    $r = Invoke-Post $vuln @{ id_proveedor = '2'; razon_social = $payload; cuenta_bancaria = '1111111111' }
    Check "V3 XSS: el payload vuelve sin escapar en la respuesta" ($r.Body.Contains($payload)) ("respuesta: " + (Resumen $r.Body))

    # V4 - Fuga de errores: una comilla rompe el SQL y expone ruta/stack trace
    $r = Invoke-Post $vuln @{ id_proveedor = '2'; razon_social = "O'Brien"; cuenta_bancaria = '1' }
    $fuga = ($r.Body -match 'SQLSTATE') -and ($r.Body -match 'proveedor_vulnerable\.php')
    Check "V4 Excepciones: se exponen SQLSTATE, ruta y stack trace" $fuga ("HTTP $($r.Status); " + (Resumen $r.Body 200))

    # ------------------------------------------------------------------
    Write-Host "`n=== DESPUES: proveedor_seguro.php ===" -ForegroundColor Yellow

    # S1 - CSRF sin token
    $r = Invoke-Post $seg @{ id_proveedor = '2'; razon_social = 'Prueba CSRF'; cuenta_bancaria = '88888888888888' }
    Check "S1 CSRF: POST sin token es rechazado con HTTP 403" ($r.Status -eq 403) ("HTTP $($r.Status)")

    # S1b - CSRF con token falso
    $s = Start-Sesion
    $r = Invoke-Post $seg @{ csrf_token = ('a' * 64); id_proveedor = '2'; razon_social = 'Prueba CSRF'; cuenta_bancaria = '88888888888888' } $s.Session
    Check "S1b CSRF: token falso es rechazado con HTTP 403" ($r.Status -eq 403) "HTTP $($r.Status)"

    # S2 - SQL Injection contra la version segura
    $r = Post-Seguro @{ id_proveedor = '1 OR 1=1'; razon_social = 'InyeccionSegura'; cuenta_bancaria = '1234567890' }
    $pagina = Get-Page $seg
    $bloqueada = $r.Body.Contains('El ID del proveedor debe ser un numero entero positivo') -and -not $pagina.Contains('<td>InyeccionSegura</td>')
    Check "S2 SQL Injection: '1 OR 1=1' es rechazado y no modifica datos" $bloqueada "HTTP $($r.Status)"

    # S3 - Codificacion de salida: el payload guardado por V3 se muestra como texto
    $pagina = Get-Page $seg
    $codificado = $pagina.Contains('&lt;img src=x onerror=alert(1)&gt;') -and -not $pagina.Contains('<img src=x')
    Check "S3 XSS (salida): el payload almacenado se muestra codificado (&lt;img ...)" $codificado

    # S4 - XSS en la entrada
    $r = Post-Seguro @{ id_proveedor = '2'; razon_social = $payload; cuenta_bancaria = '1111111111' }
    Check "S4 XSS (entrada): razon social con HTML es rechazada por el servidor" ($r.Body.Contains('La razon social no es valida') -and -not $r.Body.Contains($payload)) "HTTP $($r.Status)"

    # S5 - Validacion del lado servidor (se evita el pattern del navegador)
    $r = Post-Seguro @{ id_proveedor = '2'; razon_social = 'Farmaceutica del ivan'; cuenta_bancaria = '156156' }
    Check "S5 Validacion servidor: cuenta de 6 digitos es rechazada aunque se omita el navegador" ($r.Body.Contains('entre 10 y 20 digitos')) "HTTP $($r.Status)"

    # S6 - Flujo legitimo
    $r = Post-Seguro @{ id_proveedor = '2'; razon_social = 'Farmaceutica del ivan'; cuenta_bancaria = '0101223344584' }
    Check "S6 Flujo valido: con token y datos correctos la actualizacion funciona" ($r.Body.Contains('Proveedor actualizado de forma segura')) "HTTP $($r.Status)"
}
finally {
    Write-Host "`n== Restaurando la tabla proveedores desde el respaldo ==" -ForegroundColor Cyan
    Restaurar
    Write-Host "`nRESUMEN: $pasan pasan, $fallan fallan" -ForegroundColor Cyan
    Write-Host "Evidencia guardada en $log"
    Stop-Transcript | Out-Null
}
if ($fallan -gt 0) { exit 1 } else { exit 0 }
