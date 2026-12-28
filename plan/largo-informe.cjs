'use strict'

// Se incrusta en el informe. Cada registro representa el cierre de una expedición.
function panel() {
  const id = k => document.getElementById(k)
  const datos = JSON.parse(id('resultados').textContent)
  const n = new Intl.NumberFormat('es-ES', { maximumFractionDigits: 1, useGrouping: 'always' }).format
  const texto = v => String(v).replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;')
  const nombre = k => texto(k === 'ordenes' ? 'Órdenes' : k === 'logistica' ? 'Logística' : k.replaceAll('_', ' ').replace(/^./, c => c.toUpperCase()))
  const suma = (g, k) => g.reduce((s, f) => s + Number(f[k]), 0)
  const media = (g, k) => suma(g, k) / g.length
  const max = (g, k) => Math.max(...g.map(f => f[k]))
  const agrupar = (g, clave) => {
    const m = new Map()
    for (const f of g) {
      const k = clave(f)
      if (!m.has(k)) m.set(k, [])
      m.get(k).push(f)
    }
    return [...m.values()]
  }
  const colores = ['#77e4c4','#ffc469','#8ab7ff','#f99887','#d5a5ff','#b3dc71','#ed9ec5','#77d8f6','#b9bec5','#c6bd85','#d8eded','#94a4f5','#dce987','#f4bdab','#abdab4']
  const cuentas = agrupar(datos, f => JSON.stringify([f.perfil, f.semilla]))
  const perfiles = [...new Set(datos.map(f => f.perfil))]
  const color = perfil => colores[perfiles.indexOf(perfil) % colores.length]
  const marca = p => '<i style="background:' + color(p) + '"></i>' + nombre(p)
  for (const g of cuentas) g.sort((a,b) => a.intento - b.intento)
  function opciones(k, lista, mostrar = texto) {
    id(k).innerHTML = lista.map(v => '<option value="' + texto(v) + '">' + mostrar(v) + '</option>').join('')
    id(k).value = String(lista[0])
  }
  function tabla(k, cols, filas) {
    id(k).innerHTML = '<thead><tr>' + cols.map(c => '<th scope="col">' + c + '</th>').join('') +
      '</tr></thead><tbody>' + filas.map(f => '<tr><th scope="row">' + f[0] + '</th>' +
        f.slice(1).map(v => '<td>' + v + '</td>').join('') + '</tr>').join('') + '</tbody>'
  }
  const medidas = {
    componentes: 'Herramientas disponibles', meritos: 'Veteranía disponible', monedas: 'Oro al cierre',
    gana_componentes: 'Herramientas ganadas · acumulado', gasto_componentes: 'Herramientas usadas · acumulado',
    gana_meritos: 'Veteranía ganada · acumulado', gasto_meritos: 'Veteranía usada · acumulado',
    ingresos: 'Oro ganado · acumulado', gasto: 'Oro gastado · acumulado', victoria: 'Victorias · acumulado',
    zona: 'Última zona alcanzada', clases: 'Clases conocidas', obras: 'Obras', tecnologias: 'Tecnologías',
    veterania: 'Niveles de Veteranía', decisiones: 'Decisiones', ordenes: 'Órdenes', hueco_s: 'Mayor pausa (s)',
    golpes: 'Golpes al muro', caidos: 'Defensores caídos', duracion_s: 'Combate (s)'
  }
  const acumulados = new Set(['gana_componentes','gasto_componentes','gana_meritos','gasto_meritos','ingresos','gasto','victoria'])
  opciones('perfil', ['', ...perfiles], p => p ? nombre(p) : 'Todos')
  opciones('horizonte', [...new Set([max(datos,'intento'), 20, 10, 5])].filter(h => h <= max(datos,'intento')), h => 'Hasta ' + h)
  opciones('medida', Object.keys(medidas), k => medidas[k])

  function trazar(grupos, horizonte) {
    const k = id('medida').value
    const series = grupos.map(grupo => {
      const perfil = grupo[0][0].perfil
      const lista = grupo.map(g => {
        let total = 0
        return g.map(f => acumulados.has(k) ? (total += Number(f[k])) : f[k])
      })
      const puntos = Array.from({length:Math.max(...lista.map(s => s.length))}, (_,j) => {
        const contribuyen = lista.filter(s => s.length > j)
        return { t:j+1, valor:media(contribuyen,j), muestra:contribuyen.length }
      })
      return { perfil, puntos }
    })
    const tope = Math.max(4, Math.ceil(Math.max(...series.map(s => max(s.puntos,'valor'))) / 4) * 4)
    const x = t => 78 + (t - 1) * 900 / Math.max(1, horizonte - 1)
    const y = v => 210 - 187 * v / tope
    const svg = ['<title>' + medidas[k] + ' por intento</title>']
    for (let j = 0; j <= 4; j++) {
      const v = tope * j / 4
      svg.push('<path d="M75 ' + y(v) + ' h925" stroke="#304254"/><text x="64" y="' + (y(v)+4) +
        '" style="text-anchor:end">' + n(v) + '</text>')
    }
    for (let t = 1; t <= horizonte; t++) {
      if (t % 5 === 0) svg.push('<path d="M' + x(t) + ' 22 v188" stroke="#647884" stroke-dasharray="4 5"/>')
      svg.push('<text x="' + x(t) + '" y="234">' + t + '</text>')
    }
    for (const {perfil, puntos} of series) {
      const tono = color(perfil)
      svg.push('<polyline fill="none" stroke="' + tono + '" stroke-width="2.5" points="' +
        puntos.map(p => x(p.t) + ',' + y(p.valor)).join(' ') + '"/>')
      for (const p of puntos) svg.push('<circle cx="' + x(p.t) + '" cy="' + y(p.valor) + '" r="4" fill="' + tono + '"><title>' +
        nombre(perfil) + ' · intento ' + p.t + ' · ' + n(p.valor) + ' · n=' + p.muestra + '</title></circle>')
    }
    id('curvas').innerHTML = svg.join('')
    id('claves').innerHTML = series.map(s => '<button>' + marca(s.perfil) + '</button>').join('')
    for (const [j, b] of [...id('claves').children].entries()) {
      b.onclick = () => {
        id('perfil').value = series.length === 1 ? '' : series[j].perfil
        actualizar(true)
      }
    }
    tabla('puntos', ['Perfil', ...Array.from({length:horizonte}, (_,i) => i+1)],
      series.map(s => [marca(s.perfil), ...Array.from({length:horizonte}, (_,i) => {
        const p = s.puntos[i]
        return p ? n(p.valor) + ' <small>×' + p.muestra + '</small>' : '—'
      })]))
  }

  function actualizar(revisarSemilla = false) {
    const candidatas = cuentas.filter(g => !id('perfil').value || g[0].perfil === id('perfil').value)
    if (revisarSemilla) {
      const previa = id('semilla').value
      const semillas = [...new Set(candidatas.map(g => g[0].semilla))].sort((a,b) => a - b)
      opciones('semilla', ['', ...semillas], s => s === '' ? 'Todas' : texto(s))
      if (semillas.some(s => String(s) === previa)) id('semilla').value = previa
    }
    const horizonte = Number(id('horizonte').value)
    const muestra = candidatas.filter(g => !id('semilla').value || g[0].semilla === Number(id('semilla').value))
      .map(g => g.slice(0,horizonte))
    const filas = muestra.flat()
    const grupos = agrupar(muestra, g => g[0].perfil)
    const cierres = muestra.map(g => g.at(-1))
    id('datos').innerHTML = [
      ['Cuentas', muestra.length, filas.length + ' expediciones'],
      ['Victorias finales', suma(filas,'victoria') + ' / ' + filas.length, muestra.filter(g => g.some(f => f.victoria)).length + ' cuentas con victoria'],
      ['Herramientas', n(media(cierres,'componentes')), 'Disponibles por cuenta'],
      ['Veteranía', n(media(cierres,'meritos')), 'Disponible por cuenta']
    ].map(([k,v,sub]) => '<div>' + k + '<b>' + v + '</b><small>' + sub + '</small></div>').join('')
    trazar(grupos, horizonte)
    const hito = (lista, condicion) => {
      const primeras = lista.map(g => g.find(condicion)).filter(Boolean)
      return primeras.length ? n(media(primeras,'intento')) + ' <small>(' + primeras.length + '/' + lista.length + ')</small>' : '—'
    }
    tabla('desbloqueos',['Perfil','Primera victoria','6 clases','6 obras','43 tecnologías','Herram. al cierre','Sin gastar al final'],
      grupos.map(lista => {
        const fin = lista.map(g => g.at(-1))
        return [marca(fin[0].perfil), hito(lista,f => f.victoria), hito(lista,f => f.clases >= 6),
          hito(lista,f => f.obras >= 6), hito(lista,f => f.tecnologias >= 43), n(media(fin,'componentes')),
          fin.filter(f => f.gana_componentes > 0 && !f.gasto_componentes).length + ' / ' + fin.length]
      }))
    const cortes = [...new Set([1,5,10,20,horizonte])].filter(t => t <= horizonte).sort((a,b) => a-b)
    const hitos = [], recursos = [], combate = []
    for (const grupo of grupos) {
      const perfil = marca(grupo[0][0].perfil)
      for (const t of cortes) {
        const completas = grupo.filter(g => g.length >= t)
        if (!completas.length) continue
        const finales = completas.map(g => g[t-1])
        const jugadas = completas.flatMap(g => g.slice(0,t))
        const cierre = k => n(media(finales,k))
        const acumulado = k => n(suma(jugadas,k) / completas.length)
        const cabecera = [perfil,t,completas.length]
        hitos.push([...cabecera, suma(jugadas,'victoria') + ' / ' + jugadas.length, cierre('zona'),
          ...['componentes','meritos','clases','tecnologias','obras','veterania'].map(cierre)])
        recursos.push([...cabecera,...['gana_componentes','gasto_componentes','gana_meritos','gasto_meritos','ingresos','gasto',
          'gasto_reclutas','gasto_equipo','gasto_mando','gasto_ordenes'].map(acumulado)])
        const frente = suma(jugadas,'bajas_frente')
        const minutos = suma(jugadas,'duracion_s') / 60
        combate.push([...cabecera,...['golpes','caidos','decisiones','ordenes','hueco_s'].map(k => n(media(jugadas,k))),
          frente ? n(100 * suma(jugadas,'bajas_mando') / frente) + ' %' : '—',
          minutos ? n(suma(jugadas,'gana_componentes') / minutos) : '—', n(minutos / completas.length)])
      }
    }
    tabla('hitos',['Perfil','Hasta','Cuentas','Victorias','Zona al cierre','Herramientas','Veteranía','Clases','Tecnologías','Obras','Niveles'],hitos)
    tabla('recursos',['Perfil','Hasta','Cuentas','Herram. ganadas','Usadas','Veteranía ganada','Usada','Oro ganado','Oro gastado','Reclutas','Equipo','Mando','Órdenes'],recursos)
    tabla('combate',['Perfil','Hasta','Cuentas','Golpes','Caídos','Decisiones','Órdenes','Pausa máx. (s)','Cuota mando','Herram./min','Min por cuenta'],combate)
    tabla('detalle',['Perfil','Semilla','Intento','Resultado','Zona','Oro al cierre','Herramientas','Veteranía','Clases','Tecnologías','Obras','Niveles','Caídos','Golpes','Órdenes','Pausa (s)'],
      filas.map(f => [marca(f.perfil), f.semilla, f.intento, f.victoria ? '<em>Victoria</em>' : '<strong>Derrota</strong>',
        ...['zona','monedas','componentes','meritos','clases','tecnologias','obras','veterania','caidos','golpes','ordenes','hueco_s'].map(k => n(f[k]))]))
  }
  id('perfil').onchange = () => actualizar(true)
  for (const k of ['semilla','horizonte','medida']) id(k).onchange = () => actualizar()
  actualizar(true)
}

module.exports = function largoInforme(datos, real = false) {
  if (!Array.isArray(datos) || !datos.length) throw Error('Se requieren expediciones')
  const cuentas = new Map()
  const campos = ('duracion_s hueco_s decisiones ordenes gasto_ordenes caidos golpes bajas_mando bajas_frente monedas componentes meritos ingresos gasto ' +
    'gana_componentes gana_meritos gasto_componentes gasto_meritos gasto_reclutas gasto_equipo gasto_mando tecnologias clases obras veterania').split(' ')
  for (const [j,f] of datos.entries()) {
    if (!f || typeof f.perfil !== 'string' || !f.perfil || !Number.isSafeInteger(f.semilla) || !Number.isSafeInteger(f.intento) ||
        f.intento < 1 || !Number.isInteger(f.zona) || f.zona < 1 || f.zona > 12 || typeof f.victoria !== 'boolean' || (f.victoria && f.zona !== 12))
      throw Error('Revisar expedición ' + (j+1))
    for (const k of campos) if (!Number.isFinite(f[k]) || f[k] < 0) throw Error('Revisar ' + k + ' en expedición ' + (j+1))
    const clave = JSON.stringify([f.perfil,f.semilla])
    if (!cuentas.has(clave)) cuentas.set(clave,new Set())
    const intentos = cuentas.get(clave)
    if (intentos.has(f.intento)) throw Error('Intento repetido en ' + clave)
    intentos.add(f.intento)
  }
  for (const [k,v] of cuentas) if (Math.max(...v) !== v.size) throw Error('Faltan expediciones en ' + k)
  const json = JSON.stringify(datos).replaceAll('<','\\u003c')
  const modo = real ? 'Simulación completa Godot V2.1 + Cobertura' : 'Modelo acelerado de economía'
  const descripcion = real
    ? 'Testigo se queda con el recluta inicial. Aprendiz prima las habilidades. Guiado acepta el aviso de refuerzo. Cobertura juega como Guiado y paga 20 de oro para interceptar el primer golpe a un defensor expuesto en cada duelo si puede pagarlo.'
    : 'Reserva dedica el mismo presupuesto al mando que Especialista sin intervenir. Especialista tiene un 70 % de probabilidad de reducir la presión cuando hay inversión de mando. Órdenes reparte encargos de 20 de oro en las pausas. Golpes, bajas y ritmo son estimaciones.'
  return `<!doctype html>
<html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'">
<title>Zona Cero · ${modo}</title>
<style>
:root{color-scheme:dark;--oro:#ffc269;--luz:#80e7cf;--gris:#b5c5d5;--linea:#2d4153;--fondo:#0b141d;--panel:#11202d}
*{box-sizing:border-box}html{background:var(--fondo);color:#f3f5ef;font:15px/1.5 "Segoe UI",sans-serif}body{margin:auto;width:min(94%,1420px);padding-bottom:32px}
header,.barra,nav,#claves{display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap}
header{padding:18px 0;border-bottom:1px solid var(--linea);margin-bottom:20px}
header b,label,footer{font:bold 12px/1.4 Consolas,monospace;text-transform:uppercase;letter-spacing:1px;color:var(--oro)}
header b{font-size:19px;color:#fff}header span,summary,li::marker{color:var(--oro)}
nav a{font-weight:600;color:var(--gris);text-decoration:none;padding:3px}a:hover,summary:hover,em{color:var(--luz)}
h1,h2,p{margin:0}h1{font-size:clamp(26px,3.8vw,47px);letter-spacing:-.04em}h2{font-size:20px}
p,small,footer{color:var(--gris)}p{margin:6px 0 12px}.barra{margin:14px 0;align-items:end}.filtros{display:flex;gap:12px;flex-wrap:wrap;max-width:100%}
label{color:var(--gris);max-width:100%}select{display:block;width:100%;margin-top:4px;padding:7px 24px 7px 10px;font:14px "Segoe UI",sans-serif;color:white;background:var(--panel);border:1px solid #485d70;border-radius:4px;cursor:pointer}
:focus-visible{outline:2px solid var(--oro);outline-offset:2px}
#datos{display:grid;grid-template-columns:repeat(4,1fr);gap:10px}#datos div,section,details{background:var(--panel);border:1px solid var(--linea);border-radius:7px}
#datos div{padding:12px 16px;color:var(--gris);font-size:14px}#datos b{display:block;font:700 clamp(20px,2.1vw,30px)/1.35 Consolas,monospace;color:#fff}
#datos div:first-child b{color:var(--luz)}#datos div:nth-child(n+3) b{color:var(--oro)}
section,details{margin-top:14px;padding:15px 18px}section .barra{margin-top:0;align-items:center}section details{padding:0;border:none}
summary{cursor:pointer;font-weight:600}.scroll{max-height:65vh;overflow:auto;scrollbar-color:#50687e #0c151f;margin-top:12px}
svg{display:block;width:100%;height:auto;min-width:685px}svg text{font:13px Consolas,monospace;fill:var(--gris);text-anchor:middle}circle:hover{stroke:white;stroke-width:3}
#claves{justify-content:center;margin:10px 0 4px;gap:4px}
button{padding:5px 8px;cursor:pointer;background:transparent;border:1px solid transparent;color:inherit;font:inherit;border-radius:4px}
button:hover{background:#233648;border-color:var(--oro)}i{display:inline-block;width:10px;height:10px;margin-right:8px;border-radius:2px}
table{width:100%;border-spacing:0;font:14px/1.45 Consolas,monospace;white-space:nowrap;font-variant-numeric:tabular-nums}
th,td{text-align:right;border-bottom:1px solid var(--linea);padding:9px}th{font-family:"Segoe UI",sans-serif;font-weight:600}
th:first-child{text-align:left;position:sticky;left:0;background:var(--panel)}
thead th,thead th:first-child{position:sticky;top:0;background:#192e3e;color:var(--gris);z-index:1}
thead th:first-child{z-index:2}tbody tr:hover>*{background:#1b3444}em,strong{font-style:normal;font-weight:600}strong{color:#ff998b}
footer{border-top:1px solid var(--linea);padding-top:14px;margin-top:24px}
@media(max-width:850px){section,details{padding:12px}#datos{grid-template-columns:1fr 1fr}#datos div{padding:10px}th,td{padding:7px}body{width:96%}}
</style></head>
<body>
<header><b>Zona <span>Cero</span> &nbsp; / &nbsp; F01</b><nav><a href="./equilibrio.html">Laboratorio</a><a href="./largo.html">Proyección</a><a href="./controles.html">Controles Godot</a></nav></header>
<main>
<h1>Progresión entre expediciones</h1>
<p><b style="color:var(--oro)">${modo}.</b> ${descripcion}</p>
<p>Oro equivale a monedas de expedición, herramientas a componentes y veteranía disponible a méritos. Los niveles comprados se muestran aparte. Cada intento empieza con 30 de oro, excluidos de los ingresos. Al perder se liquida el saldo.</p>
${real ? '<p><b>Incidencia del Aprendiz.</b> El tercer intento suma una herramienta y dos méritos por sincronización al volver con la Exploradora descubierta. Se incluyen en los ingresos aunque El Pinar siga sin superar.</p>' : '<p>Escenario hipotético basado en el botín y los tiempos de Reclutar V2. La dificultad, la protección y los intervalos entre órdenes se han supuesto para explorar alternativas. Las victorias y las bajas de este panel requieren validación en combate completo.</p>'}
<div class="barra"><h2>Historial de cuentas</h2><div class="filtros">
<label>Perfil<select id="perfil"></select></label><label>Semilla base<select id="semilla"></select></label>
<label>Expediciones por cuenta<select id="horizonte"></select></label></div></div>
<div id="datos" aria-live="polite"></div>
<section><div class="barra"><h2>Evolución por intento</h2><label>Indicador<select id="medida"></select></label></div>
<div class="scroll" tabindex="0"><svg id="curvas" viewBox="0 0 1020 246" role="img"></svg></div>
<div id="claves"></div>
<p>Cada punto promedia las cuentas del perfil que jugaron ese intento. Elige un nombre para aislar su curva y repite para volver a verlas todas.</p>
<details><summary>Valores medios y número de cuentas</summary><div class="scroll" tabindex="0"><table id="puntos" aria-label="Valores por expedición"></table></div></details></section>
<section id="progreso"><h2>¿Cuándo se agotan las mejoras?</h2>
<p>Intento medio en que se consigue cada hito, entre las cuentas que lo han logrado. Entre paréntesis figura la cobertura. La última columna cuenta los casos en que se ganaron herramientas sin gastar ninguna en la última expedición seleccionada.</p>
<div class="scroll" tabindex="0"><table id="desbloqueos" aria-label="Primera victoria y progreso permanente"></table></div></section>
<section><h2>Avance de la base</h2>
<p>Victorias acumuladas sobre expediciones jugadas. Las demás cifras son medias al cierre del intento indicado. Solo cuentan las cuentas que lo han alcanzado.</p>
<div class="scroll" tabindex="0"><table id="hitos" aria-label="Progreso en cada hito"></table></div></section>
<section id="economia"><h2>Recursos acumulados por cuenta</h2>
<p>Ingresos y gastos desde el inicio hasta cada corte, promediados por cuenta. Las cuatro últimas columnas detallan partidas del gasto en oro.</p>
<div class="scroll" tabindex="0"><table id="recursos" aria-label="Ingresos y gastos acumulados"></table></div></section>
<section id="presion"><h2>Ritmo y presión</h2>
<p>Golpes, bajas propias, decisiones, órdenes y pausa máxima se promedian por expedición. ${real
    ? 'La intercepción de Cobertura es defensiva y no concede bajas. El reloj excluye menús y tiempo de lectura.'
    : 'La cuota de mando en el frente cercano procede de los supuestos del modelo. Los minutos corresponden al combate estimado.'}</p>
<div class="scroll" tabindex="0"><table id="combate" aria-label="Ritmo estimado de combate"></table></div></section>
<details><summary>Detalle de expediciones</summary>
<p>Una cuenta reúne el mismo perfil y la misma semilla base. El oro refleja el saldo al cierre, incluida la retirada del saldo al perder. Los niveles indican la inversión permanente en Veteranía.</p>
<div class="scroll" tabindex="0"><table id="detalle" aria-label="Datos individuales"></table></div></details>
</main><footer>Zona Cero · Laboratorio de equilibrio · ${modo}</footer>
<script id="resultados" type="application/json">${json}</script>
<script>(${panel.toString()})()</script></body></html>`
}
