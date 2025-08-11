# Estrateca Tracker

Aplicación para monitorear el tiempo que pasas en diferentes aplicaciones y ventanas.

## Características

- Monitoreo en tiempo real de la ventana activa
- Registro del tiempo dedicado a cada aplicación
- Exportación de datos a CSV
- Interfaz gráfica intuitiva

## Requisitos del Sistema

- macOS 10.14 o superior
- Python 3.6+ (solo para desarrollo)

## Instalación

### Para Usuarios Final

1. Descargue la última versión de la aplicación desde [Releases](https://github.com/tuusuario/estrateca-tracker/releases)
2. Extraiga el archivo ZIP descargado
3. Abra la carpeta `dist`
4. Haga doble clic en `EstratecaTracker`
5. Si aparece una advertencia de seguridad, haga clic derecho en la aplicación y seleccione "Abrir"

### Para Desarrolladores

1. Clona este repositorio
2. Instala las dependencias:
   ```bash
   pip install -r requirements.txt
   ```
3. Ejecuta la aplicación:
   ```bash
   python estratecaTracker.py
   ```

## Uso

1. Inicia la aplicación
2. Haz clic en "Iniciar Monitoreo" para comenzar a rastrear el tiempo
3. Usa la aplicación normalmente
4. Para ver estadísticas, haz clic en "Mostrar Estadísticas"
5. Para exportar los datos, haz clic en "Exportar a CSV"

## Construir desde el Código Fuente

### Requisitos

- Python 3.6+
- PyInstaller
- Las dependencias listadas en `requirements.txt`

### Pasos para Construir

1. Instala las dependencias:
   ```bash
   pip install -r requirements.txt
   ```

2. Genera el ícono de la aplicación:
   ```bash
   python create_icon.py
   ```

3. Construye el ejecutable:
   ```bash
   chmod +x build_mac.sh
   ./build_mac.sh
   ```

El ejecutable se creará en la carpeta `dist`.

## Solución de Problemas

- **La aplicación no puede acceder a las ventanas de otras aplicaciones**:
  Asegúrate de que la aplicación tenga los permisos necesarios en Preferencias del Sistema > Seguridad y Privacidad > Privacidad > Accesibilidad.

- **Error al exportar a CSV**:
  Verifica que tengas permisos de escritura en el directorio donde intentas guardar el archivo.

## Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo `LICENSE` para más detalles.

## Contribuciones

Las contribuciones son bienvenidas. Por favor, lee las guías de contribución antes de enviar un pull request.

## Contacto

Si tienes preguntas o comentarios, por favor abre un issue en el repositorio.
