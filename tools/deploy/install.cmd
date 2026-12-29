@echo off
setlocal
set L=C:\topaz\install.log
set D=C:\topaz\drivers\CreekTouch
set F=C:\topaz\installed.flag

if exist "%F%" exit /b 0

echo [%date% %time%] install start >> %L%

net session >nul 2>&1
if errorlevel 1 (
  echo ERRORE: servono privilegi amministrativi >> %L%
  exit /b 1
)

for %%X in (CreekTouch.sys CreekTouch.inf CreekTouch.cat topaz-woa-test.cer devcon.exe) do (
  if not exist "%D%\%%X" (
    echo ERRORE: file mancante %%X >> %L%
    exit /b 2
  )
)

certutil -addstore -f Root "%D%\topaz-woa-test.cer" >> %L% 2>&1
if errorlevel 1 (
  echo ERRORE: certutil Root >> %L%
  exit /b 3
)
certutil -addstore -f TrustedPublisher "%D%\topaz-woa-test.cer" >> %L% 2>&1
if errorlevel 1 (
  echo ERRORE: certutil TrustedPublisher >> %L%
  exit /b 4
)

"%D%\devcon.exe" install "%D%\CreekTouch.inf" Root\CreekTouch >> %L% 2>&1
set RC=%errorlevel%
echo devcon exit %RC% >> %L%
if not "%RC%"=="0" (
  echo ERRORE: devcon install fallito, flag non creata >> %L%
  exit /b 5
)

echo ok > "%F%"
echo [%date% %time%] install done >> %L%
exit /b 0
