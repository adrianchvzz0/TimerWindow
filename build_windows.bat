@echo off
setlocal enabledelayedexpansion

REM Limpiar builds anteriores
echo Limpiando builds anteriores...
rmdir /s /q build dist >nul 2>&1

REM Verificar que los archivos necesarios existan
if not exist "app_icon.ico" (
    echo Error: No se encontro app_icon.ico
    pause
    exit /b 1
)

if not exist "estratecaTracker.py" (
    echo Error: No se encontro estratecaTracker.py
    pause
    exit /b 1
)

REM Crear el ejecutable con PyInstaller
echo Creando el ejecutable con PyInstaller...
python -m PyInstaller ^
  --noconfirm ^
  --onefile ^
  --windowed ^
  --icon=app_icon.ico ^
  --add-data "app_icon.ico;." ^
  --name "EstratecaTracker" ^
  --version-file=file_version_info.txt ^
  estratecaTracker.py

if %ERRORLEVEL% NEQ 0 (
    echo Error al crear el ejecutable con PyInstaller
    pause
    exit /b 1
)

REM Crear archivo de información de versión si no existe
if not exist "file_version_info.txt" (
    echo Creando archivo de informacion de version...
    echo # UTF-8 > file_version_info.txt
    echo VSVersionInfo( >> file_version_info.txt
    echo   ffi=FixedFileInfo( >> file_version_info.txt
    echo     filevers=(1, 0, 0, 0), >> file_version_info.txt
    echo     prodvers=(1, 0, 0, 0), >> file_version_info.txt
    echo     mask=0x3f, >> file_version_info.txt
    echo     flags=0x0, >> file_version_info.txt
    echo     OS=0x40004, >> file_version_info.txt
    echo     fileType=0x1, >> file_version_info.txt
    echo     subtype=0x0, >> file_version_info.txt
    echo     date=(0, 0) >> file_version_info.txt
    echo   ), >> file_version_info.txt
    echo   kids=[ >> file_version_info.txt
    echo     StringFileInfo( >> file_version_info.txt
    echo       [ >> file_version_info.txt
    echo         StringTable( >> file_version_info.txt
    echo           u'040904b0', >> file_version_info.txt
    echo           [StringStruct(u'CompanyName', u'Estrateca'), >> file_version_info.txt
    echo           StringStruct(u'FileDescription', u'Estrateca Tracker'), >> file_version_info.txt
    echo           StringStruct(u'FileVersion', u'1.0.0'), >> file_version_info.txt
    echo           StringStruct(u'InternalName', u'EstratecaTracker'), >> file_version_info.txt
    echo           StringStruct(u'LegalCopyright', u'Copyright 2025 Estrateca'), >> file_version_info.txt
    echo           StringStruct(u'OriginalFilename', u'EstratecaTracker.exe'), >> file_version_info.txt
    echo           StringStruct(u'ProductName', u'Estrateca Tracker'), >> file_version_info.txt
    echo           StringStruct(u'ProductVersion', u'1.0.0')]) >> file_version_info.txt
    echo       ] >> file_version_info.txt
    echo     ), >> file_version_info.txt
    echo     VarFileInfo([VarStruct(u'Translation', [1033, 1200])]) >> file_version_info.txt
    echo   ] >> file_version_info.txt
    echo ) >> file_version_info.txt
)

REM Crear instalador con Inno Setup (si está instalado)
set INNO_PATH="C:\Program Files (x86)\Inno Setup 6\ISCC.exe"
if exist %INNO_PATH% (
    echo Creando script de Inno Setup...
    echo #define MyAppName "Estrateca Tracker" > "setup_script.iss"
    echo #define MyAppVersion "1.0" >> "setup_script.iss"
    echo #define MyAppPublisher "Estrateca" >> "setup_script.iss"
    echo #define MyAppExeName "EstratecaTracker.exe" >> "setup_script.iss"
    echo #define MyAppAssocName "Estrateca Tracker File" >> "setup_script.iss"
    echo #define MyAppAssocExt ".estrateca" >> "setup_script.iss"
    echo #define MyAppAssocKey StringChange(MyAppAssocName, " ", "") + MyAppAssocExt >> "setup_script.iss"
    echo >> "setup_script.iss"
    echo [Setup] >> "setup_script.iss"
    echo AppId={{E3D5F3A1-1234-5678-90AB-CDEF12345678} >> "setup_script.iss"
    echo AppName={#MyAppName} >> "setup_script.iss"
    echo AppVersion={#MyAppVersion} >> "setup_script.iss"
    echo AppPublisher={#MyAppPublisher} >> "setup_script.iss"
    echo DefaultDirName={autopf}\{#MyAppName} >> "setup_script.iss"
    echo DefaultGroupName={#MyAppName} >> "setup_script.iss"
    echo AllowNoIcons=yes >> "setup_script.iss"
    echo OutputDir=dist >> "setup_script.iss"
    echo OutputBaseFilename=EstratecaTracker_Setup >> "setup_script.iss"
    echo Compression=lzma >> "setup_script.iss"
    echo SolidCompression=yes >> "setup_script.iss"
    echo WizardStyle=modern >> "setup_script.iss"
    echo >> "setup_script.iss"
    echo [Languages] >> "setup_script.iss"
    echo Name: "english"; MessagesFile: "compiler:Default.isl" >> "setup_script.iss"
    echo >> "setup_script.iss"
    echo [Tasks] >> "setup_script.iss"
    echo Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked >> "setup_script.iss"
    echo >> "setup_script.iss"
    echo [Files] >> "setup_script.iss"
    echo Source: "dist\EstratecaTracker\{#MyAppExeName}"; DestDir: "{app}"; Flags: ignoreversion >> "setup_script.iss"
    echo Source: "dist\EstratecaTracker\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs >> "setup_script.iss"
    echo >> "setup_script.iss"
    echo [Icons] >> "setup_script.iss"
    echo Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}" >> "setup_script.iss"
    echo Name: "{group}\{cm:UninstallProgram,{#MyAppName}}"; Filename: "{uninstallexe}" >> "setup_script.iss"
    echo Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon >> "setup_script.iss"
    echo >> "setup_script.iss"
    echo [Run] >> "setup_script.iss"
    echo Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent >> "setup_script.iss"

    echo Creando instalador con Inno Setup...
    %INNO_PATH% "setup_script.iss"
    
    if %ERRORLEVEL% EQU 0 (
        echo Instalador creado exitosamente en dist\EstratecaTracker_Setup.exe
    ) else (
        echo Error al crear el instalador con Inno Setup
    )
) else (
    echo Inno Setup no encontrado. Creando solo el ejecutable...
    echo Para crear un instalador, instala Inno Setup desde: http://www.jrsoftware.org/isdl.php
)

REM Crear un archivo README.txt
echo Creando README.txt...
echo INSTRUCCIONES DE INSTALACIu00d3N > dist\README.txt
echo ========================== >> dist\README.txt
echo. >> dist\README.txt
echo Para usuarios Windows: >> dist\README.txt
echo. >> dist\README.txt
echo Si tiene el instalador (EstratecaTracker_Setup.exe): >> dist\README.txt
echo 1. Ejecute EstratecaTracker_Setup.exe >> dist\README.txt
echo 2. Siga las instrucciones del asistente de instalaciu00f3n >> dist\README.txt
echo. >> dist\README.txt
echo Si solo tiene el ejecutable: >> dist\README.txt
echo 1. Copie el archivo EstratecaTracker.exe a la ubicaciu00f3n que desee >> dist\README.txt
echo 2. Ejecute EstratecaTracker.exe >> dist\README.txt
echo. >> dist\README.txt
echo Para desinstalar: >> dist\README.txt
echo - Si usu00f3 el instalador: vaya a Panel de Control > Programas > Desinstalar un programa >> dist\README.txt
echo - Si copiu00f3 el ejecutable: simplemente elimine el archivo >> dist\README.txt

echo.
echo Proceso completado!
echo.
echo Archivos generados:
echo - dist\EstratecaTracker: Carpeta con el ejecutable y archivos necesarios
if exist "dist\EstratecaTracker_Setup.exe" (
    echo - dist\EstratecaTracker_Setup.exe: Instalador de la aplicaciu00f3n
)
echo.
echo Para distribuir la aplicaciu00f3n, comparta el instalador o la carpeta comprimida.
echo.

pause