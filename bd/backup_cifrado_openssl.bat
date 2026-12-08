
@echo off
setlocal

REM Componente 3 - Motores de Bases de Datos
REM Respaldo y cifrado mediante OpenSSL

set "DB=db_auditoria_medica"
set "DB_USER=backup_lab"
set "BACKUP_DIR=C:\Auditoria_Final\Backups"
set "DUMP=C:\xampp\mysql\bin\mysqldump.exe"

if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%"

REM Generar respaldo de la base de datos
"%DUMP%" -h 127.0.0.1 -P 3306 -u %DB_USER% -p --single-transaction --quick --triggers %DB% > "%BACKUP_DIR%\respaldo_exportado.sql"

if errorlevel 1 goto error

REM Cifrar respaldo con AES-256-CBC y PBKDF2
openssl enc -aes-256-cbc -salt -pbkdf2 -iter 600000 -in "%BACKUP_DIR%\respaldo_exportado.sql" -out "%BACKUP_DIR%\respaldo_exportado.enc"

if errorlevel 1 goto error

REM Descifrar para verificar la integridad
openssl enc -d -aes-256-cbc -pbkdf2 -iter 600000 -in "%BACKUP_DIR%\respaldo_exportado.enc" -out "%BACKUP_DIR%\respaldo_verificado.sql"

if errorlevel 1 goto error

REM Comparar ambos archivos
fc /b "%BACKUP_DIR%\respaldo_exportado.sql" "%BACKUP_DIR%\respaldo_verificado.sql"

if errorlevel 1 goto error

REM Eliminar respaldos temporales sin cifrar
del "%BACKUP_DIR%\respaldo_exportado.sql"
del "%BACKUP_DIR%\respaldo_verificado.sql"

echo Respaldo cifrado y verificado correctamente.
exit /b 0

:error
echo Error durante el procedimiento de respaldo.
exit /b 1
