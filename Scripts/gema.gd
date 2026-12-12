
extends Node2D

# ==========================================
# SEÑALES
# ==========================================

signal gema_recolectada

# ==========================================
# ESTADOS DE LA GEMA
# ==========================================

var recolectada: bool = false

# ==========================================
# REFERENCIAS A NODOS
# ==========================================

@onready var area: Area2D = $Sprite2D/Area2D

# ==========================================
# INICIALIZACIÓN
# ==========================================

func _ready() -> void:
	add_to_group("gemas")
	area.body_entered.connect(_al_entrar_cuerpo)

# ==========================================
# DETECCIÓN DEL PERSONAJE
# ==========================================

func _al_entrar_cuerpo(cuerpo: Node2D) -> void:

	if recolectada:
		return

	if cuerpo.name == "Liam":
		recolectar()

# ==========================================
# RECOLECCIÓN DE LA GEMA
# ==========================================

func recolectar() -> void:

	recolectada = true
	AudioJuego.reproducir_efecto("gema")

	# Desactivar la detección
	area.set_deferred("monitoring", false)

	# Ocultar la gema
	hide()

	# Notificar la recolección
	gema_recolectada.emit()

	# Mensaje de prueba
	print("Gema recolectada correctamente")

	# Eliminar la gema del escenario
	queue_free()
