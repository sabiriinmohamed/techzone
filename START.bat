@echo off
setlocal EnableExtensions DisableDelayedExpansion
title TECHZONE Website

echo.
echo  ==================================================
echo    TECHZONE - Electronics Store
echo  ==================================================
echo.

rem --- 1. Go to the folder that contains this file ---
cd /d "%~dp0" 2>nul
if errorlevel 1 goto no_folder
if not exist "package.json" goto no_project
if not exist "src\main.jsx" goto no_project
if not exist "server\index.js" goto no_project

rem --- 2. Check Node.js and npm ---
where node >nul 2>nul
if errorlevel 1 if exist "%ProgramFiles%\nodejs\node.exe" set "PATH=%ProgramFiles%\nodejs;%PATH%"
where node >nul 2>nul
if errorlevel 1 goto no_node
where npm.cmd >nul 2>nul
if errorlevel 1 goto no_npm
node -e "const [a,b]=process.versions.node.split('.').map(Number);process.exit((a===22&&b>=13)||a>=24?0:1)"
if errorlevel 1 goto old_node
for /f "delims=" %%v in ('node --version') do echo  [OK] Node.js %%v and npm found.

rem --- 3. Install dependencies if they are missing or incomplete ---
set "NEEDS_WEB="
set "NEEDS_API="
if not exist "node_modules\.package-lock.json" set "NEEDS_WEB=1"
if not exist "node_modules\vite\package.json" set "NEEDS_WEB=1"
if not exist "server\node_modules\.package-lock.json" set "NEEDS_API=1"
if not exist "server\node_modules\express\package.json" set "NEEDS_API=1"
if not defined NEEDS_WEB if not defined NEEDS_API goto installed

echo  [..] First start: installing dependencies.
echo       This needs the internet and can take a few minutes.
echo.
if not defined NEEDS_WEB goto install_api
echo  Website:
call npm.cmd install
if errorlevel 1 goto install_failed
if not exist "node_modules\vite\package.json" goto install_failed

:install_api
if not defined NEEDS_API goto installed
echo.
echo  Backend:
pushd server
call npm.cmd install
if errorlevel 1 goto install_failed
popd
if not exist "server\node_modules\express\package.json" goto install_failed

:installed
echo  [OK] Dependencies are installed.

rem --- 4. Start the backend and the website, then open the browser ---
rem     scripts\start.mjs finds free ports and creates the database on the first start.
echo  [..] Starting the backend and the website.
node "scripts\start.mjs" --open
if errorlevel 1 goto server_failed
goto finish

:no_folder
echo  [ERROR] The project folder could not be opened.
echo          Copy the TECHZONE folder to your Desktop or Documents and try again.
goto failed

:no_project
echo  [ERROR] The project files were not found next to START.bat.
echo          If you opened this from inside the ZIP, right-click the ZIP,
echo          choose "Extract All", then run START.bat in the extracted folder.
goto failed

:no_node
echo  [ERROR] Node.js is not installed.
echo          1. Download the LTS version from https://nodejs.org
echo          2. Install it with the default options.
echo          3. Double-click START.bat again.
goto failed

:no_npm
echo  [ERROR] Node.js was found, but npm is missing.
echo          Reinstall the LTS version from https://nodejs.org
echo          with the default options, then try again.
goto failed

:old_node
echo  [ERROR] This Node.js version is not supported:
node --version
echo          TECHZONE needs version 22.13 or newer in the 22 series,
echo          or version 24 and above.
echo          Install the LTS version from https://nodejs.org and try again.
goto failed

:install_failed
echo.
echo  [ERROR] The dependencies could not be installed.
echo          - Check your internet connection.
echo          - A school or office network may block npm. Try another network.
echo          - Delete the node_modules folder if it exists.
echo          Then double-click START.bat again.
goto failed

:server_failed
echo.
echo  [ERROR] The website stopped because of a problem. See the message above.
echo          If it mentions a missing module, delete the node_modules folders
echo          (in this folder and in "server") and double-click START.bat again.
goto failed

:failed
echo.
pause
exit /b 1

:finish
echo.
pause
exit /b 0
