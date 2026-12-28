'use strict'
const fs = require('node:fs')
const path = require('node:path')
const assert = require('node:assert/strict')
const {execFile} = require('node:child_process')
const ejecutarGodot = require('node:util').promisify(execFile)
const informe = require('./largo-informe.cjs')
const dir = path.resolve(__dirname,'../capturas/v22')
process.chdir(path.resolve(__dirname,'..'))
fs.mkdirSync(dir,{recursive:true})
const archivo = id => path.join(dir,id+'.json')
const leer = id => JSON.parse(fs.readFileSync(archivo(id),'utf8'))
const semillas = [19026,20261,7741]
const referencia = JSON.parse(fs.readFileSync('plan/equilibrio.html','utf8').match(/<script id="resultados" type="application\/json">([\s\S]*?)<\/script>/)[1])[2]
const base = {}
for(const semilla of semillas){
  const zonas = referencia.filas.filter(f=>f.perfil==='reclutar' && f.intento===1 && f.semilla===semilla)
  assert.equal(zonas.length,12)
  let total=0
  for(const z of zonas) z.acumulado=total+=z.gasto_reclutas+z.gasto_equipo
  base[semilla]=zonas
}
fs.writeFileSync(archivo('base'),JSON.stringify(base))
async function ejecutar(id,perfiles,series=semillas){
  const log = path.join(dir,id+'.log')
  const args = perfiles ? ['../pruebas/f01_campana.gd','--','--economia=v22','--semillas='+series.join(','),
    '--perfiles='+perfiles,'--intentos=20','--salida='+archivo(id)] : ['../pruebas/f01_largo.gd','--',archivo('base'),archivo(id)]
  const {stderr}=await ejecutarGodot(process.env.GODOT || './motor/Godot_v4.8-stable_win64_console.exe',
    ['--headless','--path','juego','--log-file',log,'--script',...args],{windowsHide:true})
  assert.doesNotMatch(stderr,/ERROR:/)
  assert.doesNotMatch(fs.readFileSync(log,'utf8'),/ERROR:/)
  console.log('Completado',id)
}
const avanzados=['ritmo','reclutar','especialista','fortificar']
const rapidos=['guiado','aprendiz','testigo','cobertura','parcial','mentor','taller','relevos']
const inicio=[['guiado',rapidos.slice(0,3).join(',')],...rapidos.slice(3).map(p=>[p,p])]
const tareas=inicio.slice()
for(const p of avanzados) for(const s of semillas) tareas.push([p+s,p,[s]])
async function principal(){
  const soloProyeccion=process.argv.includes('--proyeccion')
  const soloInicio=process.argv.includes('--inicio')
  const reunir=process.argv.includes('--reunir')
  assert.ok(process.argv.slice(2).every(arg=>['--reunir','--proyeccion','--inicio'].includes(arg)))
  assert.ok(!(soloInicio && soloProyeccion))
  const seleccion=soloInicio?inicio:tareas
  if(!reunir){
    const cola=soloProyeccion?[]:seleccion.slice()
    if(!soloInicio) cola.push(['proyeccion'])
    await Promise.all(Array.from({length:6},async()=>{
      while(cola.length) await ejecutar(...cola.shift())
    }))
  }
  if(!soloInicio) proyectar()
  if(soloProyeccion) return
  const perfiles=soloInicio?rapidos:[...rapidos,...avanzados]
  const bruto=seleccion.flatMap(([id])=>leer(id).filas)
  publicar(resumir(bruto,perfiles),perfiles,true,soloInicio?path.join(dir,'inicio.html'):'plan/controles.html')
}
function proyectar(){
  const proy=leer('proyeccion')
  for(const f of proy.filter(x=>x.perfil==='excedente')){
    const r=proy.find(x=>x.perfil==='reclutar'&&x.semilla===f.semilla&&x.intento===f.intento)
    for(const k of ['victoria','zona','tecnologias','estrellas','monedas','veterania','caidos','meritos']) assert.equal(f[k],r[k],k)
    assert.equal(r.componentes-f.componentes,24*f.distintivos)
    assert.equal(f.gasto_componentes-r.gasto_componentes,f.gasto_excedente)
  }
  publicar(proy,['reclutar','equipar','fortificar','ordenes','reserva','especialista','excedente'],false)
}
function resumir(bruto,perfiles){
const controles=[]
for(const perfil of perfiles) for(const semilla of semillas){
  let gastoH=0,gastoV=0
  for(let intento=1;intento<=20;intento++){
    const g=bruto.filter(f=>f.perfil===perfil && f.semilla===semilla && f.intento===intento)
    const fin=g.at(-1)
    assert.ok(fin,perfil+semilla+' intento '+intento)
    for(const [j,z] of g.entries()){
      assert.equal(z.semilla_efectiva,semilla+intento-1)
      assert.equal(z.zona,j+1)
      if(j) assert.ok(g[j-1].victoria && g[j-1].monedas===z.entrada)
      assert.equal(z.gasto,z.gasto_mando+z.gasto_equipo+z.gasto_reparar+z.gasto_reclutas+(z.gasto_ordenes||0))
    }
    if(fin.victoria) assert.ok(fin.zona===12 && fin.bajas===24000000 && fin.vivos>0)
    const f={perfil,semilla,intento,zona:fin.zona,victoria:fin.victoria,
      hueco_s:Math.max(...g.map(x=>x.hueco_s)),veterania:fin.veterania,entrada:g[0].entrada}
    f.caidos_aldeas=g.slice(0,3).reduce((s,z)=>s+z.caidos,0)
    f.supera_piedralba=Boolean(g[3]?.victoria)
    f.oro_piedralba=g[3]?.entrada??null
    f.puestos_piedralba=g[3]?.formacion??null
    f.equipo_piedralba=g[3]?.gasto_equipo??null
    f.acciones_piedralba=g[3]?.decisiones??null
    f.bajas_piedralba=g[3]?.bajas_frente??null
    for(const k of ['componentes','meritos','monedas','clases','tecnologias','obras']) f[k]=fin[k]
    for(const k of 'ingresos gasto perdidas gana_componentes gana_meritos duracion_s decisiones ordenes gasto_ordenes caidos golpes bajas_mando bajas_frente gasto_reclutas gasto_equipo gasto_mando'.split(' '))
      f[k]=g.reduce((s,x)=>s+(x[k]??0),0)
    f.gasto_componentes=fin.total_h-f.componentes-gastoH
    f.gasto_meritos=fin.total_v-f.meritos-gastoV
    gastoH+=f.gasto_componentes
    gastoV+=f.gasto_meritos
    controles.push(f)
  }
}
return controles
}
function publicar(datos,perfiles,real,salida='plan/largo.html'){
  assert.equal(datos.length,perfiles.length*60)
  for(const p of perfiles) for(const semilla of semillas){
    const g=datos.filter(f=>f.perfil===p && f.semilla===semilla)
    assert.equal(g.length,20)
    let h=0,v=0
    for(const [j,f] of g.entries()){
      assert.equal(f.intento,j+1)
      assert.equal((f.entrada??30)+f.ingresos,f.gasto+f.perdidas+f.monedas)
      assert.equal(h+f.gana_componentes-f.gasto_componentes,f.componentes)
      assert.equal(v+f.gana_meritos-f.gasto_meritos,f.meritos)
      assert.ok(Math.min(f.monedas,f.componentes,f.meritos,f.gasto_meritos,f.gasto_componentes)>=0)
      h=f.componentes
      v=f.meritos
    }
  }
  fs.writeFileSync(salida,informe(datos,real))
  console.log(datos.length,real?'expediciones completas':'proyecciones','· saldos verificados')
}
principal().catch(e=>{console.error(e);process.exitCode=1})
