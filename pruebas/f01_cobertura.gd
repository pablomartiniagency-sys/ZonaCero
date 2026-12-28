extends "res://../pruebas/f01_v21.gd"
## Orden experimental. El perfil acepta cubrir al primer defensor expuesto al aviso.
var protegido := false
var ordenes := 0

func _ataque_lider() -> void:
	if not protegido and _tramos[_duelo.jefe.tramo] <= 0 and _saldo >= 20:
		_saldo -= 20
		protegido = true
		ordenes += 1
		return
	super._ataque_lider()

func aplicar_bonos_inicio_ronda() -> void:
	super.aplicar_bonos_inicio_ronda()
	protegido = false
	ordenes = 0
