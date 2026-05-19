@echo off
setlocal
cd /d "%~dp0"

rem ============================================================================
rem  GenericAgent GUI 一键启动
rem  1) 若 mykey 配置了 My Machines → 自动启动/检测 Cursor worker 窗口
rem  2) 启动 launch.pyw（Streamlit + 桌面壳）
rem  首次: agent login；mykey 中 cursor_cloud_config + env_type/env_name
rem ============================================================================

set "PY312=C:\Users\Administrator\AppData\Local\Programs\Python\Python312\python.exe"
set "LOG_FILE=%~dp0run_gui.log"

echo ===== [%date% %time%] run_gui.bat start =====>> "%LOG_FILE%"

echo [1/2] Cursor My Machines worker ...
call "%~dp0start_cursor_worker.bat"
echo [2/2] GenericAgent GUI ...

if exist "%PY312%" (
  "%PY312%" -c "import mykey; print('[OK] mykey loaded')" >> "%LOG_FILE%" 2>&1
  if errorlevel 1 (
    echo [ERROR] mykey.py 加载失败，详情见 run_gui.log
    pause
    exit /b 1
  )
  "%PY312%" launch.pyw >> "%LOG_FILE%" 2>&1
) else (
  py -3.12 -c "import mykey; print('[OK] mykey loaded')" >> "%LOG_FILE%" 2>&1
  if errorlevel 1 (
    echo [ERROR] mykey.py 加载失败，详情见 run_gui.log
    pause
    exit /b 1
  )
  py -3.12 launch.pyw >> "%LOG_FILE%" 2>&1
)

if errorlevel 1 (
  echo [ERROR] GUI 启动失败，详情见 run_gui.log
  pause
  exit /b 1
)

endlocal
