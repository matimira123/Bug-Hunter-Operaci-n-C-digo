
extends Node

# ==========================================
# ESCENAS DE INTERFAZ
# ==========================================

const ESCENA_GAME_OVER = preload(
	"res://Interfaces/game_over.tscn"
)

const ESCENA_VICTORIA = preload(
	"res://Interfaces/victoria.tscn"
)

# ==========================================
# CONFIGURACIÓN DEL NIVEL
# ==========================================

@export var liam: CharacterBody2D

@export var puerta: Node2D

var ruta_menu_principal: String = "res://Interfaces/menu_principal.tscn"

@export_file("*.tscn") var ruta_siguiente_nivel: String

# ==========================================
# ESTADOS DEL NIVEL
# ==========================================

var puntuacion_inicio_nivel: int = 0

var nivel_terminado: bool = false

var total_fragmentos: int = 0

# ==========================================
# REFERENCIAS A INTERFACES
# ==========================================

var pantalla_game_over: CanvasLayer

var pantalla_victoria: CanvasLayer

# ==========================================
# INICIALIZACIÓN
# ==========================================

func _ready() -> void:

	puntuacion_inicio_nivel = Puntuacion.obtener_puntuacion()

	Vidas.reiniciar_vidas()

	# Crear pantalla de Game Over
	pantalla_game_over = ESCENA_GAME_OVER.instantiate()

	pantalla_game_over.ruta_menu_principal = ruta_menu_principal

	add_child(pantalla_game_over)

	# Crear pantalla de Victoria
	pantalla_victoria = ESCENA_VICTORIA.instantiate()

	pantalla_victoria.ruta_menu_principal = ruta_menu_principal

	pantalla_victoria.ruta_siguiente_nivel = ruta_siguiente_nivel

	add_child(pantalla_victoria)

	# Conectar Game Over
	Vidas.game_over.connect(_game_over)

	# Conectar puerta
	if is_instance_valid(puerta):

		puerta.nivel_completado.connect(_nivel_completado)

	else:

		push_warning("No se ha asignado la puerta del nivel.")

	# Contar fragmentos después de inicializar la escena
	call_deferred("_contar_fragmentos")

# ==========================================
# CONTAR FRAGMENTOS INICIALES
# ==========================================

func _contar_fragmentos() -> void:

	total_fragmentos = get_tree().get_node_count_in_group("gemas")

# ==========================================
# GAME OVER
# ==========================================

func _game_over() -> void:

	if nivel_terminado:
		return

	nivel_terminado = true

	if is_instance_valid(liam):

		if liam.recibiendo_dano:

			await liam.animacion_dano_finalizada

	cerrar_desafios(get_tree().current_scene)

	pantalla_game_over.mostrar_game_over(
		puntuacion_inicio_nivel
	)

# ==========================================
# NIVEL COMPLETADO
# ==========================================

func _nivel_completado() -> void:

	if nivel_terminado:
		return

	nivel_terminado = true

	var fragmentos_pendientes: int = get_tree().get_node_count_in_group("gemas")

	var fragmentos_recolectados: int = total_fragmentos - fragmentos_pendientes

	pantalla_victoria.mostrar_victoria(
		fragmentos_recolectados,
		total_fragmentos,
		Puntuacion.obtener_puntuacion()
	)

# ==========================================
# CERRAR VENTANAS DE DESAFÍOS
# ==========================================

func cerrar_desafios(nodo: Node) -> void:

	for hijo in nodo.get_children():

		if hijo.scene_file_path == "res://Interfaces/desafio.tscn":

			hijo.hide()

			hijo.queue_free()

		else:

			cerrar_desafios(hijo)
