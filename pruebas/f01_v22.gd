extends "res://../pruebas/f01_cobertura.gd"
## Una oportunidad por duelo tras la señal. La intercepción amortigua el daño.
var aviso := -1
var acepta := false
var coste := 0

func reaccionar() -> void:
	aviso = _paso

func aplicar_bonos_inicio_ronda() -> void:
	super.aplicar_bonos_inicio_ronda()
	aviso = -1
	coste = 0

func _ataque_lider() -> void:
	var precio := 20 + 15 * int(zona / 3)
	var tramo: int = _duelo.jefe.tramo
	if acepta and not protegido and aviso >= 0 and _paso-aviso >= 12 and _tramos[tramo] <= 0 and _saldo >= precio:
		_saldo -= precio
		coste = precio
		protegido = true
		ordenes += 1
		_anotar("ataque_lider",_duelo.indice,_duelo.jefe.distancia)
		var impacto := _dano_lider(_duelo.ataques[_duelo.indice],_reduccion_lider())
		_danar_puesto(ceili(impacto*0.35),tramo,_duelo.jefe.id,_duelo.jefe.distancia)
	else:
		# Evitar la intercepción perfecta de V2.1.
		var anterior := protegido
		protegido = true
		super._ataque_lider()
		protegido = anterior
	aviso = -1
