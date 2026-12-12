
extends Node

# ==========================================
# SEÑALES
# ==========================================

signal puntuacion_actualizada(puntos: int)

# ==========================================
# REGLAS DE PUNTUACIÓN
# ==========================================

const PUNTOS_GEMA: int = 100
const PUNTOS_DESAFIO: int = 500
const PUNTOS_SERVIDOR: int = 300
const PUNTOS_TODAS_GEMAS: int = 500
const PUNTOS_NIVEL_COMPLETADO: int = 1000

const PENALIZACION_DESAFIO: int = 100

# ==========================================
# PUNTUACIÓN ACTUAL
# ==========================================

var puntos: int = 0

# ==========================================
# MODIFICAR PUNTUACIÓN
# ==========================================

func sumar_puntos(cantidad: int) -> void:

	puntos += cantidad

	puntuacion_actualizada.emit(puntos)


func restar_puntos(cantidad: int) -> void:

	puntos = maxi(0, puntos - cantidad)

	puntuacion_actualizada.emit(puntos)

# ==========================================
# RECOMPENSAS
# ==========================================

func recolectar_gema() -> void:
	sumar_puntos(PUNTOS_GEMA)


func resolver_desafio() -> void:
	sumar_puntos(PUNTOS_DESAFIO)


func activar_servidor() -> void:
	sumar_puntos(PUNTOS_SERVIDOR)


func recolectar_todas_gemas() -> void:
	sumar_puntos(PUNTOS_TODAS_GEMAS)


func completar_nivel() -> void:
	sumar_puntos(PUNTOS_NIVEL_COMPLETADO)

# ==========================================
# PENALIZACIONES
# ==========================================

func respuesta_incorrecta() -> void:
	restar_puntos(PENALIZACION_DESAFIO)

# ==========================================
# REINICIAR PUNTUACIÓN
# ==========================================

func reiniciar_puntuacion() -> void:

	puntos = 0

	puntuacion_actualizada.emit(puntos)

# ==========================================
# CONSULTAR PUNTUACIÓN
# ==========================================

func obtener_puntuacion() -> int:
	return puntos
