@echo off
setlocal
rem Locate the installed Visual Studio C++ toolchain (Community/Professional/Enterprise/BuildTools).
set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" exit /b 1
set "VSROOT="
for /f "usebackq tokens=*" %%i in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "VSROOT=%%i"
if not defined VSROOT exit /b 1
call "%VSROOT%\Common7\Tools\VsDevCmd.bat" -arch=x64 -host_arch=x64 >nul
if errorlevel 1 exit /b 1
if not exist "%~dp0..\artifacts" mkdir "%~dp0..\artifacts"
if not exist "%~dp0..\artifacts\DirtTownMenu-0.6.3" mkdir "%~dp0..\artifacts\DirtTownMenu-0.6.3"
ml64 /nologo /c /Fo"%~dp0..\artifacts\winmm_proxy.obj" "%~dp0winmm_proxy.asm"
if errorlevel 1 exit /b 1
ml64 /nologo /c /Fo"%~dp0..\artifacts\terrain_camera.obj" "%~dp0terrain_camera.asm"
if errorlevel 1 exit /b 1
cl /nologo /std:c++20 /EHsc /O2 /MT /LD "%~dp0bridge.cpp" "%~dp0..\artifacts\winmm_proxy.obj" "%~dp0..\artifacts\terrain_camera.obj" /Fo:"%~dp0..\artifacts\bridge10.obj" /link user32.lib bcrypt.lib /DEF:"%~dp0winmm_proxy.def" /IMPLIB:"%~dp0..\artifacts\winmm.lib" /OUT:"%~dp0..\artifacts\DirtTownMenu-0.6.3\winmm.dll"
exit /b %errorlevel%
