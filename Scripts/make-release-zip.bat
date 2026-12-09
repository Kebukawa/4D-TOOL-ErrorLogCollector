@echo off
rem Builds the ZIP to attach to a GitHub release: build\4D-TOOL-ErrorLogCollector.zip
rem It contains ErrorLogCollector.4dbase as source (the component is not compiled).
setlocal
set "ROOT=%~dp0.."
set "BUILD=%ROOT%\build"
set "STAGE=%BUILD%\stage"
set "ZIP=%BUILD%\4D-TOOL-ErrorLogCollector.zip"

if exist "%STAGE%" rmdir /s /q "%STAGE%"
if exist "%ZIP%" del /q "%ZIP%"
mkdir "%STAGE%\ErrorLogCollector.4dbase"
robocopy "%ROOT%\ErrorLogCollector.4dbase\Project" "%STAGE%\ErrorLogCollector.4dbase\Project" /E /XD DerivedData /XF .DS_Store >nul
if %ERRORLEVEL% GEQ 8 (
  echo Copy failed.
  exit /b 1
)
powershell -NoProfile -Command "Compress-Archive -Path '%STAGE%\ErrorLogCollector.4dbase' -DestinationPath '%ZIP%'"
rmdir /s /q "%STAGE%"
echo Created: %ZIP%
endlocal
