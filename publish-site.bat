@echo off
title Publish portfolio to GitHub Pages
cd /d "%~dp0"
echo.
echo  Publishing muhammadshahidusman.github.io
echo  ----------------------------------------

for /f "delims=" %%b in ('git branch --show-current') do set BR=%%b
echo  Current branch: %BR%
echo.

if exist "assets\img\flash-flood-map.webp" (
  echo  Removing unpublished flash flood map image...
  git rm -q -f --ignore-unmatch "assets/img/flash-flood-map.webp"
  if exist "assets\img\flash-flood-map.webp" del /q "assets\img\flash-flood-map.webp"
)

echo  [1/3] Saving changes (commit)...
git add -A || goto fail
git reset -q -- publish-site.bat
git diff --cached --quiet
if errorlevel 1 (
  git commit -q -m "Update portfolio" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>" -m "Claude-Session: https://claude.ai/code/session_01Japdb1kNcSXgNWWmQAKsyu" || goto fail
  echo        Committed.
) else (
  echo        Nothing new to commit.
)

if /i "%BR%"=="main" goto push
echo  [2/3] Merging %BR% into main...
git checkout -q main || goto fail
git merge --no-edit %BR% || goto fail
echo        Merged.

:push
echo  [3/3] Pushing to GitHub...
git push origin main || goto fail
echo.
echo  DONE. The live site updates in 1-2 minutes:
echo  https://muhammadshahidusman.github.io
echo.
pause
exit /b 0

:fail
echo.
echo  STOPPED: the step above failed. Nothing after it was run.
echo  Take a screenshot of this window and send it to Claude.
echo.
pause
exit /b 1
