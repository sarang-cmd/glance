@echo off
setlocal
rem Runs a PowerShell script from this folder and keeps the window open so you can read the output.
rem Usage: tools\run.cmd <script-name> [arguments]
rem Examples: tools\run.cmd check-env
rem           tools\run.cmd score-run -Phase P02
rem           tools\run.cmd new-variant -Phase P04 -Variant B -Workflow W3
if "%~1"=="" (
  echo Usage: tools\run.cmd ^<script-name^> [arguments]
  echo Scripts: check-env, score-run, new-variant
  echo.
  pause
  exit /b 1
)
set "SCRIPT=%~dp0%~1.ps1"
if not exist "%SCRIPT%" (
  echo Script not found: %SCRIPT%
  echo.
  pause
  exit /b 1
)
set "ARGS="
shift
:loop
if "%~1"=="" goto run
set ARGS=%ARGS% %1
shift
goto loop
:run
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" %ARGS%
set "RC=%ERRORLEVEL%"
echo.
echo Finished with exit code %RC%.
pause
exit /b %RC%
