
extends Control

# ==========================================
# CONFIGURACIÓN DE ESCENAS
# ==========================================

@export_file("*.tscn") var ruta_nivel_1: String

@export_file("*.tscn") var ruta_opciones: String

@export_file("*.tscn") var ruta_creditos: String

# ==========================================
# REFERENCIAS A BOTONES
# ==========================================

@onready var boton_iniciar: Button = $Botones/IniciarJuego

@onready var boton_opciones: Button = $Botones/Opciones

@onready var boton_creditos: Button = $Botones/Creditos

@onready var boton_salir: Button = $Botones/Salir

# ==========================================
# INICIALIZACIÓN
# ==========================================

func _ready() -> void:

	get_tree().paused = false

	boton_iniciar.pressed.connect(iniciar_juego)

	boton_opciones.pressed.connect(abrir_opciones)

	boton_creditos.pressed.connect(abrir_creditos)

	boton_salir.pressed.connect(salir_juego)

	boton_iniciar.grab_focus()

# ==========================================
# INICIAR NUEVA PARTIDA
# ==========================================

func iniciar_juego() -> void:

	if ruta_nivel_1.is_empty():

		push_warning("No se ha configurado el nivel 1.")

		return

	AudioJuego.reproducir_efecto("boton")
	# Reiniciar puntuación
	Puntuacion.reiniciar_puntuacion()

	# Reiniciar vidas
	Vidas.reiniciar_vidas()

	# Garantizar que el juego no esté pausado
	get_tree().paused = false
	# Cargar el primer nivel
	get_tree().change_scene_to_file(ruta_nivel_1)

# ==========================================
# OPCIONES
# ==========================================

func abrir_opciones() -> void:

	if ruta_opciones.is_empty():

		push_warning("La pantalla de opciones aún no está configurada.")

		return

	get_tree().change_scene_to_file(ruta_opciones)

# ==========================================
# CRÉDITOS
# ==========================================

func abrir_creditos() -> void:

	if ruta_creditos.is_empty():

		push_warning("La pantalla de créditos aún no está configurada.")

		return

	get_tree().change_scene_to_file(ruta_creditos)

# ==========================================
# SALIR DEL JUEGO
# ==========================================

func salir_juego() -> void:

	get_tree().quit()
