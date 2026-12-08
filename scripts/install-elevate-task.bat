@echo off
chcp 65001 >nul
title 安装 Elevate Task - clashsmeta

:: 需要管理员权限运行
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo 请以管理员身份运行此脚本！
    pause
    exit /b 1
)

echo 正在安装 Elevate Task...

:: 脚本在 resources\files 目录下，往上一级是 resources，再往上一级是软件根目录
set "SCRIPT_DIR=%~dp0"
:: 移除末尾的反斜杠
if "%SCRIPT_DIR:~-1%"=="\" set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"
:: resources\files -> resources -> 软件根目录
set "APP_DIR=%SCRIPT_DIR%\..\.."
for %%i in ("%APP_DIR%") do set "APP_DIR=%%~fi"
set "TASK_DIR=%USERPROFILE%\AppData\Roaming\clashsmeta\tasks"

echo 软件目录: %APP_DIR%
echo 任务目录: %TASK_DIR%

:: 确保任务目录存在
if not exist "%TASK_DIR%" mkdir "%TASK_DIR%"

:: 复制 clashsmeta-run.exe 到任务目录（就在同一目录下）
if exist "%SCRIPT_DIR%\clashsmeta-run.exe" (
    copy /Y "%SCRIPT_DIR%\clashsmeta-run.exe" "%TASK_DIR%\clashsmeta-run.exe"
    echo ✓ clashsmeta-run.exe 已复制
) else (
    echo ✗ 未找到 clashsmeta-run.exe
    echo 期望路径: %SCRIPT_DIR%\clashsmeta-run.exe
    pause
    exit /b 1
)

:: 创建 XML 任务文件
set "XML_FILE=%TASK_DIR%\clashsmeta-run.xml"
(
echo ^<?xml version="1.0" encoding="UTF-16"?^>
echo ^<Task version="1.2" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task"^>
echo   ^<Triggers /^>
echo   ^<Principals^>
echo     ^<Principal id="Author"^>
echo       ^<LogonType^>InteractiveToken^</LogonType^>
echo       ^<RunLevel^>HighestAvailable^</RunLevel^>
echo     ^</Principal^>
echo   ^</Principals^>
echo   ^<Settings^>
echo     ^<MultipleInstancesPolicy^>Parallel^</MultipleInstancesPolicy^>
echo     ^<DisallowStartIfOnBatteries^>false^</DisallowStartIfOnBatteries^>
echo     ^<StopIfGoingOnBatteries^>false^</StopIfGoingOnBatteries^>
echo     ^<AllowHardTerminate^>false^</AllowHardTerminate^>
echo     ^<StartWhenAvailable^>false^</StartWhenAvailable^>
echo     ^<RunOnlyIfNetworkAvailable^>false^</RunOnlyIfNetworkAvailable^>
echo     ^<IdleSettings^>
echo       ^<StopOnIdle^>false^</StopOnIdle^>
echo       ^<RestartOnIdle^>false^</RestartOnIdle^>
echo     ^</IdleSettings^>
echo     ^<AllowStartOnDemand^>true^</AllowStartOnDemand^>
echo     ^<Enabled^>true^</Enabled^>
echo     ^<Hidden^>false^</Hidden^>
echo     ^<RunOnlyIfIdle^>false^</RunOnlyIfIdle^>
echo     ^<WakeToRun^>false^</WakeToRun^>
echo     ^<ExecutionTimeLimit^>PT0S^</ExecutionTimeLimit^>
echo     ^<Priority^>3^</Priority^>
echo   ^</Settings^>
echo   ^<Actions Context="Author"^>
echo     ^<Exec^>
echo       ^<Command^>"%TASK_DIR%\clashsmeta-run.exe"^</Command^>
echo       ^<Arguments^>"%APP_DIR%\clashsmeta.exe"^</Arguments^>
echo     ^</Exec^>
echo   ^</Actions^>
echo ^</Task^>
) > "%XML_FILE%"

:: 创建计划任务
schtasks /create /tn "clashsmeta-run" /xml "%XML_FILE%" /f

if %errorlevel% equ 0 (
    echo ✓ Elevate Task 安装成功！
) else (
    echo ✗ 安装失败，错误码：%errorlevel%
)

pause