@echo off
setlocal
set L=C:\topaz\install.log
set D=C:\topaz\drivers\CreekTouch
set T=C:\topaz\stage\CreekTouch-extract
set Z=%~1
if "%Z%"=="" set Z=%~dp0CreekTouch-arm64.zip

if not exist C:\topaz mkdir C:\topaz
echo [%date% %time%] staging start, zip=%Z% >> %L%

net session >nul 2>&1
if errorlevel 1 (
  echo ERRORE: servono privilegi amministrativi >> %L%
  echo ERRORE: servono privilegi amministrativi
  exit /b 1
)

if not exist "%Z%" (
  echo ERRORE: zip non trovato: %Z% >> %L%
  echo ERRORE: zip non trovato: %Z%
  exit /b 2
)

if exist "%T%" rmdir /s /q "%T%"
mkdir "%T%"
powershell -NoProfile -Command "Expand-Archive -Force -Path '%Z%' -DestinationPath '%T%'" >> %L% 2>&1
if errorlevel 1 (
  echo ERRORE: estrazione zip fallita >> %L%
  exit /b 3
)

for %%X in (CreekTouch.sys CreekTouch.inf CreekTouch.cat topaz-woa-test.cer devcon.exe) do (
  if not exist "%T%\%%X" (
    echo ERRORE: nello zip manca %%X >> %L%
    echo ERRORE: nello zip manca %%X
    exit /b 4
  )
)

if not exist "%D%" mkdir "%D%"
xcopy /y /i "%T%\*" "%D%\" >> %L% 2>&1
if errorlevel 1 (
  echo ERRORE: copia in %D% fallita >> %L%
  exit /b 5
)

for %%X in (CreekTouch.sys CreekTouch.inf CreekTouch.cat topaz-woa-test.cer devcon.exe) do (
  if not exist "%D%\%%X" (
    echo ERRORE: dopo la copia manca %%X >> %L%
    exit /b 6
  )
)

echo [%date% %time%] staging ok, avvio install.cmd >> %L%
call "%~dp0install.cmd"
set RC=%errorlevel%
echo install.cmd exit %RC% >> %L%
exit /b %RC%
