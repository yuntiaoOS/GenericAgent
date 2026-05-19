@echo off
setlocal
cd /d "%~dp0"

rem ============================================================================
rem  Cursor My Machines Worker 一键启动（由 run_gui.bat / run_cli.bat 调用）
rem ----------------------------------------------------------------------------
rem  前置（首次）:
rem    1. 安装 Cursor CLI: irm https://cursor.com/install?win32=true ^| iex
rem    2. agent login
rem    3. mykey.py 中 cursor_cloud_config 配置 env_type=machine, env_name=...
rem  网络: 出站 443 可达 api2.cursor.sh / api2direct.cursor.sh（常经代理/TUN）
rem  跳过本脚本: set SKIP_CURSOR_WORKER=1
rem ============================================================================

if /I "%SKIP_CURSOR_WORKER%"=="1" (
  echo [Info] 已跳过 Cursor worker（SKIP_CURSOR_WORKER=1）
  exit /b 0
)

set "PY312=C:\Users\Administrator\AppData\Local\Programs\Python\Python312\python.exe"
if exist "%PY312%" (
  set "PY_CMD=%PY312%"
) else (
  set "PY_CMD=py -3.12"
)

for /f "delims=" %%A in ('"%PY_CMD%" -c "import mykey;c=getattr(mykey,'cursor_cloud_config',{});print(c.get('env_name','') if str(c.get('env_type','')).lower()=='machine' else '')" 2^>nul') do set "WORKER_NAME=%%A"

if not defined WORKER_NAME (
  echo [Info] mykey 未启用 env_type=machine，跳过 Cursor worker
  exit /b 0
)

where agent >nul 2>&1
if errorlevel 1 (
  echo [WARN] 未找到 agent 命令。请先安装并登录 Cursor CLI，或手动运行:
  echo        agent worker start --name %WORKER_NAME% --worker-dir "%CD%"
  exit /b 0
)

powershell -NoProfile -Command "$n='%WORKER_NAME%'; $p=Get-CimInstance Win32_Process -Filter \"Name='node.exe'\" -EA SilentlyContinue | Where-Object { $_.CommandLine -and $_.CommandLine -match 'worker' -and $_.CommandLine -match [regex]::Escape($n) }; if ($p) { exit 0 } else { exit 1 }"
if %errorlevel%==0 (
  echo [OK] Cursor worker 已在运行: %WORKER_NAME%
  exit /b 0
)

echo [Info] 正在新窗口启动 Cursor worker: %WORKER_NAME%
echo [Info] 工作目录: %CD%
start "Cursor Worker - %WORKER_NAME%" /D "%~dp0" cmd /k agent worker start --name "%WORKER_NAME%" --worker-dir "%~dp0"
timeout /t 2 /nobreak >nul

endlocal
exit /b 0
