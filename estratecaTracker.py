"""
Monitor de Uso de Aplicaciones

Este script monitorea el tiempo que pasas en diferentes ventanas de aplicaciones
y muestra estadísticas en una interfaz gráfica. Los datos se pueden exportar a CSV.

Requisitos:
    - Python 3.6+
    - pywinctl
    - PyQt5
"""

import sys
import platform
from PyQt5.QtWidgets import QFileDialog, QMessageBox
import time
import os
import csv
import threading
from datetime import datetime

# Manejo de importaciones específicas del sistema operativo
if platform.system() == 'Windows':
    import win32gui
    import win32process
    import psutil
else:
    import pywinctl

from PyQt5.QtWidgets import (
    QApplication, QWidget, QLabel, QVBoxLayout,
    QPushButton, QTextEdit, QTableWidget, QTableWidgetItem, QHBoxLayout
)
from PyQt5.QtCore import QTimer, Qt

class AppMonitor(QWidget):
    """
    Clase principal de la aplicación que maneja la interfaz gráfica y la lógica
    de monitoreo de ventanas.
    """
    
    def __init__(self):
        """Inicializa la ventana principal y configura los componentes de la interfaz."""
        super().__init__()
        self.setWindowTitle("Estrateca Tracker")
        self.setGeometry(100, 100, 700, 600)  # x, y, width, height

        # Layout principal
        self.layout = QVBoxLayout()
        self.setLayout(self.layout)

        # Etiqueta ventana activa
        self.active_window_label = QLabel("Ventana activa: (no iniciada)")
        self.layout.addWidget(self.active_window_label)

        # Área de log
        self.log_output = QTextEdit()
        self.log_output.setReadOnly(True)
        self.layout.addWidget(self.log_output)

        # Tabla de tiempos
        self.table = QTableWidget()
        self.table.setColumnCount(2)
        self.table.setHorizontalHeaderLabels(["Aplicación", "Tiempo total"])
        self.layout.addWidget(self.table)

        # Botones
        self.buttons_layout = QHBoxLayout()
        self.layout.addLayout(self.buttons_layout)

        self.start_button = QPushButton("Iniciar")
        self.start_button.clicked.connect(self.start_monitoring)
        self.buttons_layout.addWidget(self.start_button)

        self.pause_button = QPushButton("Pausar")
        self.pause_button.setEnabled(False)
        self.pause_button.clicked.connect(self.pause_monitoring)
        self.buttons_layout.addWidget(self.pause_button)

        self.stop_button = QPushButton("Detener")
        self.stop_button.setEnabled(False)
        self.stop_button.clicked.connect(self.stop_monitoring)
        self.buttons_layout.addWidget(self.stop_button)

        self.export_button = QPushButton("Exportar CSV")
        self.export_button.setEnabled(False)
        self.export_button.clicked.connect(self.export_to_csv)
        self.buttons_layout.addWidget(self.export_button)

        # Datos y estados
        self.window_history = []  # Lista de tuplas (timestamp, app_name, duration)
        self.current_app = None
        self.start_time = None
        self.monitoring = False
        self.running = False
        self.monitor_thread = None
        self.last_log_time = None  # Para evitar duplicados

        # Temporizador para refrescar GUI
        self.timer = QTimer()
        self.timer.timeout.connect(self.update_table)
        self.timer.start(2000)

    # ---------------- LOGIC -------------------
    def log(self, message):
        """
        Agrega un mensaje al área de registro de la interfaz.
        
        Args:
            message (str): Mensaje a mostrar en el área de registro
        """
        self.log_output.append(message)
        self.log_output.ensureCursorVisible()  # Auto-desplaza al final del texto

    def format_time(self, seconds):
        """
        Convierte segundos a un string con formato HH:MM:SS.
        
        Args:
            seconds (float): Tiempo en segundos
            
        Returns:
            str: Tiempo formateado como HH:MM:SS
        """
        return time.strftime('%H:%M:%S', time.gmtime(seconds))

    def update_active_window(self, app_name):
        """
        Actualiza la etiqueta que muestra la ventana activa actualmente.
        
        Args:
            app_name (str): Nombre de la aplicación/ventana activa
        """
        self.active_window_label.setText(f"Ventana activa: {app_name}")

    def monitor_loop(self):
        """
        Bucle principal de monitoreo que se ejecuta en un hilo separado.
        Verifica periódicamente la ventana activa y actualiza los tiempos.
        """
        while self.running:
            if self.monitoring:
                # Obtener la ventana activa actual
                if platform.system() == 'Windows':
                    try:
                        window_handle = win32gui.GetForegroundWindow()
                        _, process_id = win32process.GetWindowThreadProcessId(window_handle)
                        process = psutil.Process(process_id)
                        active_window = process.name()
                    except Exception as e:
                        self.log(f"Error al obtener ventana activa: {str(e)}")
                        active_window = "Ventana desconocida"
                else:  # macOS/Linux
                    try:
                        active_window = pywinctl.getActiveWindow()
                        if active_window:
                            # Extraer el título de la ventana de manera segura
                            if hasattr(active_window, 'title'):
                                if callable(active_window.title):
                                    window_title = active_window.title()
                                else:
                                    window_title = active_window.title
                                
                                # Limpiar el título si es muy largo
                                if window_title and len(window_title) > 0:
                                    # Si es un objeto MacOSWindow, extraer solo el título
                                    if hasattr(active_window, 'getAppName'):
                                        app_name = active_window.getAppName()
                                        if app_name and app_name.lower() != 'unknown' and app_name not in window_title:
                                            active_window = f"{window_title} - {app_name}"
                                        else:
                                            active_window = window_title
                                    else:
                                        active_window = window_title
                                else:
                                    # Si no hay título, usar el nombre de la aplicación si está disponible
                                    if hasattr(active_window, 'getAppName'):
                                        app_name = active_window.getAppName()
                                        active_window = app_name if app_name and app_name.lower() != 'unknown' else "Ventana sin título"
                                    else:
                                        active_window = "Ventana sin título"
                            else:
                                active_window = str(active_window) or "Ventana sin título"
                                
                            # Limitar la longitud del título para mejor visualización
                            if len(active_window) > 50:
                                active_window = active_window[:50] + "..."
                        else:
                            active_window = "Escritorio"
                    except Exception as e:
                        error_msg = str(e)
                        if "accessibility permissions" in error_msg.lower():
                            self.log("¡Atención! La aplicación necesita permisos de accesibilidad.")
                            self.log("Por favor, sigue estos pasos para habilitarlos:")
                            self.log("1. Ve a Preferencias del Sistema > Seguridad y Privacidad > Privacidad")
                            self.log("2. Selecciona 'Accesibilidad' en la barra lateral")
                            self.log("3. Haz clic en el candado para hacer cambios")
                            self.log("4. Añade esta aplicación a la lista de aplicaciones permitidas")
                            self.log("5. Reinicia la aplicación después de otorgar los permisos")
                        else:
                            self.log(f"Error al obtener ventana activa: {error_msg}")
                        active_window = "Error de permisos - Ver instrucciones arriba"
                if active_window:
                    # Obtener el nombre de la aplicación/ventana según el sistema operativo
                    if isinstance(active_window, str):
                        # En Windows, active_window ya es el nombre del proceso
                        app_name = active_window.strip() or "Ventana sin título"
                    else:
                        # En macOS, obtenemos el título de la ventana
                        app_name = active_window.title.strip() if hasattr(active_window, 'title') else "Ventana sin título"
                    
                    # Si la ventana activa cambió
                    current_time = time.time()
                    if self.current_app != app_name:
                        # Si había una ventana anterior, registrar el tiempo que estuvo activa
                        if self.current_app and self.start_time:
                            elapsed = current_time - self.start_time
                            # Registrar el cambio de ventana
                            self.log_window_change(self.current_app, elapsed)
                        
                        # Actualizar la ventana actual y el tiempo de inicio
                        self.current_app = app_name
                        self.start_time = current_time
                        self.update_active_window(app_name)
            
            # Esperar 1 segundo entre verificaciones para no sobrecargar el CPU
            time.sleep(1)

    def log_window_change(self, app_name, duration):
        """
        Registra un cambio de ventana en el historial y muestra la duración.
        
        Args:
            app_name (str): Nombre de la aplicación/ventana
            duration (float): Duración en segundos que estuvo activa la ventana
        """
        if duration > 0:  # Solo registrar si estuvo activa algún tiempo
            timestamp = time.time()
            self.window_history.append((timestamp, app_name, duration))
            
            # Mostrar en el log con formato: [HH:MM:SS] App Name (00:00:05)
            time_str = time.strftime('%H:%M:%S', time.localtime(timestamp))
            duration_str = self.format_time(duration)
            self.log(f"[{time_str}] {app_name} ({duration_str})")
            self.update_table()

    def update_table(self):
        """
        Actualiza la tabla para mostrar el historial de cambios de ventana.
        Muestra las últimas 100 entradas (más recientes primero).
        """
        # Configurar la tabla
        self.table.setRowCount(min(100, len(self.window_history)))
        self.table.setColumnCount(3)  # Hora, Aplicación, Duración
        self.table.setHorizontalHeaderLabels(["Hora", "Aplicación/Ventana", "Duración"])
        
        # Mostrar las últimas 100 entradas (más recientes primero)
        for row, (timestamp, app_name, duration) in enumerate(self.window_history[-100:]):
            # Formatear el timestamp
            time_str = time.strftime('%H:%M:%S', time.localtime(timestamp))
            
            # Asegurarse de que no excedamos el número de filas
            if row >= 100:
                break
                
            self.table.setItem(row, 0, QTableWidgetItem(time_str))
            self.table.setItem(row, 1, QTableWidgetItem(app_name))
            self.table.setItem(row, 2, QTableWidgetItem(self.format_time(duration)))
        
        # Ajustar el ancho de las columnas al contenido
        self.table.resizeColumnsToContents()

    def start_monitoring(self):
        """
        Inicia o reanuda el monitoreo de ventanas.
        Si es la primera vez, crea un nuevo hilo para el monitoreo.
        """
        if not self.running:
            # Primera vez que se inicia el monitoreo
            self.running = True
            self.monitoring = True
            # Crear y comenzar el hilo de monitoreo
            self.monitor_thread = threading.Thread(target=self.monitor_loop, daemon=True)
            self.monitor_thread.start()
            self.log(" Monitoreo iniciado.")
        else:
            # Reanudar monitoreo pausado
            self.monitoring = True
            self.start_time = time.time()
            self.log(" Monitoreo reanudado.")

        # Actualizar estado de los botones
        self.start_button.setEnabled(False)     # Deshabilitar botón Iniciar
        self.pause_button.setEnabled(True)      # Habilitar botón Pausar
        self.stop_button.setEnabled(True)       # Habilitar botón Detener
        self.export_button.setEnabled(False)    # Deshabilitar botón Exportar

    def pause_monitoring(self):
        if self.monitoring and self.current_app and self.start_time:
            elapsed = time.time() - self.start_time
            self.log_window_change(self.current_app, elapsed)
        self.monitoring = False
        self.log(" Monitoreo pausado.")
        self.start_button.setEnabled(True)
        self.pause_button.setEnabled(False)

    def stop_monitoring(self):
        if self.monitoring and self.current_app and self.start_time:
            elapsed = time.time() - self.start_time
            self.log_window_change(self.current_app, elapsed)

        self.monitoring = False
        self.running = False
        self.log(" Monitoreo detenido.")
        self.active_window_label.setText("Ventana activa: (detenido)")

        self.start_button.setEnabled(False)
        self.pause_button.setEnabled(False)
        self.stop_button.setEnabled(False)
        self.export_button.setEnabled(True)

    def export_to_csv(self):
        if not self.window_history:
            self.log("No hay datos para exportar.")
            self.start_button.setEnabled(True)
            self.export_button.setEnabled(True)
            return

        self.start_button.setEnabled(True)
        self.export_button.setEnabled(True)

        # Obtener la ruta de la carpeta de Documentos del usuario
        documents_dir = os.path.join(os.path.expanduser('~'), 'Documents')
        
        # Crear un subdirectorio para la aplicación si no existe
        app_dir = os.path.join(documents_dir, 'EstratecaTracker')
        os.makedirs(app_dir, exist_ok=True)
        
        # Nombre de archivo por defecto con marca de tiempo
        default_filename = f"estrateca_tracker_{datetime.now().strftime('%Y%m%d_%H%M%S')}.csv"
        default_path = os.path.join(app_dir, default_filename)

        # Mostrar diálogo de guardado
        filepath, _ = QFileDialog.getSaveFileName(
            self,
            "Guardar como...",
            default_path,
            "CSV files (*.csv);;Todos los archivos (*)"
        )

        if not filepath:
            self.log("❌ Exportación cancelada.")
            return

        try:
            # Abrir y escribir dentro del bloque 'with'
            with open(filepath, mode='w', newline='', encoding='utf-8') as file:
                writer = csv.writer(file)
                writer.writerow(['Hora','Aplicación/Ventana', 'Duración (segundos)', 'Duración Formateada'])
                for timestamp, app_name, duration in self.window_history:
                    time_str = time.strftime('%Y-%m-%d %H:%M:%S', time.localtime(timestamp))
                    writer.writerow([time_str, app_name, f"{duration:.2f}", self.format_time(duration)])
                
                for entry in self.window_history:
                    timestamp, app_name, duration = entry
                    writer.writerow([
                        time.strftime('%Y-%m-%d %H:%M:%S', time.localtime(timestamp)),
                        time.strftime('%Y-%m-%d %H:%M:%S', time.localtime(timestamp + duration)),
                        self.format_time(duration),
                        app_name
                    ])
            self.log(f"Historial exportado a {filepath}")
        except Exception as e:
            self.log(f"Error al exportar a CSV: {str(e)}")


        
        

# ---------------- MAIN -------------------
if __name__ == "__main__":
    app = QApplication(sys.argv)
    window = AppMonitor()
    window.show()
    sys.exit(app.exec_())
