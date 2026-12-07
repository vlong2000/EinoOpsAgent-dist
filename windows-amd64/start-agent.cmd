@echo off
setlocal
cd /d "%~dp0"

if not exist ".env" (
    copy /y ".env.example" ".env" >nul
    echo Created .env. Set OPENAI_API_KEY and run again.
    pause
    exit /b 1
)

set "AGENT_KEY="
for /f "usebackq tokens=1,* delims==" %%A in (".env") do (
    if /i "%%A"=="OPENAI_API_KEY" set "AGENT_KEY=%%B"
)

if not defined AGENT_KEY goto :needkey
if /i "%AGENT_KEY%"=="sk-xxx" goto :needkey

echo Starting eino-ops-agent...
echo.
echo Web console: http://localhost:8080/
echo Press Ctrl+C to stop.
echo.
"%~dp0eino-ops-agent.exe"

set "AGENT_EXIT=%ERRORLEVEL%"
echo.
if not "%AGENT_EXIT%"=="0" echo eino-ops-agent exited with code %AGENT_EXIT%.
pause
exit /b %AGENT_EXIT%

:needkey
echo Set a valid OPENAI_API_KEY in .env first.
pause
exit /b 1