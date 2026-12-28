'use strict'
const fs = require('node:fs')
const path = require('node:path')
const assert = require('node:assert/strict')
const {execFileSync} = require('node:child_process')
const informe = require('./largo-informe.cjs')
const dir = path.resolve(__dirname,'../capturas/largo')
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
function ejecutar(id,perfiles){
  const log = path.join(dir,id+'.log')
  const args = perfiles ? ['../pruebas/f01_campana.gd','--','--economia=v21','--semillas='+semillas.join(','),
    '--perfiles='+perfiles,'--intentos=20','--salida='+archivo(id)] : ['../pruebas/f01_largo.gd','--',archivo('base'),archivo(id)]
  execFileSync(process.env.GODOT || './motor/Godot_v4.8-stable_win64_console.exe',
    ['--headless','--path','juego','--log-file',log,'--script',...args],{stdio:'inherit'})
  assert.doesNotMatch(fs.readFileSync(log,'utf8'),/ERROR:/)
}
if(!process.argv.includes('--reunir')){
  ejecutar('control','guiado,aprendiz,testigo')
  ejecutar('cobertura','cobertura')
  ejecutar('proyeccion')
}
const controles=[]
const bruto=[...leer('control').filas,...leer('cobertura').filas]
for(const perfil of ['aprendiz','guiado','cobertura','testigo']) for(const semilla of semillas){
  let h=0, v=0, clases=1
  for(let intento=1;intento<=20;intento++){
    const g=bruto.filter(f=>f.perfil===perfil && f.semilla===semilla && f.intento===intento)
    const fin=g.at(-1)
    const f={perfil,semilla,intento,zona:fin.zona,victoria:fin.victoria && fin.zona===12,
      hueco_s:Math.max(...g.map(x=>x.hueco_s)),veterania:0,entrada:g[0].entrada}
    for(const k of ['componentes','meritos','monedas','clases','tecnologias','obras']) f[k]=fin[k]
    for(const k of 'ingresos gasto perdidas gana_componentes gana_meritos duracion_s decisiones ordenes gasto_ordenes caidos golpes bajas_mando bajas_frente gasto_reclutas gasto_equipo gasto_mando'.split(' '))
      f[k]=g.reduce((s,x)=>s+(x[k]??0),0)
    // Los cuatro controles solo compran clases (costes sucesivos de 1 a 5).
    f.gasto_componentes=(f.clases*(f.clases-1)-clases*(clases-1))/2
    clases=f.clases
    f.gasto_meritos=0
    // sincronizar_ejercito puede registrar una liberación fuera del parte.
    f.ajuste_h=f.componentes+f.gasto_componentes-h-f.gana_componentes
    f.ajuste_v=f.meritos-v-f.gana_meritos
    if(f.ajuste_h || f.ajuste_v){
      console.log('Revisar hito fuera del parte',perfil,semilla,intento,f.ajuste_h,f.ajuste_v)
      assert.deepEqual([perfil,intento,f.ajuste_h,f.ajuste_v],['aprendiz',3,1,2])
      f.gana_componentes+=f.ajuste_h
      f.gana_meritos+=f.ajuste_v
    }
    h=f.componentes
    v=f.meritos
    controles.push(f)
  }
}
function publicar(datos,perfiles,real){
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
  fs.writeFileSync(real?'plan/controles.html':'plan/largo.html',informe(datos,real))
  console.log(datos.length,real?'expediciones completas':'proyecciones','· saldos verificados')
}
publicar(controles,['aprendiz','guiado','cobertura','testigo'],true)
publicar(leer('proyeccion'),['reclutar','equipar','fortificar','ordenes','reserva','especialista'],false)
