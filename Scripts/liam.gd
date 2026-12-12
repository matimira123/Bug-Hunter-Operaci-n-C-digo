
extends CharacterBody2D

# ==========================================
# SEÑALES
# ==========================================

signal interaccion_iniciada
signal interaccion_finalizada
signal animacion_dano_finalizada

# ==========================================
# CONFIGURACIÓN DEL MOVIMIENTO
# ==========================================

@export var velocidad: float = 300.0
@export var fuerza_salto: float = 550.0
@export var gravedad: float = 980.0
@export var velocidad_escalera: float = 180.0

# ==========================================
# ESTADOS DEL PERSONAJE
# ==========================================

var en_escalera: bool = false
var escalando: bool = false
var interactuando: bool = false
var recibiendo_dano: bool = false
var esperando_monitor: bool = false


# ==========================================
# REFERENCIAS A NODOS
# ==========================================

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

# ==========================================
# INICIALIZACIÓN
# ==========================================

func _ready() -> void:

	sprite.animation_finished.connect(_animacion_finalizada)

	# Conectar las equivocaciones con la animación hurt
	Vidas.respuesta_incorrecta.connect(recibir_dano)

	sprite.play("idle")

# ==========================================
# PROCESAMIENTO DE FÍSICAS
# ==========================================

func _physics_process(delta: float) -> void:

	# Bloquear movimiento durante una interacción
	if interactuando:
		velocity = Vector2.ZERO
		return

	# Bloquear controles al recibir daño
	if recibiendo_dano:
		velocity.x = 0

		if not is_on_floor():
			velocity.y += gravedad * delta

		move_and_slide()
		return

	# Obtener dirección horizontal
	var direccion = Input.get_axis("Izquierda", "Derecha")

	# Obtener dirección vertical
	var direccion_vertical = Input.get_axis("Subir", "Bajar")

	# Activar escalada al utilizar W o S
	if en_escalera and direccion_vertical != 0:
		escalando = true

	# Desactivar escalada al salir de la escalera
	if not en_escalera:
		escalando = false

	# ======================================
	# MOVIMIENTO EN ESCALERAS
	# ======================================

	if escalando:

		# Subir, bajar o permanecer detenido
		velocity.y = direccion_vertical * velocidad_escalera

		# Permitir movimiento horizontal
		velocity.x = direccion * velocidad

		# Permitir saltar desde la escalera
		if Input.is_action_just_pressed("Saltar"):
			escalando = false
			velocity.y = -fuerza_salto

	# ======================================
	# MOVIMIENTO NORMAL
	# ======================================

	else:

		# Aplicar gravedad
		if not is_on_floor():
			velocity.y += gravedad * delta

		# Saltar desde el suelo
		if Input.is_action_just_pressed("Saltar") and is_on_floor():
			velocity.y = -fuerza_salto
			AudioJuego.reproducir_efecto("salto")

		# Movimiento horizontal
		velocity.x = direccion * velocidad

	# ======================================
	# ORIENTACIÓN DEL PERSONAJE
	# ======================================

	if not escalando:

		if direccion < 0:
			sprite.flip_h = true

		elif direccion > 0:
			sprite.flip_h = false

	# Aplicar movimiento y colisiones
	move_and_slide()

	# Actualizar animaciones
	actualizar_animacion(direccion, direccion_vertical)

# ==========================================
# CONTROL DE ANIMACIONES
# ==========================================

func actualizar_animacion(
	direccion: float,
	direccion_vertical: float
) -> void:

	# Evitar interrumpir animaciones especiales
	if interactuando or recibiendo_dano:
		return

	# Animación de escalada
	if escalando:

		if sprite.animation != "climb":
			sprite.play("climb")

		if direccion_vertical != 0:
			sprite.play("climb")
		else:
			sprite.pause()

		return

	# Animaciones en el aire
	if not is_on_floor():

		if velocity.y < 0:
			reproducir_animacion("jump")
		else:
			reproducir_animacion("fall")

		return

	# Animación de caminar
	if direccion != 0:
		reproducir_animacion("walk")

	# Animación de reposo
	else:
		reproducir_animacion("idle")

# ==========================================
# REPRODUCIR ANIMACIÓN
# ==========================================

func reproducir_animacion(nombre: String) -> void:

	# Evitar reiniciar la animación cada fotograma
	if sprite.animation != nombre:
		sprite.play(nombre)

# ==========================================
# DETECCIÓN DE ESCALERAS
# ==========================================

func entrar_escalera() -> void:
	en_escalera = true


func salir_escalera() -> void:
	en_escalera = false
	escalando = false

# ==========================================
# SISTEMA DE DAÑO
# ==========================================

func recibir_dano() -> void:

	# Evitar interrumpir una animación de daño
	if recibiendo_dano:
		return

	# Permitir daño cuando el monitor está abierto
	if interactuando and not esperando_monitor:
		return

	recibiendo_dano = true
	AudioJuego.reproducir_efecto("dano")
	escalando = false

	velocity.x = 0

	sprite.play("hurt")

# ==========================================
# INICIAR INTERACCIÓN
# ==========================================

func iniciar_interaccion() -> void:

	if interactuando or recibiendo_dano or escalando:
		return

	if not is_on_floor():
		return

	interactuando = true
	esperando_monitor = false

	velocity = Vector2.ZERO

	sprite.play("interact_inicio")

# ==========================================
# FINALIZAR INTERACCIÓN
# ==========================================

func finalizar_interaccion() -> void:

	if not interactuando or not esperando_monitor:
		return

	if recibiendo_dano:
		return

	esperando_monitor = false

	sprite.play("interact_fin")

# ==========================================
# ANIMACIONES FINALIZADAS
# ==========================================

func _animacion_finalizada() -> void:

	match sprite.animation:

		"hurt":

			recibiendo_dano = false

			# Si el monitor continúa abierto,
			# recuperar la postura de interacción
			if interactuando and esperando_monitor:

				sprite.play("interact_inicio")

				sprite.set_frame_and_progress(
					sprite.sprite_frames.get_frame_count(
						"interact_inicio"
					) - 1,
					0.0
				)

				sprite.pause()

			else:

				sprite.play("idle")

			animacion_dano_finalizada.emit()

		"interact_inicio":

			# Conservar el último fotograma
			esperando_monitor = true

			# Notificar que puede abrirse el monitor
			interaccion_iniciada.emit()

		"interact_fin":

			interactuando = false
			esperando_monitor = false

			sprite.play("idle")

			interaccion_finalizada.emit()
