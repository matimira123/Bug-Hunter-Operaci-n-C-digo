
extends Node

# ==========================================
# SEÑALES
# ==========================================

signal vidas_actualizadas(vidas: int)
signal respuesta_incorrecta
signal game_over

# ==========================================
# CONFIGURACIÓN
# ==========================================

const VIDAS_MAXIMAS: int = 3
const ERRORES_POR_VIDA: int = 2

# ==========================================
# VARIABLES
# ==========================================

var vidas: int = VIDAS_MAXIMAS
var errores: int = 0

# ==========================================
# REGISTRAR EQUIVOCACIÓN
# ==========================================

func registrar_error() -> void:

	if vidas <= 0:
		return

	errores += 1

	# Restar 100 puntos por equivocación
	Puntuacion.respuesta_incorrecta()

	# Notificar a Liam para reproducir hurt
	respuesta_incorrecta.emit()

	# Comprobar si debe perder una vida
	if errores >= ERRORES_POR_VIDA:

		errores = 0

		perder_vida()

# ==========================================
# PERDER UNA VIDA
# ==========================================

func perder_vida() -> void:

	if vidas <= 0:
		return

	vidas -= 1

	# Actualizar los corazones
	vidas_actualizadas.emit(vidas)

	# Comprobar Game Over
	if vidas == 0:

		game_over.emit()

# ==========================================
# REINICIAR VIDAS
# ==========================================

func reiniciar_vidas() -> void:

	vidas = VIDAS_MAXIMAS
	errores = 0

	vidas_actualizadas.emit(vidas)

# ==========================================
# CONSULTAR VIDAS
# ==========================================

func obtener_vidas() -> int:

	return vidas


func obtener_errores() -> int:

	return errores
