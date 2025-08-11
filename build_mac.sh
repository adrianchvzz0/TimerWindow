#!/bin/bash

# Activar el entorno virtual
if [ -f "venv/bin/activate" ]; then
    source venv/bin/activate
else
    echo "Error: No se encontró el entorno virtual. Asegúrate de que existe en la carpeta 'venv'"
    exit 1
fi

# Limpiar builds anteriores
echo "Limpiando builds anteriores..."
rm -rf build dist "EstratecaTracker.dmg" "EstratecaTracker.spec" "__pycache__" "*.pyc"

# Verificar que los archivos necesarios existan
if [ ! -f "app_icon.icns" ] || [ ! -f "entitlements.plist" ] || [ ! -f "estratecaTracker.py" ]; then
    echo "Error: Faltan archivos necesarios para la construcción."
    echo "Asegúrate de que los siguientes archivos existan:"
    echo "- app_icon.icns"
    echo "- entitlements.plist"
    echo "- estratecaTracker.py"
    exit 1
fi

# Crear directorios necesarios
mkdir -p dist/.background

# Crear un archivo README.txt temporal si no existe
if [ ! -f "dist/README.txt" ]; then
    echo "Creando archivo README.txt..."
    cat > dist/README.txt << 'EOL'
INSTRUCCIONES DE INSTALACIÓN
===========================

Para usuarios macOS:
1. Arrastre la aplicación EstratecaTracker a su carpeta de Aplicaciones
2. Haga doble clic en la aplicación para ejecutarla
3. Si aparece una advertencia de seguridad, haga clic derecho en la aplicación y seleccione "Abrir"
4. Acepte la advertencia de seguridad si aparece

Notas:
- La aplicación requiere macOS 10.14 o superior
- La primera vez que se ejecute, es posible que necesite darle permisos de accesibilidad en:
  Preferencias del Sistema > Seguridad y Privacidad > Privacidad > Accesibilidad

Para desinstalar, simplemente elimine la aplicación de su carpeta de Aplicaciones.
EOL
fi

# Crear el ejecutable con PyInstaller
echo "Creando el ejecutable con PyInstaller..."
python -m PyInstaller \
  --windowed \
  --name="EstratecaTracker" \
  --icon=app_icon.icns \
  --add-data="app_icon.icns:." \
  --add-data="entitlements.plist:." \
  --osx-entitlements-file=entitlements.plist \
  --clean \
  --noconfirm \
  --log-level=INFO \
  --noconsole \
  --codesign-identity="-" \
  --osx-bundle-identifier="com.estrateca.tracker" \
  estratecaTracker.py

# Verificar si la construcción fue exitosa
if [ $? -ne 0 ]; then
    echo "Error: Falló la creación del ejecutable con PyInstaller"
    exit 1
fi

# Crear un archivo README.txt con instrucciones
cat > dist/README.txt << 'EOL'
INSTRUCCIONES DE INSTALACIÓN
===========================

Para usuarios macOS:
1. Arrastre la aplicación EstratecaTracker a su carpeta de Aplicaciones
2. Haga doble clic en la aplicación para ejecutarla
3. Si aparece una advertencia de seguridad, haga clic derecho en la aplicación y seleccione "Abrir"
4. Acepte la advertencia de seguridad si aparece

Notas:
- La aplicación requiere macOS 10.14 o superior
- La primera vez que se ejecute, es posible que necesite darle permisos de accesibilidad en:
  Preferencias del Sistema > Seguridad y Privacidad > Privacidad > Accesibilidad

Para desinstalar, simplemente elimine la aplicación de su carpeta de Aplicaciones.
EOL

# Crear directorio temporal para el DMG
echo "Creando archivo DMG..."
APP_NAME="EstratecaTracker"
DMG_TEMP="${APP_NAME}_temp.dmg"
DMG_FINAL="${APP_NAME}.dmg"
VOLUME_NAME="$APP_NAME"

# Crear directorio para la aplicación
mkdir -p "dist/${APP_NAME}.app/Contents/MacOS"
cp -r "dist/${APP_NAME}"/* "dist/${APP_NAME}.app/Contents/MacOS/"
rm -rf "dist/${APP_NAME}"

# Crear directorio para el fondo
echo "Creando diseño del DMG..."
mkdir -p "dist/.background"

# Crear una imagen de fondo con instrucciones
cat > create_background.ps1 << 'EOL'
$bmp = New-Object System.Drawing.Bitmap 600, 400
$graphics = [System.Drawing.Graphics]::FromImage($bmp)
$graphics.Clear([System.Drawing.Color]::LightGray)
$font = New-Object System.Drawing.Font('Arial', 24, [System.Drawing.FontStyle]::Bold)
$brush = [System.Drawing.Brushes]::Black
$rect = New-Object System.Drawing.RectangleF(20, 150, 560, 100)
$format = New-Object System.Drawing.StringFormat
$format.Alignment = [System.Drawing.StringAlignment]::Center
$graphics.DrawString("Arrastre a la carpeta de Aplicaciones", $font, $brush, $rect, $format)
$bmp.Save("$PWD/dist/.background/background.png", [System.Drawing.Imaging.ImageFormat]::Png)
$graphics.Dispose()
$bmp.Dispose()
EOL

# Ejecutar el script para crear la imagen de fondo
if ! command -v pwsh &> /dev/null; then
    # Si PowerShell no está disponible, usar un método alternativo
    if ! command -v convert &> /dev/null; then
        echo "Error: Se requiere ImageMagick (convert) o PowerShell para crear la imagen de fondo"
        exit 1
    fi
    convert -size 600x400 xc:lightgray -pointsize 24 -fill black -gravity center -draw "text 0,0 'Arrastre a la carpeta de Aplicaciones'" "dist/.background/background.png"
else
    pwsh -ExecutionPolicy Bypass -File create_background.ps1
    rm create_background.ps1
fi

# Crear el DMG
echo "Creando imagen de disco..."
create-dmg \
  --volname "$VOLUME_NAME" \
  --volicon "app_icon.icns" \
  --window-size 600 400 \
  --window-pos 200 200 \
  --icon-size 100 \
  --icon "${APP_NAME}.app" 150 200 \
  --hide-extension "${APP_NAME}.app" \
  --app-drop-link 450 200 \
  --background "dist/.background/background.png" \
  --eula "dist/README.txt" \
  --no-internet-enable \
  "$DMG_FINAL" \
  "dist/"

# Limpieza
echo "Limpieza..."
rm -rf "$DMG_TEMP" "dist/.background" "dist/README.txt"

echo -e "\n¡Proceso completado!"
echo -e "Archivos generados:"
echo "- $DMG_FINAL: Imagen de disco para distribución"
echo "- dist/EstratecaTracker.app: Aplicación para macOS"
echo -e "\nPara distribuir la aplicación, comparta el archivo 'EstratecaTracker.dmg'"
