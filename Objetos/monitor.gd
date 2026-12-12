
extends Node2D

# ==========================================
# ESCENA DEL DESAFÍO
# ==========================================

const ESCENA_DESAFIO = preload("res://Interfaces/desafio.tscn")

# ==========================================
# TIPOS DE DESAFÍOS
# ==========================================

enum TipoDesafio {
	SELECCION_MULTIPLE,
	COMPLETAR_CODIGO
}

# ==========================================
# CONFIGURACIÓN DEL DESAFÍO
# ==========================================

@export_group("Configuración del desafío")

@export var tipo_desafio: TipoDesafio = TipoDesafio.SELECCION_MULTIPLE

@export var titulo_desafio: String = "DESAFÍO 01"

@export_multiline var pregunta: String = "¿Cuál es el operador correcto para comparar dos valores?"

@export_multiline var codigo_desafio: String = "if a ___ b:"

@export_group("Selección múltiple")

@export var texto_opcion_1: String = "="
@export var texto_opcion_2: String = "=="
@export var texto_opcion_3: String = "+="

@export_range(1, 3) var opcion_correcta: int = 2

@export_group("Completar código")

@export var codigo_correcto: String = "=="

# ==========================================
# ESTADOS DEL MONITOR
# ==========================================

var liam: CharacterBody2D = null
var jugador_cerca: bool = false
var monitor_abierto: bool = false
var desafio_resuelto: bool = false

var ventana_desafio: CanvasLayer = null

# ==========================================
# REFERENCIAS A NODOS
# ==========================================

@onready var area: Area2D = $Area2D
@onready var indicacion: Label = $Indicacion

# ==========================================
# INICIALIZACIÓN
# ==========================================

func _ready() -> void:

	area.body_entered.connect(_jugador_entro)
	area.body_exited.connect(_jugador_salio)

	indicacion.hide()
	add_to_group("monitores")

# ==========================================
# ACTUALIZAR INDICACIÓN
# ==========================================

func _process(_delta: float) -> void:

	actualizar_indicacion()


func actualizar_indicacion() -> void:

	if not jugador_cerca or not is_instance_valid(liam):

		indicacion.hide()
		return

	indicacion.visible = (
		not monitor_abierto
		and not desafio_resuelto
		and not liam.interactuando
		and not liam.recibiendo_dano
		and not liam.escalando
		and liam.is_on_floor()
	)

# ==========================================
# DETECTAR ENTRADA DEL JUGADOR
# ==========================================

func _jugador_entro(cuerpo: Node2D) -> void:

	if cuerpo is CharacterBody2D and cuerpo.has_method("iniciar_interaccion"):

		liam = cuerpo
		jugador_cerca = true

		actualizar_indicacion()

		print("Liam está cerca del monitor")

# ==========================================
# DETECTAR SALIDA DEL JUGADOR
# ==========================================

func _jugador_salio(cuerpo: Node2D) -> void:

	if cuerpo == liam:

		jugador_cerca = false

		if not monitor_abierto and not liam.interactuando:
			liam = null

		indicacion.hide()

		print("Liam se alejó del monitor")

# ==========================================
# DETECTAR INTERACCIÓN
# ==========================================

func _unhandled_input(event: InputEvent) -> void:

	if not jugador_cerca or not is_instance_valid(liam):
		return

	if desafio_resuelto or monitor_abierto:
		return

	if event.is_action_pressed("interactuar") and not event.is_echo():

		if not liam.interactuando:

			liam.iniciar_interaccion()

			if liam.interactuando:

				indicacion.hide()

				liam.interaccion_iniciada.connect(
					abrir_monitor,
					CONNECT_ONE_SHOT
				)

				get_viewport().set_input_as_handled()

# ==========================================
# ABRIR MONITOR
# ==========================================

func abrir_monitor() -> void:
	AudioJuego.reproducir_efecto("monitor")

	if monitor_abierto or desafio_resuelto:
		return

	monitor_abierto = true

	indicacion.hide()

	# Crear una instancia de la ventana
	ventana_desafio = ESCENA_DESAFIO.instantiate()

	# Enviar la configuración del monitor
	ventana_desafio.tipo_desafio = tipo_desafio
	ventana_desafio.titulo_desafio = titulo_desafio
	ventana_desafio.pregunta = pregunta
	ventana_desafio.codigo_desafio = codigo_desafio

	ventana_desafio.texto_opcion_1 = texto_opcion_1
	ventana_desafio.texto_opcion_2 = texto_opcion_2
	ventana_desafio.texto_opcion_3 = texto_opcion_3

	ventana_desafio.opcion_correcta = opcion_correcta
	ventana_desafio.codigo_correcto = codigo_correcto

	# Conectar señales de la ventana
	ventana_desafio.respuesta_correcta.connect(
		_respuesta_correcta
	)

	ventana_desafio.respuesta_incorrecta.connect(
		_respuesta_incorrecta
	)

	ventana_desafio.ventana_cerrada.connect(
		cerrar_monitor
	)

	# Incorporar la ventana al árbol de nodos
	add_child(ventana_desafio)

	print("Monitor abierto: ", titulo_desafio)

# ==========================================
# RESPUESTA CORRECTA
# ==========================================

func _respuesta_correcta() -> void:
	AudioJuego.reproducir_efecto("correcto")

	if desafio_resuelto:
		return

	desafio_resuelto = true

	indicacion.hide()

	# Otorgar 500 puntos
	Puntuacion.resolver_desafio()

	ventana_desafio.mostrar_resultado(
		"¡Respuesta correcta! +500 puntos",
		Color("#65D99B")
	)

	print("Desafío resuelto correctamente: ", titulo_desafio)

# ==========================================
# RESPUESTA INCORRECTA
# ==========================================

func _respuesta_incorrecta() -> void:
	AudioJuego.reproducir_efecto("incorrecto")

	if not is_instance_valid(liam):
		return

	if liam.recibiendo_dano or Vidas.obtener_vidas() <= 0:
		return

	# Bloquear botones durante la animación hurt
	ventana_desafio.boton_comprobar.disabled = true
	ventana_desafio.boton_cerrar.disabled = true

	# Guardar la cantidad de vidas antes del error
	var vidas_anteriores: int = Vidas.obtener_vidas()

	# Registrar la equivocación
	Vidas.registrar_error()

	# Comprobar si perdió una vida
	if Vidas.obtener_vidas() < vidas_anteriores:

		ventana_desafio.mostrar_resultado(
			"Respuesta incorrecta. -100 puntos y -1 vida",
			Color("#FF7777")
		)

	else:

		ventana_desafio.mostrar_resultado(
			"Respuesta incorrecta. -100 puntos",
			Color("#FF7777")
		)

	# Esperar a que termine la animación hurt
	if liam.recibiendo_dano:
		await liam.animacion_dano_finalizada

	# Verificar que la ventana siga existiendo
	if not is_instance_valid(ventana_desafio):
		return

	# No permitir más respuestas si perdió todas las vidas
	if Vidas.obtener_vidas() <= 0:
		return

	# Habilitar nuevamente los botones
	ventana_desafio.boton_comprobar.disabled = false
	ventana_desafio.boton_cerrar.disabled = false

	print("Respuesta incorrecta: ", titulo_desafio)

# ==========================================
# CERRAR MONITOR
# ==========================================

func cerrar_monitor() -> void:

	if not monitor_abierto:
		return

	monitor_abierto = false

	# Eliminar la ventana del desafío
	if is_instance_valid(ventana_desafio):

		ventana_desafio.queue_free()
		ventana_desafio = null

	# Finalizar la animación de interacción
	if is_instance_valid(liam):

		liam.finalizar_interaccion()

	print("Monitor cerrado")
