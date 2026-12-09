@echo off
rem Copies ErrorLogCollector.4dbase into ELCTestHost\Components so that the test host uses the current component.
rem ELCTestHost\Components is committed to the repository. After changing the component source,
rem run this script and commit the source and the copy together.
setlocal
set "ROOT=%~dp0.."
set "SRC=%ROOT%\ErrorLogCollector.4dbase"
set "DEST=%ROOT%\ELCTestHost\Components\ErrorLogCollector.4dbase"

if exist "%DEST%" rmdir /s /q "%DEST%"
mkdir "%DEST%"
rem Copy only the Project folder (skip DerivedData created by 4D)
robocopy "%SRC%\Project" "%DEST%\Project" /E /XD DerivedData /XF .DS_Store >nul
if %ERRORLEVEL% GEQ 8 (
  echo Copy failed.
  exit /b 1
)
echo Copied to: %DEST%
endlocal
