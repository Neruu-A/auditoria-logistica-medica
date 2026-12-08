# pipeline_local.ps1 - Pipeline de pruebas local (mismo flujo que el de GitHub Actions)
# Uso: powershell -ExecutionPolicy Bypass -File .\pipeline_local.ps1
$php = "C:\xampp\php\php.exe"
$ok  = $true

Write-Host "== Etapa 1: lint de sintaxis PHP ==" -ForegroundColor Cyan
Get-ChildItem -Filter *.php | ForEach-Object {
    & $php -l $_.FullName
    if ($LASTEXITCODE -ne 0) { $ok = $false }
}

Write-Host "`n== Etapa 2: verificacion estatica de controles ==" -ForegroundColor Cyan
& $php .\verificar_controles.php
if ($LASTEXITCODE -ne 0) { $ok = $false }

Write-Host "`n== Etapa 3: respaldo sin cifrar fuera del repositorio ==" -ForegroundColor Cyan
$sqlPlano = Get-ChildItem -Filter *.sql -ErrorAction SilentlyContinue
if ($sqlPlano) {
    Write-Host "[FALLA] Hay respaldos .sql sin cifrar en el repositorio: $($sqlPlano.Name -join ', ')" -ForegroundColor Red
    $ok = $false
} else {
    Write-Host "[PASA]  No hay respaldos .sql sin cifrar" -ForegroundColor Green
}

Write-Host ""
if ($ok) { Write-Host "PIPELINE OK" -ForegroundColor Green; exit 0 }
else     { Write-Host "PIPELINE FALLIDO" -ForegroundColor Red; exit 1 }
