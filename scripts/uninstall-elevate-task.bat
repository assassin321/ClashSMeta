@echo off
chcp 65001 >nul
title 卸载 Elevate Task - clashsmeta

:: 需要管理员权限运行
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo 请以管理员身份运行此脚本！
    pause
    exit /b 1
)

echo 正在卸载 Elevate Task...

set "TASK_DIR=%USERPROFILE%\AppData\Roaming\clashsmeta\tasks"

:: 删除计划任务
schtasks /delete /tn "clashsmeta-run" /f

if %errorlevel% equ 0 (
    echo ✓ 计划任务已删除
) else (
    echo ℹ 计划任务不存在或已删除
)

:: 清理任务目录文件
if exist "%TASK_DIR%\clashsmeta-run.exe" (
    del /F /Q "%TASK_DIR%\clashsmeta-run.exe"
    echo ✓ clashsmeta-run.exe 已删除
)

if exist "%TASK_DIR%\clashsmeta-run.xml" (
    del /F /Q "%TASK_DIR%\clashsmeta-run.xml"
    echo ✓ clashsmeta-run.xml 已删除
)

if exist "%TASK_DIR%\param.txt" (
    del /F /Q "%TASK_DIR%\param.txt"
    echo ✓ param.txt 已删除
)

echo ✓ Elevate Task 卸载完成！
pause