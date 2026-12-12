
extends Node2D

@onready var area: Area2D = $Area2D


func _ready() -> void:
	area.body_entered.connect(_al_entrar)
	area.body_exited.connect(_al_salir)


func _al_entrar(cuerpo: Node2D) -> void:
	if cuerpo.has_method("entrar_escalera"):
		cuerpo.entrar_escalera()


func _al_salir(cuerpo: Node2D) -> void:
	if cuerpo.has_method("salir_escalera"):
		cuerpo.salir_escalera()
