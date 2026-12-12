
extends Node

const RUTA_EFECTOS = "res://Audio/Efectos/"

var sonidos: Dictionary = {}

var musica: AudioStreamPlayer

func _ready() -> void:

	process_mode = Node.PROCESS_MODE_ALWAYS

	var nombres = [
		"salto",
		"pasos",
		"gema",
		"dano",
		"monitor",
		"correcto",
		"incorrecto",
		"desbloqueo",
		"puerta",
		"boton",
		"game_over",
		"victoria"
	]

	for nombre in nombres:

		var ruta = RUTA_EFECTOS + nombre + ".wav"

		if ResourceLoader.exists(ruta):
			sonidos[nombre] = load(ruta)
		else:
			push_warning("Sonido no encontrado: " + ruta)

	musica = AudioStreamPlayer.new()
	musica.stream = preload("res://audio/Musica/musica_fondo.ogg")
	musica.stream.loop = true
	musica.volume_db = -18.0
	add_child(musica)
	musica.play()

func reproducir_efecto(nombre: String) -> void:

	if not sonidos.has(nombre):
		return

	var reproductor = AudioStreamPlayer.new()

	reproductor.stream = sonidos[nombre]
	reproductor.volume_db = -8.0
	reproductor.process_mode = Node.PROCESS_MODE_ALWAYS

	if AudioServer.get_bus_index("Efectos") != -1:
		reproductor.bus = "Efectos"

	add_child(reproductor)

	reproductor.finished.connect(reproductor.queue_free)

	reproductor.play()
