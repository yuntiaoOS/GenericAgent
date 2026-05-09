@echo off
setlocal
cd /d "%~dp0"

set "PY312=C:\Users\Administrator\AppData\Local\Programs\Python\Python312\python.exe"
set "LOG_FILE=%~dp0run_gui.log"

echo ===== [%date% %time%] run_gui.bat start =====>> "%LOG_FILE%"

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
