extends RefCounted
## Manifiesto central de activos visuales (Fase 0 + Fase 1).
## Fuente única de rutas, rejillas y recortes para el Escaparate Visual (--taller),
## los paneles del juego y el validador automático (pruebas/validar_sprites.gd).

const ICONOS_EQUIPO := "res://arte/iconos/equipo_iconos.png"
const ICONOS_ESPEC := "res://arte/iconos/especialidades_iconos.png"
const ICONOS_HAB_CLASES := "res://arte/iconos/habilidades_clases_iconos.png"
const GALONES := "res://arte/iconos/galones.png"
const RELIQUIAS := "res://arte/iconos/reliquias.png"
const COMPONENTE := "res://arte/iconos/componente.png"
# [PLACEHOLDER] C01 · Sustitución disponible en el taller. Ver ARTE_PENDIENTE.md.
const CONTRATOS := "res://arte/iconos/contratos.png"
const HABILIDADES_CAT := "res://arte/iconos/habilidades_cat.png"
const TALLER_FONDO := "res://arte/escenarios/taller.png"
const PORTALES_12 := "res://arte/escenarios/portales_12.png"
const LATERALES := "res://arte/escenarios/laterales.png"
const ACCESOS := "res://arte/accesos.png"
const ESPECIALES := "res://arte/especiales.png"
const ACC_CORREDOR := "res://arte/horda/corredor_acciones.png"
const ACC_BLINDADO := "res://arte/horda/blindado_acciones.png"
const ACC_MUTANTE := "res://arte/horda/mutante_acciones.png"
const JEFES := "res://arte/jefes.png"
const JEFE_LENADOR := "res://arte/jefes/lenador_acciones.png"
const JEFE_INCENDIARIO := "res://arte/jefes/incendiario_acciones.png"
const JEFE_ALCAIDE := "res://arte/jefes/alcaide_acciones.png"
const JEFE_REINA := "res://arte/jefes/reina_acciones.png"
const RETRATOS_JEFES := "res://arte/jefes/retratos_jefes.png"
const MINI_ESCUDERO := "res://arte/jefes/escudero_acciones.png"
const MINI_CARNICERO := "res://arte/jefes/carnicero_acciones.png"
const MINI_ACECHADOR := "res://arte/jefes/acechador_acciones.png"
const MINI_CIRUJANO := "res://arte/jefes/cirujano_acciones.png"
const MINI_COLOSO := "res://arte/jefes/coloso_acciones.png"
const MINI_MATRIARCA := "res://arte/jefes/matriarca_acciones.png"
const RETRATOS_MINIJEFES := "res://arte/jefes/retratos_minijefes.png"
const VFX_COMBATE := "res://arte/vfx/vfx_combate.png"
const VEHICULOS := "res://arte/defensores/evoluciones/vehiculos.png"
const COMPLEMENTOS_F3 := "res://arte/defensores/complementos_f3.png"
const COMPLEMENTOS_F4 := "res://arte/defensores/complementos_f4.png"
const COMPLEMENTOS_F5 := "res://arte/defensores/complementos_f5.png"
const MARCOS_ERAS := "res://arte/ui/marcos_eras.png"
const CRECIMIENTO_F6 := "res://arte/iconos/crecimiento_f6.png"
const HUD_UI_F6 := "res://arte/iconos/hud_ui_f6.png"
const TELESCOPIO := "res://arte/defensas/telescopio.png"
const ANCLAS_DEFENSORES := "res://datos/anclas_defensores.json"

const EVOLUCIONES := [
	{"id": "base", "nombre": "Base", "ruta": "res://arte/supervivientes.png", "cols": 3, "filas": 2, "desc": "Traje inicial de campaña"},
	{"id": "bosque", "nombre": "Bosque · Camo", "ruta": "res://arte/defensores/evoluciones/bosque.png", "cols": 3, "filas": 2, "desc": "Camuflaje ghillie, silenciador y óptica"},
	{"id": "acero", "nombre": "Acero · Táctico", "ruta": "res://arte/defensores/evoluciones/acero.png", "cols": 3, "filas": 2, "desc": "Chaleco táctico, placas y armamento mejorado"},
	{"id": "escarlata", "nombre": "Escarlata · Asalto", "ruta": "res://arte/defensores/evoluciones/escarlata.png", "cols": 3, "filas": 2, "desc": "Asalto carmesí, punto rojo y cargador ampliado"},
	{"id": "tormenta", "nombre": "Tormenta · Ráfaga", "ruta": "res://arte/defensores/evoluciones/tormenta.png", "cols": 3, "filas": 2, "desc": "Especialidad Ráfaga · módulo lanzacohetes"},
	{"id": "plasma", "nombre": "Plasma · Perforante", "ruta": "res://arte/defensores/evoluciones/plasma.png", "cols": 3, "filas": 2, "desc": "Especialidad Perforante · núcleo de plasma"},
	{"id": "infernal", "nombre": "Infernal · Napalm", "ruta": "res://arte/defensores/evoluciones/infernal.png", "cols": 3, "filas": 2, "desc": "Especialidad Napalm · armadura magma"},
	{"id": "solar", "nombre": "Solar · Definitivo", "ruta": "res://arte/defensores/evoluciones/solar.png", "cols": 3, "filas": 2, "desc": "Evolución definitiva de élite (Centinela → Titán)"},
]

const VIAJE_ATLAS := [
	# [PLACEHOLDER] A02 · Revisar los dos estados de Aldeas juntos. Ver ARTE_PENDIENTE.md.
	{"region": "Aldeas", "ruinas": "res://arte/aldeas-atlas.png", "libre": "res://arte/aldeas-libre.png", "filas": 6},
	{"region": "Pueblos", "ruinas": "res://arte/escenarios/viaje/pueblos-atlas.png", "libre": "res://arte/escenarios/viaje/pueblos-libre.png", "filas": 6},
	{"region": "Ciudades", "ruinas": "res://arte/escenarios/viaje/ciudades-atlas.png", "libre": "res://arte/escenarios/viaje/ciudades-libre.png", "filas": 6},
	{"region": "Metrópolis", "ruinas": "res://arte/escenarios/viaje/metropolis-atlas.png", "libre": "res://arte/escenarios/viaje/metropolis-libre.png", "filas": 6},
]

# [PLACEHOLDER] B01–B06 · Banners de clase. Ver ARTE_PENDIENTE.md.
const BANNERS_EQUIPO := {
	"voluntario": "res://arte/iconos/banners/equipo_voluntario.png",
	"exploradora": "res://arte/iconos/banners/equipo_exploradora.png",
	"cazador": "res://arte/iconos/banners/equipo_cazador.png",
	"soldado": "res://arte/iconos/banners/equipo_soldado.png",
	"francotiradora": "res://arte/iconos/banners/equipo_francotiradora.png",
	"comando": "res://arte/iconos/banners/equipo_comando.png",
}

# [PLACEHOLDER] B07–B09 · Banners de especialidad. Ver ARTE_PENDIENTE.md.
const BANNERS_ESPEC := {
	"rafaga": "res://arte/iconos/banners/espec_rafaga.png",
	"perforante": "res://arte/iconos/banners/espec_perforante.png",
	"napalm": "res://arte/iconos/banners/espec_napalm.png",
}

## Lista estricta para pruebas/validar_sprites.gd: [ruta, ancho_min, alto_min, requiere_alfa]
const REQUISITOS := [
	[ICONOS_EQUIPO, 512, 384, true],
	[ICONOS_ESPEC, 320, 192, true],
	[ICONOS_HAB_CLASES, 640, 320, true],
	[GALONES, 512, 256, true],
	[RELIQUIAS, 512, 384, true],
	[COMPONENTE, 128, 128, true],
	[CONTRATOS, 768, 512, false],
	[HABILIDADES_CAT, 768, 512, false],
	[TALLER_FONDO, 1280, 720, false],
	[PORTALES_12, 1536, 864, true],
	[LATERALES, 1024, 682, true],
	[ESPECIALES, 1024, 768, true],
	[ACC_CORREDOR, 1024, 256, true],
	[ACC_BLINDADO, 1024, 256, true],
	[ACC_MUTANTE, 1024, 256, true],
	[JEFES, 1024, 1024, true],
	[JEFE_LENADOR, 1024, 256, true],
	[JEFE_INCENDIARIO, 1024, 256, true],
	[JEFE_ALCAIDE, 1024, 256, true],
	[JEFE_REINA, 1024, 256, true],
	[RETRATOS_JEFES, 256, 64, true],
	[MINI_ESCUDERO, 1024, 256, true],
	[MINI_CARNICERO, 1024, 256, true],
	[MINI_ACECHADOR, 1024, 256, true],
	[MINI_CIRUJANO, 1024, 256, true],
	[MINI_COLOSO, 1024, 256, true],
	[MINI_MATRIARCA, 1024, 256, true],
	[RETRATOS_MINIJEFES, 384, 64, true],
	[VFX_COMBATE, 512, 256, true],
	[VEHICULOS, 960, 640, true],
	[COMPLEMENTOS_F3, 1024, 256, true],
	[COMPLEMENTOS_F4, 1024, 256, true],
	[COMPLEMENTOS_F5, 1024, 256, true],
	[MARCOS_ERAS, 192, 192, true],
	[CRECIMIENTO_F6, 640, 128, true],
	[HUD_UI_F6, 256, 64, true],
	[TELESCOPIO, 192, 192, true],
	["res://arte/defensores/evoluciones/bosque.png", 960, 640, true],
	["res://arte/defensores/evoluciones/acero.png", 960, 640, true],
	["res://arte/defensores/evoluciones/escarlata.png", 960, 640, true],
	["res://arte/defensores/evoluciones/tormenta.png", 960, 640, true],
	["res://arte/defensores/evoluciones/plasma.png", 960, 640, true],
	["res://arte/defensores/evoluciones/solar.png", 960, 640, true],
	["res://arte/defensores/evoluciones/infernal.png", 960, 640, true],
	["res://arte/escenarios/viaje/pueblos-atlas.png", 720, 960, false],
	["res://arte/escenarios/viaje/pueblos-libre.png", 720, 960, false],
	["res://arte/escenarios/viaje/ciudades-atlas.png", 768, 768, false],
	["res://arte/escenarios/viaje/ciudades-libre.png", 768, 768, false],
	["res://arte/escenarios/viaje/metropolis-atlas.png", 768, 768, false],
	["res://arte/escenarios/viaje/metropolis-libre.png", 768, 768, false],
]

static func rect_celda(tex: Texture2D, col: int, fila: int, cols: int, filas: int) -> Rect2:
	var cw := float(tex.get_width()) / float(cols)
	var ch := float(tex.get_height()) / float(filas)
	return Rect2(float(col) * cw, float(fila) * ch, cw, ch)

static func rect_equipo(clase_idx: int, pieza_idx: int) -> Rect2:
	return Rect2(float(clampi(pieza_idx, 0, 7)) * 64.0, float(clampi(clase_idx, 0, 5)) * 64.0, 64.0, 64.0)

static func rect_espec(rama_idx: int, nodo_idx: int) -> Rect2:
	return Rect2(float(clampi(nodo_idx, 0, 4)) * 64.0, float(clampi(rama_idx, 0, 2)) * 64.0, 64.0, 64.0)

static func rect_hab_clase(clase_adv_idx: int, nodo_idx: int) -> Rect2:
	return Rect2(float(clampi(nodo_idx, 0, 9)) * 64.0, float(clampi(clase_adv_idx, 0, 4)) * 64.0, 64.0, 64.0)

static func rect_galon(tex: Texture2D, rango_idx: int) -> Rect2:
	var r := clampi(rango_idx, 0, 7)
	return rect_celda(tex, r % 4, r / 4, 4, 2)

static func rect_reliquia(tex: Texture2D, zona_idx: int) -> Rect2:
	var z := clampi(zona_idx, 0, 11)
	return rect_celda(tex, z % 4, z / 4, 4, 3)

static func rect_contrato(tex: Texture2D, clase_idx: int) -> Rect2:
	var c := clampi(clase_idx, 0, 5)
	return rect_celda(tex, c % 3, c / 3, 3, 2)

static func rect_retrato_jefe(reg_idx: int) -> Rect2:
	var r := clampi(reg_idx, 0, 3)
	return Rect2(float(r) * 64.0, 0.0, 64.0, 64.0)

static func rect_retrato_minijefe(mini_idx: int) -> Rect2:
	var m := clampi(mini_idx, 0, 5)
	return Rect2(float(m) * 64.0, 0.0, 64.0, 64.0)

static func rect_portal_12(tex: Texture2D, zona_idx: int) -> Rect2:
	var z := clampi(zona_idx, 0, 11)
	return rect_celda(tex, z % 4, z / 4, 4, 3)

## Franja de lugar (0..5 dentro de su región) en viaje/*-atlas.png y *-libre.png
static func rect_lugar_viaje(tex: Texture2D, idx_en_region: int) -> Rect2:
	var i := clampi(idx_en_region, 0, 5)
	var fh := float(tex.get_height()) / 6.0
	return Rect2(0.0, float(i) * fh, float(tex.get_width()), fh)
