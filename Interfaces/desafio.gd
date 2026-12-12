
extends CanvasLayer

# ==========================================
# SEÑALES
# ==========================================

signal respuesta_correcta
signal respuesta_incorrecta
signal ventana_cerrada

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

@export var tipo_desafio: TipoDesafio = TipoDesafio.SELECCION_MULTIPLE

@export var titulo_desafio: String = "DESAFÍO 01"

@export_multiline var pregunta: String = "¿Cuál es el operador correcto para comparar dos valores?"

@export_multiline var codigo_desafio: String = "if a ___ b:"

@export var texto_opcion_1: String = "="
@export var texto_opcion_2: String = "=="
@export var texto_opcion_3: String = "+="

@export_range(1, 3) var opcion_correcta: int = 2

@export var codigo_correcto: String = "=="

# ==========================================
# ESTADOS
# ==========================================

var desafio_resuelto: bool = false

# ==========================================
# REFERENCIAS A NODOS
# ==========================================

@onready var titulo: Label = $Control/PanelDesafio/Encabezado/Titulo
@onready var instrucciones: Label = $Control/PanelDesafio/Instrucciones
@onready var codigo: Label = $Control/PanelDesafio/BloqueCodigo/Codigo

@onready var opciones: VBoxContainer = $Control/PanelDesafio/Opciones

@onready var opcion_1: CheckBox = $Control/PanelDesafio/Opciones/Opcion1
@onready var opcion_2: CheckBox = $Control/PanelDesafio/Opciones/Opcion2
@onready var opcion_3: CheckBox = $Control/PanelDesafio/Opciones/Opcion3

@onready var respuesta_escrita: LineEdit = $Control/PanelDesafio/RespuestaEscrita
@onready var resultado: Label = $Control/PanelDesafio/Resultado

@onready var boton_comprobar: Button = $Control/PanelDesafio/Comprobar
@onready var boton_cerrar: Button = $Control/PanelDesafio/Cerrar

# ==========================================
# INICIALIZACIÓN
# ==========================================

func _ready() -> void:

	# Crear un grupo independiente para esta ventana
	var grupo = ButtonGroup.new()
	grupo.allow_unpress = false

	opcion_1.button_group = grupo
	opcion_2.button_group = grupo
	opcion_3.button_group = grupo

	# Conectar botones
	boton_comprobar.pressed.connect(comprobar_respuesta)
	boton_cerrar.pressed.connect(cerrar_ventana)

	configurar_desafio()

# ==========================================
# CONFIGURAR DESAFÍO
# ==========================================

func configurar_desafio() -> void:

	desafio_resuelto = false

	titulo.text = titulo_desafio
	instrucciones.text = pregunta
	codigo.text = codigo_desafio

	opcion_1.text = "A. " + texto_opcion_1
	opcion_2.text = "B. " + texto_opcion_2
	opcion_3.text = "C. " + texto_opcion_3

	# Reiniciar respuestas
	opcion_1.set_pressed_no_signal(false)
	opcion_2.set_pressed_no_signal(false)
	opcion_3.set_pressed_no_signal(false)

	opcion_1.disabled = false
	opcion_2.disabled = false
	opcion_3.disabled = false

	respuesta_escrita.clear()
	respuesta_escrita.editable = true

	boton_comprobar.disabled = false

	resultado.hide()

	# Mostrar el tipo de desafío correspondiente
	opciones.visible = (
		tipo_desafio == TipoDesafio.SELECCION_MULTIPLE
	)

	respuesta_escrita.visible = (
		tipo_desafio == TipoDesafio.COMPLETAR_CODIGO
	)

# ==========================================
# COMPROBAR RESPUESTA
# ==========================================

func comprobar_respuesta() -> void:

	if desafio_resuelto:
		return

	var es_correcta: bool = false

	match tipo_desafio:

		TipoDesafio.SELECCION_MULTIPLE:

			var seleccion: int = 0

			if opcion_1.button_pressed:
				seleccion = 1

			elif opcion_2.button_pressed:
				seleccion = 2

			elif opcion_3.button_pressed:
				seleccion = 3

			if seleccion == 0:

				mostrar_resultado(
					"Selecciona una respuesta.",
					Color("#FFD166")
				)

				return

			es_correcta = seleccion == opcion_correcta

		TipoDesafio.COMPLETAR_CODIGO:

			var respuesta = respuesta_escrita.text.strip_edges()

			if respuesta.is_empty():

				mostrar_resultado(
					"Escribe una respuesta.",
					Color("#FFD166")
				)

				return

			es_correcta = respuesta == codigo_correcto.strip_edges()

	# Evaluar resultado
	if es_correcta:

		procesar_respuesta_correcta()

	else:

		procesar_respuesta_incorrecta()

# ==========================================
# RESPUESTA CORRECTA
# ==========================================

func procesar_respuesta_correcta() -> void:

	desafio_resuelto = true

	mostrar_resultado(
		"¡Respuesta correcta!",
		Color("#65D99B")
	)

	boton_comprobar.disabled = true

	opcion_1.disabled = true
	opcion_2.disabled = true
	opcion_3.disabled = true

	respuesta_escrita.editable = false

	respuesta_correcta.emit()

# ==========================================
# RESPUESTA INCORRECTA
# ==========================================

func procesar_respuesta_incorrecta() -> void:

	mostrar_resultado(
		"Respuesta incorrecta. Inténtalo nuevamente.",
		Color("#FF7777")
	)

	respuesta_incorrecta.emit()

# ==========================================
# MOSTRAR RESULTADO
# ==========================================

func mostrar_resultado(
	mensaje: String,
	color: Color
) -> void:

	resultado.text = mensaje

	resultado.add_theme_color_override(
		"font_color",
		color
	)

	resultado.show()

# ==========================================
# CERRAR VENTANA
# ==========================================

func cerrar_ventana() -> void:

	ventana_cerrada.emit()

	hide()
