@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Notes_master - Git auto commit

cd /d "%~dp0"
if errorlevel 1 goto :failed

where git >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Git was not found. Install Git and add it to PATH.
    goto :failed
)

git rev-parse --is-inside-work-tree >nul 2>&1
if errorlevel 1 goto :failed

set "CURRENT_BRANCH="
for /f "delims=" %%B in ('git symbolic-ref --quiet --short HEAD') do set "CURRENT_BRANCH=%%B"
if not "%CURRENT_BRANCH%"=="master" (
    echo [ERROR] Expected branch master. Current branch: %CURRENT_BRANCH%
    echo No files have been staged or committed by this script.
    goto :failed
)

set "COMMIT_TIME="
for /f "delims=" %%T in ('powershell.exe -NoProfile -Command "Get-Date -Format 'yyyy-MM-dd HH:mm:ss'"') do set "COMMIT_TIME=%%T"
if not defined COMMIT_TIME (
    echo [ERROR] Could not read the current time.
    goto :failed
)

echo Repository: %CD%
echo Branch: %CURRENT_BRANCH%
echo Commit message: %COMMIT_TIME%
echo.

git add --all
if errorlevel 1 goto :failed

git diff --cached --quiet --exit-code
if errorlevel 2 goto :failed
if not errorlevel 1 (
    echo [INFO] No changes to commit.
    goto :push
)

git commit -m "%COMMIT_TIME%"
if errorlevel 1 goto :failed

echo.
echo [OK] Changes committed locally.

:push
echo.
echo Pushing to origin/master...
git push origin master
if errorlevel 1 (
    echo [ERROR] Push failed. Local commits are preserved.
    echo Check network, authentication, or remote branch updates.
    goto :failed
)
echo [OK] Push completed.
goto :done

:failed
echo.
echo [ERROR] Auto commit or push failed. Review the messages above.
echo Any files already staged are left staged; no changes are discarded.
pause
exit /b 1

:done
echo.
pause
exit /b 0
