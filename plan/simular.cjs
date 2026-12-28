'use strict'
// node plan/simular.cjs [--semillas=19026,20261,7741] [--intentos=2] [--tareas=4]
// node plan/simular.cjs --perfiles=aprendiz,refuerzo --referencia=plan/equilibrio.html
// También se puede llamar solo a pruebas/f01_campana.gd o pruebas/f01_apoyo.gd.
const fs = require('node:fs')
const path = require('node:path')
const { spawn } = require('node:child_process')
const assert = require('node:assert/strict')
const raiz = path.dirname(__dirname)
const motor = process.env.GODOT || path.join(raiz, 'motor/Godot_v4.8-stable_win64_console.exe')

function ejecutar(programa, args) {
  return new Promise((ok, fallo) => {
    const proc = spawn(programa, args, { cwd: raiz, windowsHide: true, stdio: ['ignore', 'inherit', 'pipe'] })
    let errores = ''
    proc.stderr.on('data', chunk => { errores += chunk; process.stderr.write(chunk) })
    proc.on('error', fallo)
    proc.on('close', codigo => {
      if (codigo || codigo === null || /(?:SCRIPT )?ERROR:/.test(errores)) {
        fallo(Error('Falló ' + args.join(' ') + ' (código ' + codigo + ')'))
      } else ok()
    })
  })
}

function validar(datos, semillas, intentos, campana) {
  const grupos = new Map()
  for (const f of datos.filas) {
    const k = [f.perfil, f.semilla, campana ? f.intento : 1].join('/')
    if (!grupos.has(k)) grupos.set(k, [])
    grupos.get(k).push(f)
  }
  assert.ok(Object.keys(datos.perfiles).length > 0)
  for (const perfil of Object.keys(datos.perfiles)) {
    for (const semilla of semillas) {
      for (let i = 1; i <= intentos; i++) {
        const k = [perfil, semilla, i].join('/')
        const serie = grupos.get(k)
        assert.ok(serie, 'Falta ' + k)
        grupos.delete(k)
        if (!campana) {
          assert.equal(serie.length, 1)
          assert.equal(serie[0].apoyo + serie[0].peloton, serie[0].bajas, k)
          continue
        }
        for (const [j, f] of serie.entries()) {
          assert.equal(f.zona, j + 1, k)
          assert.equal(f.semilla_efectiva, semilla + i - 1, k)
          assert.equal(f.formacion, f.vivos + f.caidos, k)
          assert.equal(f.gasto, f.gasto_equipo + f.gasto_reclutas + f.gasto_reparar + (f.gasto_mando ?? 0), k)
          assert.equal(f.entrada + f.ingresos, f.gasto + f.perdidas + f.monedas, k)
          assert.ok(f.hueco_s <= f.duracion_s && f.duracion_s > 0, k)
          if (j) {
            assert.equal(serie[j - 1].monedas, f.entrada, k)
            assert.ok(serie[j - 1].victoria, k)
          }
        }
        const fin = serie.at(-1)
        assert.ok(!fin.victoria || (fin.zona === 12 && fin.vivos > 0 && fin.bajas === 24000000), k)
      }
    }
  }
  assert.equal(grupos.size, 0, 'Hay combinaciones fuera de la matriz')
}

async function principal() {
  const config = { semillas: '19026,20261,7741', intentos: '2', tareas: '4', datos: '', salida: '', referencia: '', perfiles: '' }
  const reunir = process.argv.includes('--reunir')
  for (const arg of process.argv.slice(2)) {
    if (arg === '--reunir') continue
    const m = arg.match(/^--([a-z]+)=(.+)$/)
    if (!m || !Object.hasOwn(config, m[1])) throw Error('Opción desconocida ' + arg)
    config[m[1]] = m[2]
  }
  const semillas = config.semillas.split(',').map(Number)
  const intentos = Number(config.intentos)
  const tareas = Number(config.tareas)
  assert.ok(semillas.every(s => Number.isSafeInteger(s) && s > 0 && s < 2147483600) && new Set(semillas).size === semillas.length, 'Semillas inválidas o duplicadas')
  assert.ok(Number.isInteger(intentos) && intentos >= 1 && intentos <= 20, 'De 1 a 20 expediciones')
  assert.ok(Number.isInteger(tareas) && tareas >= 1 && tareas <= 10, 'De 1 a 10 procesos')
  const parcial = Boolean(config.perfiles) || semillas.join(',') !== '19026,20261,7741' || intentos !== 2
  const dir = path.resolve(raiz, config.datos || (parcial ? 'capturas/f01-parcial' : 'capturas/f01'))
  const salida = path.resolve(raiz, config.salida || (parcial ? path.join(dir,'informe.html') : 'plan/equilibrio.html'))
  assert.equal(path.extname(salida), '.html')
  const actuales = ['testigo', 'aprendiz', 'refuerzo', 'reclutar', 'tranquilo', 'voluntarios', 'fortificar', 'perforante', 'napalm', 'logistica']
  const mando = ['ocasional', 'activo', 'especialista']
  const todos = [...actuales, ...mando]
  const elegidos = config.perfiles ? config.perfiles.split(',') : todos
  assert.ok(elegidos.every(id => todos.includes(id)) && new Set(elegidos).size === elegidos.length, 'Perfil desconocido o duplicado')
  const experimentales = todos.filter(id => elegidos.includes(id) || (id === 'reclutar' && mando.some(m => elegidos.includes(m))))
  const perfiles = actuales.filter(id => experimentales.includes(id))
  const archivo = id => path.join(dir, id + '.json')
  const leer = id => JSON.parse(fs.readFileSync(archivo(id), 'utf8'))
  const guardar = (id, datos) => fs.writeFileSync(archivo(id), JSON.stringify(datos) + '\n')
  fs.mkdirSync(dir, { recursive: true })
  // Solo por petición explícita, con producción sin cambios. Nunca se importan
  // los resultados experimentales de una versión anterior.
  if (config.referencia) {
    const pagina = fs.readFileSync(path.resolve(raiz, config.referencia), 'utf8')
    const bloque = pagina.match(/<script id="resultados" type="application\/json">([\s\S]*?)<\/script>/)
    if (!bloque) throw Error('Referencia sin resultados del laboratorio')
    const [referencia, apoyo] = JSON.parse(bloque[1])
    referencia.filas = referencia.filas.filter(f => semillas.includes(f.semilla) && f.intento <= intentos)
    apoyo.filas = apoyo.filas.filter(f => semillas.includes(f.semilla))
    apoyo.semillas = semillas
    validar(referencia, semillas, intentos, true)
    validar(apoyo, semillas, 1, false)
    for (const id of perfiles) {
      assert.ok(referencia.perfiles[id], 'Falta ' + id)
      guardar('serie-' + id, { perfiles: { [id]: referencia.perfiles[id] }, filas: referencia.filas.filter(f => f.perfil === id) })
    }
    guardar('apoyo', apoyo)
  }
  if (!reunir) {
    const cola = config.referencia ? [] : ['apoyo', ...perfiles.slice().reverse()].map(perfil => ({ perfil }))
    for (const semilla of semillas) {
      for (const perfil of experimentales.slice().reverse()) cola.push({ perfil, semilla })
    }
    async function simular() {
      while (cola.length) {
        const { perfil, semilla } = cola.shift()
        const apoyo = perfil === 'apoyo'
        const id = semilla ? 'v2-' + semilla + '-' + perfil : apoyo ? perfil : 'serie-' + perfil
        await ejecutar(motor, ['--headless', '--path', 'juego', '--log-file', path.join(dir, id + '.log'),
          '--script', '../pruebas/f01_' + (apoyo ? 'apoyo' : 'campana') + '.gd', '--',
          '--salida=' + archivo(id), '--semillas=' + (semilla || semillas.join(',')),
          ...(semilla ? ['--economia=v2'] : []),
          ...(apoyo ? [] : ['--perfiles=' + perfil, '--intentos=' + intentos])])
      }
    }
    await Promise.all(Array.from({ length: tareas }, simular))
  }
  const campana = { perfiles: {}, filas: [] }
  for (const id of perfiles) {
    const serie = leer('serie-' + id)
    assert.deepEqual(Object.keys(serie.perfiles), [id])
    Object.assign(campana.perfiles, serie.perfiles)
    campana.filas.push(...serie.filas)
  }
  const apoyo = leer('apoyo')
  const v2 = { perfiles: {}, filas: [] }
  for (const id of experimentales) {
    for (const semilla of semillas) {
      const serie = leer('v2-' + semilla + '-' + id)
      assert.deepEqual(Object.keys(serie.perfiles), [id])
      validar(serie, [semilla], intentos, true)
      Object.assign(v2.perfiles, serie.perfiles)
      v2.filas.push(...serie.filas)
    }
  }
  validar(campana, semillas, intentos, true)
  validar(apoyo, semillas, 1, false)
  validar(v2, semillas, intentos, true)
  guardar('campana', campana)
  guardar('v2', v2)
  await ejecutar(process.execPath, [path.join(__dirname, 'laboratorio.cjs'), archivo('campana'), archivo('apoyo'), salida, archivo('v2')])
  console.log('Expediciones por versión ·', perfiles.length * semillas.length * intentos, 'actuales ·',
    experimentales.length * semillas.length * intentos, 'V2 ·', campana.filas.length + v2.filas.length, 'zonas ·', apoyo.filas.length, 'asedios')
}

principal().catch(e => { console.error(e.message); process.exitCode = 1 })
