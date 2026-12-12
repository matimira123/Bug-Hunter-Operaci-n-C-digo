
extends Node2D

# ==========================================
# SEÑALES
# ==========================================

signal nivel_completado

# ==========================================
# ESTADOS DE LA PUERTA
# ==========================================

enum Estado {
	BLOQUEADA,
	DESBLOQUEANDO,
	DESBLOQUEADA,
	ABRIENDO,
	ABIERTA
}

var estado: Estado = Estado.BLOQUEADA

var liam: CharacterBody2D = null
var jugador_cerca: bool = false

# ==========================================
# REFERENCIAS A NODOS
# ==========================================

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var area: Area2D = $Area2D
@onready var indicacion: Label = $Indicacion

# ==========================================
# INICIALIZACIÓN
# ==========================================

func _ready() -> void:

	area.body_entered.connect(_jugador_entro)
	area.body_exited.connect(_jugador_salio)

	sprite.animation_finished.connect(_animacion_finalizada)

	sprite.play("bloqueada")

	indicacion.hide()

# ==========================================
# ACTUALIZACIÓN
# ==========================================

func _process(_delta: float) -> void:

	if estado == Estado.BLOQUEADA:

		if requisitos_completados():
			desbloquear_puerta()
			AudioJuego.reproducir_efecto("desbloqueo")

	actualizar_indicacion()

# ==========================================
# VERIFICAR REQUISITOS
# ==========================================

func requisitos_completados() -> bool:

	# Verificar vidas
	if Vidas.obtener_vidas() <= 0:
		return false

	# Verificar gemas pendientes
	if get_tree().get_node_count_in_group("gemas") > 0:
		return false

	# Verificar desafíos pendientes
	for monitor in get_tree().get_nodes_in_group("monitores"):

		if not monitor.desafio_resuelto:
			return false

	return true

# ==========================================
# DESBLOQUEAR PUERTA
# ==========================================

func desbloquear_puerta() -> void:

	if estado != Estado.BLOQUEADA:
		return

	estado = Estado.DESBLOQUEANDO

	sprite.play("desbloqueando")

	print("Puerta desbloqueándose")

# ==========================================
# DETECCIÓN DEL PERSONAJE
# ==========================================

func _jugador_entro(cuerpo: Node2D) -> void:

	print("Cuerpo detectado: ", cuerpo.name)

	if cuerpo is CharacterBody2D and cuerpo.name == "Liam":

		liam = cuerpo
		jugador_cerca = true

		print("Liam está cerca de la puerta")


func _jugador_salio(cuerpo: Node2D) -> void:

	if cuerpo == liam:

		jugador_cerca = false
		liam = null

		indicacion.hide()

		print("Liam se alejó de la puerta")

# ==========================================
# INDICACIONES
# ==========================================

func actualizar_indicacion() -> void:

	indicacion.hide()

	if not jugador_cerca:
		return

	if not is_instance_valid(liam):
		return

	if Vidas.obtener_vidas() <= 0:
		return

	if liam.interactuando or liam.recibiendo_dano:
		return

	match estado:

		Estado.BLOQUEADA:

			indicacion.text = "Completa los requisitos"
			indicacion.show()

		Estado.DESBLOQUEANDO:

			indicacion.text = "Desbloqueando..."
			indicacion.show()

		Estado.DESBLOQUEADA:

			indicacion.text = "Presiona E para salir"
			indicacion.show()

# ==========================================
# INTERACCIÓN
# ==========================================

func _unhandled_input(event: InputEvent) -> void:

	if estado != Estado.DESBLOQUEADA:
		return

	if not jugador_cerca:
		return

	if not is_instance_valid(liam):
		return

	if not requisitos_completados():
		return

	if liam.interactuando or liam.recibiendo_dano:
		return

	if liam.escalando or not liam.is_on_floor():
		return

	if event.is_action_pressed("interactuar") and not event.is_echo():

		abrir_puerta()

		get_viewport().set_input_as_handled()

# ==========================================
# ABRIR PUERTA
# ==========================================

func abrir_puerta() -> void:
	AudioJuego.reproducir_efecto("puerta")

	if estado != Estado.DESBLOQUEADA:
		return

	estado = Estado.ABRIENDO

	indicacion.hide()

	# Detener el movimiento de Liam
	if is_instance_valid(liam):

		liam.velocity = Vector2.ZERO
		liam.set_physics_process(false)
		liam.get_node("AnimatedSprite2D").play("idle")

	sprite.play("abriendo")

# ==========================================
# FINALIZACIÓN DE ANIMACIONES
# ==========================================

func _animacion_finalizada() -> void:

	match sprite.animation:

		"desbloqueando":

			estado = Estado.DESBLOQUEADA

			sprite.play("desbloqueada")

			print("Puerta desbloqueada")

		"abriendo":

			estado = Estado.ABIERTA

			sprite.play("abierta")

			finalizar_nivel()

# ==========================================
# COMPLETAR NIVEL
# ==========================================

func finalizar_nivel() -> void:

	if Vidas.obtener_vidas() <= 0:
		return

	Puntuacion.completar_nivel()

	print("Nivel completado: +1000 puntos")

	nivel_completado.emit()
