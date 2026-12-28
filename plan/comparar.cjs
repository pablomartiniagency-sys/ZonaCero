'use strict'

// Código compartido por el generador y el informe offline. No depende de Node al abrir el HTML.
function comparar(actual, v2, filas, ui) {
  const { porId, nombre, suma, max, n, zona, agrupar, tabla, opciones, zonas, indicadores } = ui
  const mandos = ['ocasional', 'activo', 'especialista']
  const conMando = perfil => mandos.includes(perfil)
  const clave = (f, perfil = f.perfil) => JSON.stringify([perfil, f.semilla, f.intento, f.semilla_efectiva])
  const par = (a, b) => '<span class="anterior">' + a + '</span> → <span class="nueva">' + b + '</span>'
  const delta = d => (d > 0 ? '+' : '') + n(d)
  const ultimo = g => g[g.length - 1]
  const gana = g => ultimo(g).zona === 12 && ultimo(g).victoria
  const series = grupo => agrupar(grupo, f => clave(f)).map(g => g.sort((a,b) => a.zona - b.zona))
  const indice = fuente => new Map(series(fuente).map(g => [clave(g[0]), g]))
  const base = indice(actual.filas)
  const sinMando = indice(v2.filas.filter(f => f.perfil === 'reclutar'))
  const expediciones = series(filas)
  const elegida = porId('perfil').value
  const soloMando = conMando(elegida)
  const elegibles = expediciones.filter(g => soloMando || !conMando(g[0].perfil))
  function emparejar(grupos, fuente) {
    const pares = []
    for (const b of grupos) {
      const perfil = b[0].perfil
      const a = fuente.get(clave(b[0], conMando(perfil) ? 'reclutar' : perfil))
      if (a) pares.push({a,b,perfil})
    }
    return pares
  }
  const pares = emparejar(elegibles, base)
  const soloVictorias = lista => lista.filter(({a,b}) => gana(a) && gana(b))
  const valor = (lista, lado, calcular) => lista.reduce((total,x) => total + calcular(x[lado]), 0) / lista.length
  const cambio = (lista, calcular) => lista.length ? delta(valor(lista, 'b', calcular) - valor(lista, 'a', calcular)) : '—'
  const doble = (lista, calcular, formato = n) => lista.length
    ? par(formato(valor(lista, 'a', calcular)), formato(valor(lista, 'b', calcular))) : '—'
  const conteo = (lista, lado) => lista.filter(x => gana(x[lado])).length
  const victorias = lista => par(conteo(lista, 'a'), conteo(lista, 'b'))
  const saldo = g => ultimo(g).monedas
  const hueco = g => max(g, 'hueco_s')
  const mejor = g => max(g, 'formacion')
  const ganadas = g => suma(g, 'victoria')
  const tiempo = g => suma(g, 'duracion_s')
  const ambas = soloVictorias(pares)
  porId('descripcionPar').innerHTML = '<b>' + pares.length + ' pares</b> · ' + (soloMando
    ? 'Reclutar actual frente a ' + nombre(elegida) + ' en V2. Cambian las reglas y la intervención. Abajo puedes aislar el mando dentro de V2.'
    : 'Mismo perfil, semillas e intento. Las variantes de mando se comparan por separado.') +
    (elegibles.length > pares.length ? ' Hay ' + (elegibles.length - pares.length) + ' expediciones V2 sin referencia compatible.' : '')
  porId('cuerpoPar').hidden = !pares.length
  if (pares.length) {
    porId('balance').innerHTML = [
      ['Victorias finales', victorias(pares), 'De ' + pares.length + ' expediciones por versión'],
      ['Mayor formación', doble(pares, mejor), 'Media de puestos máximos'],
      ['Pausa más larga (s)', doble(pares, hueco), 'Media de máximos sin decidir'],
      ['Saldo al ganar', doble(ambas, saldo), ambas.length + ' victorias en ambas versiones']
    ].map(([k,v,sub]) => '<div>' + k + '<b>' + v + '</b><small>' + sub + '</small></div>').join('')
    const filasTabla = agrupar(pares, x => x.perfil)
    tabla('cambios', ['Perfil', 'Pares', 'Victorias', 'Zonas superadas', 'Máx. puestos', 'Pausa Δ (s)', 'Combate Δ (s)', 'Gasto Δ', 'Comp. Δ', 'Méritos Δ', 'Saldo Δ', 'Ganadas en ambas'],
      filasTabla.map(lista => {
        const victoriasDobles = soloVictorias(lista)
        return [nombre(lista[0].perfil), lista.length, victorias(lista), doble(lista, ganadas), doble(lista, mejor),
          cambio(lista, hueco), cambio(lista, tiempo), ...['gasto','gana_componentes','gana_meritos'].map(k => cambio(lista,g => suma(g,k))),
          cambio(victoriasDobles, saldo), victoriasDobles.length]
      }))
    const remontadas = pares.filter(({a,b}) => !gana(a) && gana(b))
    const caidas = pares.filter(({a,b}) => gana(a) && !gana(b))
    const riesgos = [...new Set(caidas.map(x => nombre(x.perfil)))]
    const lectura = []
    if (ambas.length) {
      const resultado = (calcular, unidad = '') => doble(ambas, calcular) + unidad
      const cartera = g => ultimo(g).entrada
      const retraso = g => g.filter(f => f.hueco_s >= 60).length
      const gasto = g => suma(g, 'gasto_reclutas')
      const equipo = g => suma(g, 'gasto_equipo')
      const masCompras = valor(ambas,'b',gasto) > valor(ambas,'a',gasto)
      const menosEspera = valor(ambas,'b',retraso) < valor(ambas,'a',retraso)
      lectura.push('<b>Reclutamiento.</b> ' + resultado(gasto, ' monedas por expedición.') +
        (masCompras ? ' Aumenta la inversión en el ejército.' : ' No aumenta el gasto en reclutas.'))
      lectura.push('<b>Equipo y ramas.</b> ' + resultado(equipo, ' monedas por expedición.') +
        ' Revisa si aún hay presupuesto para especializar al pelotón.')
      lectura.push('<b>Presión sobre el muro.</b> ' + resultado(g => suma(g, 'golpes'), ' golpes antes de los duelos.') +
        ' Defensores caídos, incluidos los duelos · ' + resultado(g => suma(g, 'caidos')) + '.')
      lectura.push('<b>Reserva al entrar en Z12.</b> ' + resultado(cartera, ' monedas.') +
        ' El premio final aún no se ha cobrado.')
      lectura.push('<b>Ritmo.</b> ' + resultado(retraso, ' zonas por expedición con al menos un minuto seguido sin invertir.') +
        (menosEspera ? ' Hay menos zonas con pausas largas.' : ' Conviene revisar cuándo hay opciones de compra.'))
    }
    const caen = pares.filter(({a,b}) => !gana(a) && !gana(b))
    if (caen.length) {
      lectura.push('<b>Derrotas en ambas versiones.</b> ' + doble(caen, ganadas) + ' zonas superadas y ' +
        doble(caen, g => suma(g,'gana_componentes')) + ' componentes ganados de media en ' + caen.length + ' pares.')
    }
    porId('senales').innerHTML = lectura.map(t => '<li>' + t + '</li>').join('')
    porId('diagnostico').innerHTML =
      '<b>Cambio de resultado</b> · ' + remontadas.length + ' derrotas pasan a victoria y ' + caidas.length +
      ' victorias pasan a derrota.' + (riesgos.length ? ' Revisa ' + riesgos.join(', ') + '.' : '') +
      (ambas.length ? ' La inversión y el ritmo se calculan sobre ' + ambas.length + ' victorias comunes.' : ' No hay victorias comunes para comparar el excedente.')
    curva()
  }

  function curva() {
    const medidas = ['formacion','vivos','caidos','entrada','monedas','gasto','gasto_reclutas','gasto_equipo','gasto_reparar',
      'ingresos','gana_componentes','gana_meritos','componentes','meritos','clases','era','golpes','hueco_s','duracion_s','decisiones','duelo_s']
    opciones('medidaPar', medidas, '', k => indicadores[k])
    const medida = porId('medidaPar').value
    const puntos = []
    for (let z = 1; z <= 12; z++) {
      const comunes = pares.filter(({a,b}) => a[z-1] && b[z-1] &&
        (medida !== 'monedas' || (a[z-1].victoria && b[z-1].victoria)))
      if (!comunes.length) continue
      const dato = g => g[z - 1][medida]
      puntos.push({z, a:valor(comunes, 'a', dato), b:valor(comunes, 'b', dato), muestra:comunes.length})
    }
    const tope = Math.max(4, Math.ceil(Math.max(max(puntos,'a'),max(puntos,'b'))/4)*4)
    const x = z => 100 + (z-1)*79
    const y = v => 210 - 166*v/tope
    const svg = ['<title>' + indicadores[medida] + ' · Actual y V2</title>']
    for (const [j,region] of ['ALDEAS','PUEBLOS','CIUDADES','METRÓPOLIS'].entries()) {
      const inicio = x(j*3+1) - 39
      svg.push('<rect x="' + inicio + '" width="236" height="222" fill="' + (j%2 ? '#132434' : '#101e2b') + '"/>',
        '<text x="' + (inicio+118) + '" y="23">' + region + '</text>')
    }
    for (let j=0;j<=4;j++) {
      const v = tope*j/4
      svg.push('<path d="M61 ' + y(v) + 'h948" stroke="#304254"/>',
        '<text x="54" y="' + (y(v)+4) + '" style="text-anchor:end">' + n(v) + '</text>')
    }
    zonas.forEach((_,i) => svg.push('<text x="' + x(i+1) + '" y="239">' + zona(i+1) + '</text>'))
    for (const lado of ['a','b']) {
      const color = lado === 'a' ? '#ffc269' : '#6ae1be'
      const linea = puntos.map((p,i) => (i && p.z === puntos[i-1].z+1 ? 'L' : 'M') + x(p.z) + ' ' + y(p[lado])).join('')
      if (!linea) break
      svg.push('<path fill="none" stroke="' + color + '" stroke-width="3" ' + (lado === 'a' ? 'stroke-dasharray="6 5"' : '') + ' d="' + linea + '"/>')
      for (const p of puntos) svg.push('<circle cx="' + x(p.z) + '" cy="' + y(p[lado]) + '" r="' + (lado === 'a' ? 6 : 4) + '" fill="' + color +
        '"><title>' + zonas[p.z-1] + ' · Actual ' + n(p.a) + ' · V2 ' + n(p.b) + ' · ' + p.muestra + ' pares</title></circle>')
    }
    if (!puntos.length) svg.push('<text x="520" y="115">Sin zonas compatibles</text>')
    porId('curvaPar').innerHTML = svg.join('')
    tabla('porZona', ['Por zona', ...puntos.map(p => zona(p.z))], [
      ['Actual', ...puntos.map(p => n(p.a))], ['V2', ...puntos.map(p => n(p.b))],
      ['Δ', ...puntos.map(p => delta(p.b - p.a))], ['Pares', ...puntos.map(p => p.muestra)]
    ])
  }

  // Los perfiles de mando solo cambian la política de intervención dentro de V2.
  const seleccion = expediciones.filter(g => conMando(g[0].perfil))
  porId('mandoPar').hidden = !seleccion.length
  if (seleccion.length) {
    const ordenes = emparejar(seleccion, sinMando)
    tabla('mandos', ['Perfil', 'Pares', 'Victorias', 'Zonas Δ', 'Coste mando', 'Cuota frente', 'Golpes Δ', 'Caídos Δ', 'Nivel máx.', 'Inversión torreta', 'Suministros', 'Bajas propias', 'Torreta', 'Granadas', 'Minas'],
      agrupar(ordenes, x => x.perfil).map(lista => {
        const compartidas = lista.map(({a,b}) => {
          const limite = Math.min(a.length,b.length)
          return {a:a.slice(0,limite),b:b.slice(0,limite)}
        })
        const total = k => valor(lista,'b',g => suma(g,k))
        return [nombre(lista[0].perfil), lista.length, victorias(lista), cambio(lista,ganadas),
          n(total('gasto_mando')), total('bajas_frente') ? n(100 * total('bajas_mando') / total('bajas_frente')) + ' %' : '—',
          cambio(compartidas,g => suma(g,'golpes')), cambio(compartidas,g => suma(g,'caidos')),
          n(valor(lista,'b',g => max(g,'nivel_torreta'))),
          ...['gasto_torreta','gasto_suministros','bajas_mando','bajas_torreta','bajas_granadas','bajas_minas'].map(k => n(total(k)))]
      }))
    porId('notaMando').innerHTML = (seleccion.length > ordenes.length
      ? 'Falta la referencia Reclutar V2 en ' + (seleccion.length-ordenes.length) + ' expediciones. ' : '') +
      'La cuota mide qué parte de las bajas del frente cercano corresponde al mando y excluye el perímetro. El coste y las bajas causadas son medias de expediciones completas. Golpes al muro y caídos se comparan solo hasta la última zona que jugaron ambos. Las órdenes son programadas.'
    const regiones = ['Aldeas', 'Pueblos', 'Ciudades', 'Metrópolis']
    tabla('mandoRegion', ['Mando', ...regiones, 'Último Bastión'], agrupar(ordenes, x => x.perfil).map(lista => {
      const datos = lista.flatMap(x => x.b)
      const cuota = grupo => {
        const total = suma(grupo, 'bajas_frente')
        return total ? n(100 * suma(grupo, 'bajas_mando') / total) + ' %' : '—'
      }
      return [nombre(lista[0].perfil), ...regiones.map((_, i) => cuota(datos.filter(f => Math.floor((f.zona-1)/3) === i))),
        cuota(datos.filter(f => f.zona === 12))]
    }))
  }
}

module.exports = comparar

comparar.plantilla = `
<div id="parejas">
<div class="barra"><h3><span class="anterior">Actual</span> → <span class="nueva">Economía V2 experimental</span></h3></div>
<p id="descripcionPar"></p>
<div id="cuerpoPar">
<div id="balance" aria-live="polite"></div>
<div class="panel">
<div class="barra"><h3>Progresión en las mismas zonas</h3><label>Indicador<select id="medidaPar"></select></label></div>
<div class="scroll" tabindex="0"><svg id="curvaPar" viewBox="0 0 1018 250" role="img"></svg></div>
<p><span class="anterior">┄ Actual</span> &nbsp; <span class="nueva">━ V2</span> &nbsp; Cada punto compara los pares que llegaron a esa zona. El saldo al cierre solo incluye pares que la superaron en ambas versiones.</p>
<details><summary>Valores por zona y número de pares</summary><div class="scroll" tabindex="0"><table id="porZona" aria-label="Valores emparejados por zona"></table></div></details>
</div>
<div class="panel"><h3>Impacto del cambio de economía</h3>
<p id="diagnostico"></p>
<ul id="senales"></ul>
<div class="scroll" tabindex="0"><table id="cambios" aria-label="Evolución por perfil"></table></div>
<p>Δ indica V2 menos actual. Las victorias son recuentos. El resto son medias por expedición. La pausa es el mayor intervalo sin una decisión de gestión aceptada en combate. El saldo solo compara victorias finales comunes.</p></div>
</div>
<div class="panel" id="mandoPar">
<h3>Mando opcional · solo V2</h3>
<p>La referencia es <span class="anterior">Reclutar sin apoyo</span> → <span class="nueva">perfil con apoyo</span> en V2. Un valor negativo de Δ indica menos golpes al muro o menos defensores perdidos.</p>
<div class="scroll" tabindex="0"><table id="mandos" aria-label="Efecto del mando dentro de V2"></table></div>
<p id="notaMando"></p>
<h3>¿Cuánto aporta el mando al final?</h3>
<div class="scroll" tabindex="0"><table id="mandoRegion" aria-label="Cuota del mando por región"></table></div>
<p>Porcentaje de bajas del frente cercano causadas por la torreta y los explosivos en las zonas jugadas de cada región. Último Bastión forma parte de Metrópolis. Contrasta estas cifras con los golpes al muro y los defensores caídos.</p>
</div>
<p>Selecciona <b>V2 experimental</b> o <b>Economía actual</b> en Vista para explorar cada perfil, sus recursos, el historial de intentos y el detalle por zona.</p>
</div>`
