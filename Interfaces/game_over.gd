
extends CanvasLayer

# ==========================================
# CONFIGURACIÓN
# ==========================================

var ruta_menu_principal: String = "res://Interfaces/menu_principal.tscn"

var puntuacion_inicio_nivel: int = 0

# ==========================================
# REFERENCIAS A NODOS
# ==========================================

@onready var boton_reintentar: Button = $Control/Botones/Reintentar
@onready var boton_menu_principal: Button = $Control/Botones/MenuPrincipal
@onready var boton_salir: Button = $Control/Botones/SalirJuego

# ==========================================
# INICIALIZACIÓN
# ==========================================

func _ready() -> void:

	process_mode = Node.PROCESS_MODE_ALWAYS

	# Conectar los botones
	boton_reintentar.pressed.connect(reintentar_nivel)
	boton_menu_principal.pressed.connect(volver_menu_principal)
	boton_salir.pressed.connect(salir_juego)

	# Ocultar la pantalla inicialmente
	hide()

# ==========================================
# MOSTRAR GAME OVER
# ==========================================

func mostrar_game_over(puntos_inicio: int) -> void:

	puntuacion_inicio_nivel = puntos_inicio
	AudioJuego.reproducir_efecto("game_over")
	show()

	# Pausar el videojuego
	get_tree().paused = true

# ==========================================
# REINTENTAR NIVEL
# ==========================================

func reintentar_nivel() -> void:

	# Recuperar la puntuación inicial del nivel
	Puntuacion.reiniciar_puntuacion()
	Puntuacion.sumar_puntos(puntuacion_inicio_nivel)

	# Recuperar las tres vidas
	Vidas.reiniciar_vidas()

	# Quitar la pausa
	get_tree().paused = false

	# Reiniciar el nivel actual
	get_tree().reload_current_scene()

# ==========================================
# VOLVER AL MENÚ PRINCIPAL
# ==========================================

func volver_menu_principal() -> void:

	if ruta_menu_principal.is_empty():

		push_warning("La escena del menú principal no está configurada.")
		return

	# Reiniciar los datos de la partida
	Puntuacion.reiniciar_puntuacion()
	Vidas.reiniciar_vidas()

	# Quitar la pausa
	get_tree().paused = false

	# Abrir el menú principal
	get_tree().change_scene_to_file(ruta_menu_principal)

# ==========================================
# SALIR DEL VIDEOJUEGO
# ==========================================

func salir_juego() -> void:

	get_tree().quit()
