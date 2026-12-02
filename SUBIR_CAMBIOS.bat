@echo off
chcp 65001 >nul
setlocal
set "REPO=https://github.com/jocris-sistemas/Folios.git"
set "SITIO=https://jocris-sistemas.github.io/Folios/"
cd /d "%~dp0"
title Subir cambios - Folios
echo.
echo  ===== SUBIR CAMBIOS A GITHUB (Folios) =====
echo  Cuenta de GitHub: jocris-sistemas
echo.

where git >nul 2>nul
if errorlevel 1 (
  echo  Falta instalar Git. Se abre la pagina de descarga.
  echo  Instalalo con todo "Next" y luego vuelve a abrir este archivo.
  start https://git-scm.com/download/win
  pause
  exit /b 1
)

if not exist "index.html" (
  echo  No encuentro index.html en esta carpeta.
  pause
  exit /b 1
)

if not exist ".git" git init -b main >nul || goto :error

git remote get-url origin >nul 2>nul
if errorlevel 1 (git remote add origin %REPO%) else (git remote set-url origin %REPO%)
git config user.name "jocris-sistemas"
git config user.email "jocris-sistemas@users.noreply.github.com"

if not exist ".cuenta_jocris" (
  echo  Cambiando el inicio de sesion de GitHub a la cuenta jocris-sistemas.
  echo  Se abrira una ventana para iniciar sesion: entra con la cuenta jocris-sistemas y acepta.
  (echo protocol=https& echo host=github.com& echo.) | git credential reject >nul 2>nul
  echo.
)

git fetch origin || goto :error
git reset -q origin/main >nul 2>nul
git checkout origin/main -- README.md >nul 2>nul

rem Proteccion: si un archivo de esta carpeta es una version VIEJA que ya estuvo publicada,
rem se reemplaza por la de GitHub en lugar de subirla. Asi no se borra lo que Claude publico.
git rev-list --objects origin/main > "%TEMP%\jocris_historial.txt" 2>nul
for /f "delims=" %%F in ('git diff --name-only') do (
  for /f %%H in ('git hash-object "%%F" 2^>nul') do (
    findstr /b /c:"%%H " "%TEMP%\jocris_historial.txt" >nul && (
      echo  %%F era una version vieja: se actualiza con la que ya esta publicada.
      git checkout origin/main -- "%%F"
    )
  )
)
del "%TEMP%\jocris_historial.txt" >nul 2>nul

git add -A
git diff --cached --quiet
if not errorlevel 1 (
  echo  No hay cambios nuevos. La app ya esta al dia.
  echo ok> ".cuenta_jocris"
  echo.
  pause
  exit /b 0
)

git commit -m "Actualizacion %date% %time%" >nul || goto :error
echo  Subiendo a GitHub...
git push -u origin main || goto :error
echo ok> ".cuenta_jocris"

echo.
echo  LISTO. En 1 o 2 minutos se actualiza la app:
echo  %SITIO%
echo  (si no ves los cambios, recarga con Ctrl+F5)
echo.
pause
exit /b 0

:error
echo.
echo  Algo fallo. Toma captura de esta ventana y mandasela a Claude.
pause
exit /b 1
