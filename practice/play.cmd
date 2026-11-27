@echo off
setlocal
chcp 65001 >nul
set "swipl=%ProgramFiles%\swipl\bin\swipl.exe"
if not exist "%swipl%" set "swipl=swipl.exe"
"%swipl%" -q -s "%~dp0archive.pl" -g start
