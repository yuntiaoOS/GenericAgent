@echo off
setlocal
cd /d "%~dp0"

rem ============================================================================
rem  GenericAgent CLI 一键启动
rem  1) 若 mykey 配置了 My Machines → 自动启动/检测 Cursor worker 窗口
rem  2) 启动 agentmain.py
rem  首次: agent login；mykey 中 cursor_cloud_config + env_type/env_name
rem ============================================================================

set "PY312=C:\Users\Administrator\AppData\Local\Programs\Python\Python312\python.exe"

echo [1/2] Cursor My Machines worker ...
call "%~dp0start_cursor_worker.bat"
echo [2/2] GenericAgent CLI ...

if exist "%PY312%" (
  "%PY312%" agentmain.py
) else (
  py -3.12 agentmain.py
)

endlocal
