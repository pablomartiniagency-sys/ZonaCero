extends RefCounted
## Ensayo de la primera oleada de Las Eras. Calendario en pasos a 60 Hz.
const Catalogo = preload("res://datos/catalogo.gd")
const Despliegue = preload("res://simulacion/despliegue.gd")
const SEMILLA := 19028
const CORREDOR := {"vida":24, "avance":8, "golpe":5, "intervalo":48}
const RIFLE := {"dano":24,"avance":78,"intervalo":42}
const INICIO := 1200
const GRUPOS := 4
const CICLO := 320
const LENTOS := 12
const VELOCES := 6
const FILA := LENTOS+VELOCES
const AVANZADILLA := 36
const TOTAL := AVANZADILLA+GRUPOS*FILA
const RAPIDOS := GRUPOS*VELOCES
const PAUSA := 8
const PRIMERO := INICIO+LENTOS*PAUSA

static func datos(saldo:int) -> Dictionary:
	var config=Catalogo.cargar("asedio_pinar")
	config.id="incursion_eras"
	config.ola.cantidad=TOTAL
	config.ola.saldo=saldo
	config.ola.distancia=1240
	config.ola.variacion=44
	config.ola.intervalo=26
	config.muro.resistencia=22
	config.aliado.vida=30
	config.mejora.dano=10
	config.mejora.intervalo=36
	return config
