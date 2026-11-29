@echo off
setlocal
chcp 65001 >nul
if not defined SWIPL_EXE set "SWIPL_EXE=%ProgramFiles%\swipl\bin\swipl.exe"
if not exist "%SWIPL_EXE%" (
    if exist "%TEMP%\jc4002-runtime\swi-full\bin\swipl.exe" (
        set "SWIPL_EXE=%TEMP%\jc4002-runtime\swi-full\bin\swipl.exe"
    ) else (
        set "SWIPL_EXE=swipl.exe"
    )
)
"%SWIPL_EXE%" -q -s "%~dp0treasure.pl"
if errorlevel 1 pause
