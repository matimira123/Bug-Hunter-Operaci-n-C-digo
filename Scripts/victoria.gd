
extends CanvasLayer

# ==========================================
# CONFIGURACIÓN
# ==========================================

@export_file("*.tscn") var ruta_siguiente_nivel: String
@export_file("*.tscn") var ruta_menu_principal: String

# ==========================================
# REFERENCIAS A NODOS
# ==========================================

@onready var fragmentos: Label = $Control/PanelResultados/Fragmentos

@onready var puntuacion: Label = $Control/PanelResultados/Puntuacion

@onready var boton_siguiente: Button = $Control/Botones/SiguienteNivel

@onready var boton_menu: Button = $Control/Botones/MenuPrincipal

# ==========================================
# INICIALIZACIÓN
# ==========================================

func _ready() -> void:

	process_mode = Node.PROCESS_MODE_ALWAYS

	boton_siguiente.pressed.connect(siguiente_nivel)
	boton_menu.pressed.connect(volver_menu_principal)

	hide()

# ==========================================
# MOSTRAR VICTORIA
# ==========================================

func mostrar_victoria(
	recolectados: int,
	total: int,
	puntos: int
) -> void:

	fragmentos.text = "%d / %d" % [
		recolectados,
		total
	]

	puntuacion.text = "%06d" % puntos
	AudioJuego.reproducir_efecto("victoria")
	show()

	get_tree().paused = true

# ==========================================
# SIGUIENTE NIVEL
# ==========================================

func siguiente_nivel() -> void:

	if ruta_siguiente_nivel.is_empty():

		push_warning("El siguiente nivel aún no está configurado.")

		return

	Vidas.reiniciar_vidas()

	get_tree().paused = false

	get_tree().change_scene_to_file(
		ruta_siguiente_nivel
	)

# ==========================================
# VOLVER AL MENÚ PRINCIPAL
# ==========================================

func volver_menu_principal() -> void:

	if ruta_menu_principal.is_empty():

		push_warning("El menú principal aún no está configurado.")

		return

	Puntuacion.reiniciar_puntuacion()

	Vidas.reiniciar_vidas()

	get_tree().paused = false

	get_tree().change_scene_to_file(
		ruta_menu_principal
	)
