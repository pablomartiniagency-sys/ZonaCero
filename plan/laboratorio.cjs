'use strict'

// node plan/laboratorio.cjs campana.json apoyo.json laboratorio.html [v2.json]
// El informe se puede abrir directamente, sin servidor ni archivos auxiliares.
const fs = require('node:fs')
const path = require('node:path')
const comparar = require('./comparar.cjs')

function cargar(archivo, campana, v2 = false) {
  const datos = JSON.parse(fs.readFileSync(archivo, 'utf8').replace(/^\uFEFF/, ''))
  const { perfiles, filas } = datos
  if (!perfiles || typeof perfiles !== 'object' || Array.isArray(perfiles) ||
      !Array.isArray(filas) || !filas.length) throw Error(archivo + ' debe contener perfiles y filas con resultados')
  let enteros = campana
    ? 'semilla intento zona monedas entrada gasto ingresos perdidas componentes meritos formacion vivos caidos golpes decisiones era clases bajas gasto_reclutas gasto_equipo gasto_reparar gana_componentes gana_meritos puntos_libres pasivas rango_pts tecnologias obras meritos_estrellas rescate premio_lider semilla_efectiva'
    : 'semilla torreta granadas minas vivos brechas golpes muro bajas'
  const vistos = new Set()
  if (v2) enteros += ' capacidad gasto_mando nivel_torreta bajas_torreta bajas_granadas bajas_minas disparos_torreta granadas minas bajas_frente bajas_mando gasto_torreta gasto_suministros'
  const tiempos = campana ? ['duracion_s', 'hueco_s', 'duelo_s'] : ['duracion_s']
  for (const [i, f] of filas.entries()) {
    const error = campo => { throw Error(archivo + ' · Fila ' + (i + 1) + ' · Revisar ' + campo) }
    if (!f || typeof f.perfil !== 'string' || !f.perfil || !Object.hasOwn(perfiles, f.perfil) ||
        typeof perfiles[f.perfil] !== 'string') error('perfil')
    for (const k of enteros.split(' ')) if (!Number.isSafeInteger(f[k]) || (k !== 'semilla' && f[k] < 0)) error(k)
    for (const k of tiempos) if (!Number.isFinite(f[k]) || f[k] < 0) error(k)
    if (campana) {
      if (f.zona < 1 || f.zona > 12 || f.intento < 1 || typeof f.victoria !== 'boolean') error('zona, intento o victoria')
      if (!Number.isFinite(f.primer_golpe_s) || typeof f.doctrina !== 'string') error('primer golpe o doctrina')
      if (v2) {
        if (!Number.isFinite(f.presion_pct) || f.presion_pct <= 0) error('presión de la horda')
        if (f.formacion > f.capacidad || f.capacidad > 80) error('capacidad')
        if (f.gasto_torreta + f.gasto_suministros !== f.gasto_mando) error('gasto de mando')
        if (f.bajas_torreta + f.bajas_granadas + f.bajas_minas !== f.bajas_mando ||
            f.bajas_mando > f.bajas_frente || f.bajas_frente > f.bajas) error('bajas de mando')
      }
      if (f.gasto !== f.gasto_equipo + f.gasto_reclutas + f.gasto_reparar + (v2 ? f.gasto_mando : 0)) error('desglose de gastos')
      if (f.entrada + f.ingresos - f.gasto - f.perdidas !== f.monedas) error('cuadre de monedas')
    } else if (f.torreta + f.granadas + f.minas > f.bajas) error('bajas de apoyo')
    const clave = JSON.stringify([f.perfil, f.semilla, f.intento, f.zona])
    if (vistos.has(clave)) error('resultado duplicado')
    vistos.add(clave)
  }
  return datos
}

function informe(comparar) {
  const porId = id => document.getElementById(id)
  const [actual, apoyo, v2] = JSON.parse(porId('resultados').textContent)
  const formato = new Intl.NumberFormat('es-ES', { maximumFractionDigits: 1, useGrouping: 'always' })
  const n = v => formato.format(v)
  const texto = v => String(v).replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;')
  const nombre = id => texto(id === 'logistica' ? 'Logística' : id === 'balistica' ? 'Balística'
    : id.replaceAll('_', ' ').replace(/^./, c => c.toUpperCase()))
  const suma = (lista, k) => lista.reduce((total, f) => total + f[k], 0)
  const media = (lista, k) => suma(lista, k) / lista.length
  const max = (lista, k) => lista.reduce((m, f) => Math.max(m, f[k]), 0)
  const mmss = s => Math.floor(Math.round(s) / 60) + ' min ' + String(Math.round(s) % 60).padStart(2, '0') + ' s'
  const zona = z => 'Z' + String(z).padStart(2, '0')
  const colores = ['#ffc269', '#6ae1be', '#86beff', '#ff9281', '#d2adff', '#dee776', '#67ddea', '#fc9dce', '#a7ec88', '#f1f3f5', '#d9ac73', '#9cafff', '#ff6492']
  const tono = i => colores[i % colores.length]
  const insignia = (perfil, i) => '<i style="background:' + tono(i) + '"></i>' + nombre(perfil)
  const zonas = ['El Pinar', 'Las Eras', 'Valle Verde', 'Piedralba', 'San Román', 'Puerto Viejo',
    'Río Claro', 'Santa Lucía', 'Costa Norte', 'Nueva Aurora', 'Ciudad Central', 'Último Bastión']
  const indicadores = {
    formacion: 'Puestos ocupados', vivos: 'Supervivientes', caidos: 'Caídos', clases: 'Clases conocidas', era: 'Era',
    monedas: 'Monedas al cierre', entrada: 'Monedas al entrar', ingresos: 'Ingresos', gasto: 'Gasto', perdidas: 'Retirado al caer',
    componentes: 'Componentes', meritos: 'Méritos', golpes: 'Golpes al muro', hueco_s: 'Mayor pausa entre decisiones (s)',
    decisiones: 'Decisiones', duracion_s: 'Duración (s)', bajas: 'Infectados eliminados',
    gasto_reclutas: 'Gasto en reclutas', gasto_equipo: 'Equipo y ramas', gasto_reparar: 'Reparaciones',
    gana_componentes: 'Componentes ganados', gana_meritos: 'Méritos ganados', puntos_libres: 'Puntos libres',
    rescate: 'Rescate', premio_lider: 'Premio del líder', duelo_s: 'Duelo (s)', pasivas: 'Pasivas recogidas',
    rango_pts: 'Puntos de rango', tecnologias: 'Tecnologías', meritos_estrellas: 'Méritos en estrellas', obras: 'Obras'
  }
  const cambios = {
    capacidad: 'Plazas disponibles en total', presion_pct: 'Vida de la horda (%)', gasto_mando: 'Coste del mando',
    gasto_torreta: 'Inversión en torreta', gasto_suministros: 'Suministros', bajas_frente: 'Bajas del frente cercano',
    bajas_mando: 'Bajas del mando', cuota_mando: 'Cuota del mando en el frente (%)',
    nivel_torreta: 'Nivel de torreta', bajas_torreta: 'Bajas por torreta', bajas_granadas: 'Bajas por granadas',
    bajas_minas: 'Bajas por minas', disparos_torreta: 'Disparos de torreta', granadas: 'Granadas usadas', minas: 'Minas colocadas'
  }

  if (v2) {
    for (const f of v2.filas) f.cuota_mando = f.bajas_frente ? 100 * f.bajas_mando / f.bajas_frente : 0
    if (v2.filas.every(f => Number.isFinite(f.dano_mando) && Number.isFinite(f.sobrecalentamientos))) {
      cambios.dano_mando = 'Daño útil del mando'
      cambios.sobrecalentamientos = 'Sobrecalentamientos'
    }
  }

  function agrupar(filas, clave) {
    const grupos = new Map()
    for (const f of filas) {
      const id = clave(f)
      if (!grupos.has(id)) grupos.set(id, [])
      grupos.get(id).push(f)
    }
    return [...grupos.values()]
  }
  function tabla(id, columnas, filas) {
    porId(id).innerHTML = '<thead><tr>' + columnas.map(c => '<th scope="col">' + c + '</th>').join('') +
      '</tr></thead><tbody>' + filas.map(f => '<tr><th scope="row">' + f[0] + '</th>' +
        f.slice(1).map(v => '<td>' + v + '</td>').join('') + '</tr>').join('') + '</tbody>'
  }
  function opciones(id, valores, todas, mostrar = String) {
    const control = porId(id)
    const previo = control.value
    control.innerHTML = (todas ? '<option value="">' + todas + '</option>' : '') +
      valores.map(v => '<option value="' + texto(v) + '">' + mostrar(v) + '</option>').join('')
    if (valores.some(v => String(v) === previo)) control.value = previo
  }
  function filtro(id, filas, k) {
    const valores = [...new Set(filas.map(f => f[k]))]
    opciones(id, valores.sort((a, b) => a - b), k === 'semilla' ? 'Todas' : 'Todos')
    return filas.filter(f => !porId(id).value || String(f[k]) === porId(id).value)
  }
  function leyenda(id, grupos, perfiles) {
    porId(id).innerHTML = grupos.map(([f], i) => '<li><b>' + insignia(f.perfil, i) + '</b> ' +
      texto(perfiles[f.perfil]) + '</li>').join('')
  }

  // Promediar por zona solo las expediciones que llegaron a jugarla.
  function grafica(grupos) {
    const k = porId('metrica').value
    const series = grupos.map(g => agrupar(g, f => f.zona).map(filas => ({
      zona: filas[0].zona, valor: media(filas, k), muestras: filas.length, perfil: filas[0].perfil
    })).sort((a, b) => a.zona - b.zona))
    const tope = Math.max(4, Math.ceil(max(series.flat(), 'valor') / 4) * 4)
    const x = z => 100 + (z - 1) * 79
    const y = v => 210 - 166 * v / tope
    const svg = ['<title>' + (indicadores[k] || cambios[k]) + ' por zona</title>']
    for (const [i, r] of ['ALDEAS', 'PUEBLOS', 'CIUDADES', 'METRÓPOLIS'].entries()) {
      const inicio = x(3 * i + 1) - 39
      svg.push('<rect x="' + inicio + '" width="236" height="222" fill="' + (i % 2 ? '#132434' : '#101e2b') + '"/>',
        '<text x="' + (inicio + 118) + '" y="23">' + r + '</text>')
    }
    for (let i = 0; i <= 4; i++) {
      const v = tope * i / 4
      svg.push('<path d="M61 ' + y(v) + 'h948" stroke="#304254"/>',
        '<text x="54" y="' + (y(v) + 4) + '" style="text-anchor:end">' + n(v) + '</text>')
    }
    zonas.forEach((_, i) => svg.push('<text x="' + x(i + 1) + '" y="239">' + zona(i + 1) + '</text>'))
    series.forEach((serie, i) => {
      const puntos = serie.map(p => x(p.zona) + ',' + y(p.valor)).join(' ')
      svg.push('<g id="linea' + i + '"><polyline fill="none" stroke="' + tono(i) + '" stroke-width="2.5" points="' + puntos + '"/>')
      for (const p of serie) svg.push('<circle cx="' + x(p.zona) + '" cy="' + y(p.valor) + '" r="4" fill="' + tono(i) +
        '"><title>' + nombre(p.perfil) + ' · ' + zonas[p.zona - 1] + ' · ' + n(p.valor) + ' · n=' + p.muestras + '</title></circle>')
      svg.push('</g>')
    })
    porId('grafica').innerHTML = svg.join('')
    porId('claves').innerHTML = grupos.map(([f], i) => '<button aria-pressed="false">' + insignia(f.perfil, i) + '</button>').join('')
    const botones = [...porId('claves').children]
    botones.forEach((boton, i) => {
      boton.onclick = () => {
        const destacar = boton.getAttribute('aria-pressed') === 'false'
        botones.forEach((b, j) => {
          b.setAttribute('aria-pressed', String(destacar && j === i))
          porId('linea' + j).style.opacity = destacar && j !== i ? '.08' : '1'
        })
      }
    })
    tabla('medias', ['Perfil', ...zonas.map((_, i) => zona(i + 1))], series.map((serie, i) => [
      insignia(serie[0].perfil, i), ...zonas.map((_, j) => {
        const punto = serie.find(p => p.zona === j + 1)
        return punto ? n(punto.valor) + ' <small>×' + punto.muestras + '</small>' : '—'
      })
    ]))
  }

  function actualizar() {
    const vista = v2 ? porId('vista').value : 'actual'
    const doble = vista === 'comparar'
    const experimental = vista === 'v2'
    const campana = vista === 'actual' ? actual : v2
    if (v2) {
      porId('parejas').hidden = !doble
      porId('individual').hidden = doble
    }
    let filas = filtro('semilla', campana.filas, 'semilla')
    const todosIntentos = filas
    filas = filtro('intento', filas, 'intento')
    opciones('perfil', [...new Set(filas.map(f => f.perfil))], 'Todos', nombre)
    filas = filas.filter(f => !porId('perfil').value || f.perfil === porId('perfil').value)
    if (doble) {
      comparar(actual, v2, filas, {porId, nombre, suma, max, n, zona, agrupar, tabla, opciones, zonas, indicadores})
      return
    }
    const variables = experimental ? {...indicadores, ...cambios} : indicadores
    opciones('metrica', Object.keys(variables), '', k => variables[k])
    const grupos = agrupar(filas, f => f.perfil)
    const resumen = grupos.map(g => {
      const expediciones = agrupar(g, f => f.semilla + '/' + f.intento)
      const finales = expediciones.map(e => e.reduce((a, b) => a.zona > b.zona ? a : b))
      const ganadas = finales.filter(f => f.zona === 12 && f.victoria)
      const duracion = suma(g, 'duracion_s') / expediciones.length
      const total = k => n(suma(g, k) / expediciones.length)
      return { perfil: g[0].perfil, cantidad: finales.length, victorias: ganadas.length, ganadas,
        zona: media(finales, 'zona'), duracion, hueco: max(g, 'hueco_s'), total, saldo: ganadas.length ? n(media(ganadas, 'monedas')) : '—' }
    })
    const victorias = suma(resumen, 'victorias')
    const pausa = filas.reduce((a, b) => a.hueco_s > b.hueco_s ? a : b)
    const ricas = resumen.flatMap(r => r.ganadas)
    porId('datos').innerHTML = [
      [victorias + ' / ' + suma(resumen, 'cantidad'), 'Victorias en Z12'],
      [mmss(suma(filas, 'duracion_s') / suma(resumen, 'cantidad')), 'Combate por expedición'],
      [n(pausa.hueco_s) + ' s', 'Mayor intervalo sin decidir'],
      [ricas.length ? n(media(ricas, 'monedas')) : '—', 'Monedas por victoria final']
    ].map(([v, t]) => '<div><b>' + v + '</b>' + t + '</div>').join('')
    grafica(grupos)
    tabla('comparacion', ['Perfil', 'Victorias', 'Zona media', 'Combate', 'Decisiones', 'Hueco máx.', 'Golpes', 'Caídos', 'Gasto', 'Saldo al ganar'],
      resumen.map((r, i) => [insignia(r.perfil, i), r.victorias + '/' + r.cantidad, n(r.zona), mmss(r.duracion),
        r.total('decisiones'), n(r.hueco) + ' s', r.total('golpes'), r.total('caidos'), r.total('gasto'), r.saldo]))
    leyenda('estrategias', grupos, campana.perfiles)
    const vueltas = agrupar(filas, f => f.perfil + '/' + f.intento)
    tabla('premios', ['Perfil', 'Intento', 'Muestra', 'Zonas ganadas', 'Componentes', 'Comp./min', 'Méritos', 'Méritos/min', 'Reclutas', 'Equipo', 'Reparar', ...(experimental ? ['Mando'] : []), 'Retirado'],
      vueltas.map(g => {
        const cuentas = new Set(g.map(f => f.semilla)).size
        const porCuenta = k => n(suma(g, k) / cuentas)
        const minutos = suma(g, 'duracion_s') / 60
        return [nombre(g[0].perfil), g[0].intento, cuentas, porCuenta('victoria'), porCuenta('gana_componentes'),
          minutos ? n(suma(g, 'gana_componentes') / minutos) : '—', porCuenta('gana_meritos'),
          minutos ? n(suma(g, 'gana_meritos') / minutos) : '—',
          ...['gasto_reclutas','gasto_equipo','gasto_reparar',...(experimental ? ['gasto_mando'] : []),'perdidas'].map(porCuenta)]
      }))
    const causas = agrupar(filas.filter(f => !f.victoria), f => f.zona).sort((a, b) => b.length - a.length)
    const perdida = causas.length ? 'En ' + zona(causas[0][0].zona) + ' hubo ' + causas[0].length + ' derrotas de ' +
      filas.filter(f => f.zona === causas[0][0].zona).length + ' intentos en esa zona. Revisa las bajas y la inversión previa.' :
      'Ninguna zona jugada terminó en derrota. Contrasta esta selección con estrategias de menor inversión.'
    porId('lectura').innerHTML = '<li><b>Ritmo.</b> ' + nombre(pausa.perfil) + ' pasó ' + n(pausa.hueco_s) +
      ' s sin tomar otra decisión en ' + zona(pausa.zona) + ' (semilla ' + pausa.semilla + ', intento ' + pausa.intento +
      '). Comprueba si hubo alguna compra útil disponible.</li><li><b>Dificultad.</b> ' + perdida + '</li>' +
      (ricas.length ? '<li><b>Economía.</b> Quienes vencieron entraron en Z12 con ' + n(media(ricas, 'entrada')) +
      ' monedas de media. Compara ese saldo con los ingresos y gastos finales antes de cambiar precios.</li>' : '')
    const porCuenta = agrupar(todosIntentos.filter(f => !porId('perfil').value || f.perfil === porId('perfil').value),
      f => JSON.stringify([f.perfil, f.semilla]))
    tabla('intentos', ['Cuenta', 'Semilla base', 'Intento 1', 'Intento 2', 'Zonas ganadas Δ', 'Componentes Δ', 'Méritos Δ', 'Gasto Δ'],
      porCuenta.map(cuenta => {
        const [a, b] = [1, 2].map(i => cuenta.filter(f => f.intento === i))
        const fin = g => g.length ? (g.every(f => f.victoria) ? 'Supera ' : 'Cae en ') + zona(max(g, 'zona')) : '—'
        const cambio = k => {
          if (!a.length || !b.length) return '—'
          const d = suma(b, k) - suma(a, k)
          return (d > 0 ? '+' : '') + n(d)
        }
        return [nombre(cuenta[0].perfil), cuenta[0].semilla, fin(a), fin(b), cambio('victoria'),
          cambio('gana_componentes'), cambio('gana_meritos'), cambio('gasto')]
      }))
    const campos = ['entrada', 'ingresos', 'gasto', 'gasto_reclutas', 'gasto_equipo', 'gasto_reparar', 'perdidas', 'monedas',
      'componentes', 'gana_componentes', 'meritos', 'gana_meritos', 'formacion', 'vivos', 'caidos',
      'golpes', 'decisiones', 'hueco_s', 'duracion_s', 'era', 'clases', 'puntos_libres', 'bajas', 'rescate',
      'premio_lider', 'duelo_s', 'pasivas', 'rango_pts', 'tecnologias', 'meritos_estrellas', 'obras']
    if (experimental) campos.push(...Object.keys(cambios))
    tabla('detalle', ['Perfil', 'Semilla base', 'Intento', 'Semilla efectiva', 'Zona', 'Resultado',
      ...campos.map(k => variables[k]), 'Primer golpe (s)', 'Doctrina'],
      filas.map(f => [nombre(f.perfil), f.semilla, f.intento, f.semilla_efectiva, zona(f.zona) + ' · ' + zonas[f.zona - 1],
        f.victoria ? '<em>Superada</em>' : '<strong>Derrota</strong>', ...campos.map(k => n(f[k])),
        f.primer_golpe_s < 0 ? '—' : n(f.primer_golpe_s), nombre(f.doctrina) || '—']))
  }

  function actualizarApoyo() {
    const filas = filtro('semillaB', apoyo.filas, 'semilla')
    const grupos = agrupar(filas, f => f.perfil)
    tabla('bastion', ['Intervención', 'Pruebas', 'Torreta', 'Granadas', 'Minas', 'Aporte', 'Vivos / 80', 'Golpes', 'Brechas', 'PV muro', 'Duración'],
      grupos.map((g, i) => {
        const propias = suma(g, 'torreta') + suma(g, 'granadas') + suma(g, 'minas')
        return [insignia(g[0].perfil, i), g.length, ...['torreta', 'granadas', 'minas'].map(k => n(media(g, k))),
          suma(g, 'bajas') ? n(100 * propias / suma(g, 'bajas')) + ' %' : '—',
          ...['vivos', 'golpes', 'brechas', 'muro'].map(k => n(media(g, k))), n(media(g, 'duracion_s')) + ' s']
      }))
    leyenda('tacticas', grupos, apoyo.perfiles)
  }
  opciones('metrica', Object.keys(indicadores), '', k => indicadores[k])
  porId('metrica').value = 'monedas'
  if (v2) {
    porId('vista').onchange = actualizar
    porId('medidaPar').onchange = actualizar
  }
  for (const id of ['semilla', 'intento', 'perfil', 'metrica']) porId(id).onchange = actualizar
  porId('semillaB').onchange = actualizarApoyo
  actualizar()
  actualizarApoyo()
}

function generar() {
  const [campana, apoyo, salida, v2, ...sobran] = process.argv.slice(2)
  if (!salida || sobran.length || !/\.html?$/i.test(salida) || ![campana, apoyo, ...(v2 ? [v2] : [])].every(p => /\.json$/i.test(p))) {
    throw Error('Uso · node plan/laboratorio.cjs campana.json apoyo.json salida.html [v2.json]')
  }
  const datos = [cargar(campana, true), cargar(apoyo, false)]
  if (v2) datos.push(cargar(v2, true, true))
  const contenido = JSON.stringify(datos).replaceAll('<', '\\u003c')
  const html = `<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'">
<title>Zona Cero · Laboratorio de equilibrio</title>
<style>
:root{color-scheme:dark;--oro:#ffc269;--luz:#80e7cf;--gris:#b5c5d5;--linea:#2d4153;--fondo:#0b141d;--panel:#11202d}
*{box-sizing:border-box}
html{background:var(--fondo);color:#f3f5ef;font:15px/1.5 "Segoe UI",sans-serif}
body{margin:0 auto;width:min(94%,1420px);padding-bottom:32px}
header,.barra,nav,#claves{display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap}
header{padding:18px 0;border-bottom:1px solid var(--linea)}
header b,.placa,label,footer{font:bold 12px/1.4 Consolas,monospace;text-transform:uppercase;letter-spacing:1px;color:var(--oro)}
header b{font-size:19px;color:#fff}
header span,summary,b,li::marker{color:var(--oro)}
nav a{font-weight:600;color:var(--gris);text-decoration:none;padding:3px}
a:hover,summary:hover,em{color:var(--luz)}
h1,h2,h3,p{margin:0}
h1{font-size:clamp(26px,3.8vw,47px);letter-spacing:-.04em}
h2{font-size:25px;line-height:1.25}
h3{font-size:18px}
p,ul,small,footer{color:var(--gris)}
p{margin:6px 0 12px}
ul{padding-left:22px;margin:12px 0}
li+li{margin-top:5px}
main>section{padding:22px 0 12px}
.barra{margin:14px 0;align-items:end}
.filtros{display:flex;gap:12px;flex-wrap:wrap;max-width:100%}
label{color:var(--gris);max-width:100%}
select{display:block;width:100%;margin-top:4px;padding:7px 24px 7px 10px;font:14px "Segoe UI",sans-serif;color:white;background:var(--panel);border:1px solid #485d70;border-radius:4px;cursor:pointer}
:focus-visible{outline:2px solid var(--oro);outline-offset:2px}
#datos,#balance{display:grid;grid-template-columns:repeat(4,1fr);gap:10px}
#datos div,#balance div,.panel,details{background:var(--panel);border:1px solid var(--linea);border-radius:7px}
#datos div,#balance div{padding:12px 16px;color:var(--gris);font-size:14px}
#datos b,#balance b{display:block;font:700 clamp(20px,2.1vw,30px)/1.35 Consolas,monospace;color:#fff}
#balance b{font-size:clamp(18px,1.8vw,26px);margin:3px 0}
.anterior{color:var(--oro)}
.nueva{color:var(--luz)}
#datos div:first-child b{color:var(--luz)}
#datos div:nth-child(n+3) b{color:var(--oro)}
.panel,details{margin-top:14px;padding:15px 18px}
.panel .barra{margin-top:0;align-items:center}
.panel p:last-child,.panel ul:last-child{margin-bottom:0}
.panel details{padding:0;border:none}
summary{cursor:pointer;font-weight:600}
.scroll{max-height:65vh;overflow:auto;scrollbar-color:#50687e #0c151f;margin-top:12px}
svg{display:block;width:100%;height:auto;min-width:685px}
svg text{font:13px Consolas,monospace;fill:var(--gris);text-anchor:middle}
circle:hover{stroke:white;stroke-width:3}
#claves{justify-content:center;margin:10px 0 4px;gap:4px}
button{padding:5px 8px;cursor:pointer;background:transparent;border:1px solid transparent;color:inherit;font:inherit;border-radius:4px}
button:hover,button[aria-pressed="true"]{background:#233648;border-color:var(--oro)}
i{display:inline-block;width:10px;height:10px;margin-right:8px;border-radius:2px}
table{width:100%;border-spacing:0;font:14px/1.45 Consolas,monospace;white-space:nowrap;font-variant-numeric:tabular-nums}
th,td{text-align:right;border-bottom:1px solid var(--linea);padding:9px}
th{font-family:"Segoe UI",sans-serif;font-weight:600}
th:first-child{text-align:left;position:sticky;left:0;background:var(--panel)}
thead th,thead th:first-child{position:sticky;top:0;background:#192e3e;color:var(--gris);z-index:1}
thead th:first-child{z-index:2}
tbody tr:hover>*{background:#1b3444}
em,strong{font-style:normal;font-weight:600}
strong{color:#ff998b}
#apoyo{margin-top:12px;border-top:2px solid var(--luz)}
#apoyo .placa{color:var(--luz)}
footer{border-top:1px solid var(--linea);padding-top:14px;margin-top:24px}
@media(max-width:960px){.panel,details{padding:12px}#datos,#balance{grid-template-columns:1fr 1fr}#datos div,#balance div{padding:10px}th,td{padding:7px}body{width:96%}}
</style>
</head>
<body>
<header><b>Zona <span>Cero</span> &nbsp; / &nbsp; F01</b><nav><a href="progresion.html">C20.3</a><a href="pinar.html">El Pinar</a><a href="controles.html">20 intentos · Godot</a><a href="largo.html">Proyección</a><a href="economia21.html">V2.1</a><a href="#apoyo">Bastión</a></nav></header>
<main>
<section id="campana">
<div class="placa">01 / Campaña · 12 zonas</div>
<h1>Laboratorio de equilibrio</h1>
<p>Los perfiles toman decisiones programadas sobre la simulación de campaña. El reloj mide el combate, sin tiempo de lectura, menús ni planificación humana.</p>
<div class="barra"><h2>Expediciones</h2>
<div class="filtros">
${v2 ? '<label>Vista<select id="vista"><option value="comparar">Actual frente a V2</option><option value="v2">V2 experimental</option><option value="actual">Economía actual</option></select></label>' : ''}
<label>Perfil<select id="perfil"></select></label>
<label>Semilla base<select id="semilla"></select></label>
<label>Intento<select id="intento"></select></label>
</div></div>
${v2 ? comparar.plantilla : ''}
<div id="individual"${v2 ? ' hidden' : ''}>
<div id="datos" aria-live="polite"></div>
<div class="panel">
<div class="barra"><h3>Progresión por zona</h3><label>Indicador<select id="metrica"></select></label></div>
<div class="scroll" tabindex="0"><svg id="grafica" viewBox="0 0 1018 250" role="img"></svg></div>
<div id="claves"></div>
<p>Pulsa un nombre para destacar su curva y repite para verlas todas. Cada punto promedia solo las expediciones que jugaron esa zona. Las curvas pueden coincidir.</p>
<details><summary>Consultar valores y tamaño de cada muestra</summary>
<div class="scroll" tabindex="0"><table id="medias" aria-label="Valores medios y número de expediciones por zona"></table></div></details>
</div>
<div class="panel"><h3>Comparativa de estrategias</h3>
<div class="scroll" tabindex="0"><table id="comparacion" aria-label="Comparativa de estrategias"></table></div>
<p>Medias por expedición, salvo el recuento de victorias finales y el mayor intervalo sin una decisión aceptada durante un combate. La zona media incluye la de derrota. Los golpes al muro excluyen los duelos.</p>
<details><summary>Cómo juega cada perfil</summary><ul id="estrategias"></ul></details></div>
<div class="panel"><h3>Recursos por expedición</h3>
<p>Premios brutos y gasto medio por perfil e intento. Compara los componentes por minuto de combate al ganar y al caer. Los tiempos de gestión quedan fuera de esta medida.</p>
<div class="scroll" tabindex="0"><table id="premios" aria-label="Rendimiento de cada expedición"></table></div>
<p>Los gastos se expresan en monedas. Reclutas incluye el coste del primer Voluntario. Al caer se retira el saldo restante, incluido el posible rescate.</p></div>
<div class="panel"><h3>Qué conviene revisar</h3><ul id="lectura"></ul></div>
<details><summary>Primer intento frente al segundo · misma cuenta</summary>
<p>Esta tabla siempre compara los dos intentos cuando están disponibles. Δ indica el segundo menos el primero. Los recursos son premios obtenidos. La semilla cambia en cada intento, así que las diferencias también pueden deberse al azar.</p>
<div class="scroll" tabindex="0"><table id="intentos" aria-label="Comparación de intentos por cuenta"></table></div></details>
<details><summary>Detalle de cada zona y desglose de recursos</summary>
<p>Monedas al cierre = entrada + ingresos − gasto − retirado al caer. El importe retirado incluye el rescate. Los saldos de componentes y méritos se distinguen de los premios por zona. La semilla efectiva suma a la semilla base el número de intentos anteriores.</p>
<div class="scroll" tabindex="0"><table id="detalle" aria-label="Resultados individuales por zona"></table></div></details>
</div>
</section>
<section id="apoyo">
<div class="placa">02 / Ensayo independiente · 80 contra 3.000</div>
<div class="barra"><h2>Intervención en el Bastión</h2><label>Semilla del asedio<select id="semillaB"></select></label></div>
<p>Este prototipo simula el apoyo manual sin economía de campaña. Su filtro es independiente. Las posiciones iniciales son idénticas. Las semillas varían el azar del combate. Compara los golpes a los soldados, los supervivientes y las nuevas brechas con el combate automático.</p>
<div class="panel"><h3>Resultados por táctica</h3>
<div class="scroll" tabindex="0"><table id="bastion" aria-label="Medias del Bastión por tipo de intervención"></table></div>
<p>Las tres armas muestran bajas medias por asedio. El aporte divide las bajas conjuntas de las armas entre todas las bajas enemigas de la selección. Los PV del muro suman los tramos restantes.</p>
<ul id="tacticas"></ul></div>
</section>
</main>
<footer>Zona Cero · Simulación a 60 pasos por segundo · Informe local</footer>
<script id="resultados" type="application/json">${contenido}</script>
<script>(${informe.toString()})(${v2 ? comparar.toString() : ''})</script>
</body>
</html>
`
  fs.writeFileSync(salida, html, 'utf8')
  console.log('Informe generado en ' + path.resolve(salida))
}

try {
  generar()
} catch (error) {
  console.error(error.message)
  process.exitCode = 1
}
