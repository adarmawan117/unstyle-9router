@echo off
setlocal

set "CSS_DIR=%ProgramFiles%\FlyEnv-Data\env\node\node_modules\9router\app\.next-cli-build\static\css"
set "NODE_DIR=%ProgramFiles%\FlyEnv-Data\env\node"
if exist "%NODE_DIR%\node.exe" set "PATH=%NODE_DIR%;%PATH%"
set "NODE_EXE=%NODE_DIR%\node.exe"
if not exist "%NODE_EXE%" set "NODE_EXE=node"

echo ==================================================
echo  9Router Rollback: Kembalikan UI Liquid Glass Asli
echo ==================================================
echo.

if not exist "%CSS_DIR%" goto :missing_dir

echo [1/2] Mencari file CSS utama 9router...
pushd "%CSS_DIR%"
for /f "delims=" %%F in ('node -e "const fs=require('fs');const match=fs.readdirSync('.').filter(f=>f.endsWith('.css')).find(f=>fs.readFileSync(f,'utf8').includes('.lg-glass'));if(!match)process.exit(2);console.log(match);"') do set "CSS_FILE=%%F"
popd

if not defined CSS_FILE goto :missing_target
set "TARGET=%CSS_DIR%\%CSS_FILE%"
if not exist "%TARGET%" goto :missing_target
echo [OK] Target ditemukan: %TARGET%

set "BACKUP=%TARGET%.bak"
if not exist "%BACKUP%" goto :no_backup

echo [2/2] Mengembalikan file dari backup asli...
copy /y "%BACKUP%" "%TARGET%" >nul
if errorlevel 1 goto :copy_err
echo [OK] File dipulihkan dari: %BACKUP%
goto :done

:no_backup
echo [2/2] Backup tidak ditemukan, menghapus blok patch secara langsung...
"%NODE_EXE%" -e "const fs=require('fs');const p=process.argv[1];let s=fs.readFileSync(p,'utf8');const start='/* 9ROUTER_NO_LIQUID_GLASS_START */';const end='/* 9ROUTER_NO_LIQUID_GLASS_END */';const i=s.indexOf(start);const j=s.indexOf(end);if(i===-1||j===-1){console.log('[INFO] File sudah dalam kondisi asli.');process.exit(0);}s=s.slice(0,i).replace(/\n+$/,'')+s.slice(j+end.length).replace(/^\n+/,'');fs.writeFileSync(p,s,'utf8');console.log('[OK] Patch berhasil dihapus.');" "%TARGET%"
if errorlevel 1 goto :rollback_err

:done
echo.
echo [SUKSES] Rollback selesai. UI Liquid Glass kembali ke kondisi asli.
echo PENTING: Refresh / hard-reload tab Chrome (Ctrl+Shift+R) agar CSS asli dimuat.
echo.
if not "%~1"=="--nopause" pause
exit /b 0

:missing_dir
echo [ERROR] Folder CSS 9router tidak ditemukan:
echo %CSS_DIR%
if not "%~1"=="--nopause" pause
exit /b 1

:missing_target
echo [ERROR] File CSS dengan class .lg-glass tidak ditemukan di:
echo %CSS_DIR%
if not "%~1"=="--nopause" pause
exit /b 1

:copy_err
echo [ERROR] Gagal menyalin backup! Jalankan sebagai Administrator jika perlu.
if not "%~1"=="--nopause" pause
exit /b 1

:rollback_err
echo [ERROR] Rollback gagal! Jalankan sebagai Administrator jika perlu.
if not "%~1"=="--nopause" pause
exit /b 1
