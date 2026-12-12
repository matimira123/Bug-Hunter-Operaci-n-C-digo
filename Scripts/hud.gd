
extends CanvasLayer

# ==========================================
# CONFIGURACIÓN DEL HUD
# ==========================================

@export var textura_corazon_lleno: Texture2D
@export var textura_corazon_vacio: Texture2D

# ==========================================
# REFERENCIAS A NODOS
# ==========================================

@onready var contador_gemas: Label = $Control/PanelGemas/ContadorGemas

@onready var puntuacion: Label = $Control/PanelJugador/Puntuacion

@onready var corazones: Array[TextureRect] = [
	$Control/PanelJugador/Vidas/Corazon1,
	$Control/PanelJugador/Vidas/Corazon2,
	$Control/PanelJugador/Vidas/Corazon3
]

# ==========================================
# INICIALIZACIÓN
# ==========================================

func _ready() -> void:

	# Conectar el sistema de puntuación
	Puntuacion.puntuacion_actualizada.connect(
		actualizar_puntuacion
	)

	# Conectar el sistema de vidas
	Vidas.vidas_actualizadas.connect(
		actualizar_vidas
	)

	# Inicializar indicadores
	actualizar_gemas(0, 0)

	actualizar_vidas(
		Vidas.obtener_vidas()
	)

	actualizar_puntuacion(
		Puntuacion.obtener_puntuacion()
	)

# ==========================================
# ACTUALIZAR VIDAS
# ==========================================

func actualizar_vidas(vidas: int) -> void:

	for i in range(corazones.size()):

		if i < vidas:
			corazones[i].texture = textura_corazon_lleno

		else:
			corazones[i].texture = textura_corazon_vacio

# ==========================================
# ACTUALIZAR FRAGMENTOS DIGITALES
# ==========================================

func actualizar_gemas(recolectadas: int, total: int) -> void:

	contador_gemas.text = "%d/%d" % [
		recolectadas,
		total
	]

# ==========================================
# ACTUALIZAR PUNTUACIÓN
# ==========================================

func actualizar_puntuacion(puntos: int) -> void:

	puntuacion.text = "%06d" % puntos
