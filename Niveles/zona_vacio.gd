
extends Area2D

func _ready() -> void:

	body_entered.connect(_jugador_cayo)


func _jugador_cayo(cuerpo: Node2D) -> void:

	if cuerpo is CharacterBody2D and cuerpo.has_method("iniciar_interaccion"):

		print("Liam cayó al vacío")

		while Vidas.obtener_vidas() > 0:

			Vidas.perder_vida()
