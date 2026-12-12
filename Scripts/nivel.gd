
extends Node2D

# ==========================================
# SEÑALES
# ==========================================

signal contador_actualizado(recolectadas: int, total: int)
signal todas_gemas_recolectadas

# ==========================================
# CONTADOR DE GEMAS
# ==========================================

var gemas_totales: int = 0
var gemas_recolectadas: int = 0

var bonificacion_gemas_otorgada: bool = false

# ==========================================
# REFERENCIAS A NODOS
# ==========================================

@onready var hud = $HUD

# ==========================================
# INICIALIZACIÓN
# ==========================================


func _ready() -> void:

	# Reiniciar vidas y equivocaciones
	Vidas.reiniciar_vidas()

	# Conectar el contador con el HUD
	contador_actualizado.connect(hud.actualizar_gemas)

	# Obtener las gemas del nivel
	var gemas = get_tree().get_nodes_in_group("gemas")

	for gema in gemas:

		if is_ancestor_of(gema):

			gemas_totales += 1

			gema.gema_recolectada.connect(
				_al_recolectar_gema
			)

	actualizar_contador()


# ==========================================
# RECOLECCIÓN DE GEMAS
# ==========================================

func _al_recolectar_gema() -> void:

	gemas_recolectadas += 1

	# Otorgar 100 puntos por cada gema
	Puntuacion.recolectar_gema()

	actualizar_contador()

	# Comprobar si se recolectaron todas
	if gemas_recolectadas == gemas_totales:

		if not bonificacion_gemas_otorgada:

			bonificacion_gemas_otorgada = true

			# Otorgar 500 puntos adicionales
			Puntuacion.recolectar_todas_gemas()

			print("Todos los fragmentos digitales recolectados")

			todas_gemas_recolectadas.emit()

# ==========================================
# ACTUALIZAR CONTADOR
# ==========================================

func actualizar_contador() -> void:

	print(
		"Fragmentos digitales: ",
		gemas_recolectadas,
		"/",
		gemas_totales
	)

	contador_actualizado.emit(
		gemas_recolectadas,
		gemas_totales
	)
