// Desde la raíz del proyecto. Reutiliza únicamente la referencia V2 del laboratorio.
const fs = require('node:fs')
const cp = require('node:child_process')
const path = require('node:path')
const assert = require('node:assert/strict')
const dir = path.resolve('capturas/f21')
fs.mkdirSync(dir,{recursive:true})
const ref = JSON.parse(fs.readFileSync('plan/equilibrio.html','utf8').match(/<script id="resultados" type="application\/json">([\s\S]*?)<\/script>/)[1])[2]
const grupos = {inicio:'guiado,aprendiz,refuerzo,voluntarios,testigo'}
for(const p of ['fortificar','reclutar','equipar','ocasional','activo','especialista']) grupos[p]=p
let tabla=''
for(const [id,perfiles] of Object.entries(grupos)){
  const archivo=path.join(dir,id+'.json')
  if(!process.argv.includes('--reunir')) cp.execFileSync(process.env.GODOT || './motor/Godot_v4.8-stable_win64_console.exe',
    ['--headless','--path','juego','--log-file',path.join(dir,id+'.log'),'--script','../pruebas/f01_campana.gd','--',
    '--economia=v21','--semillas=19026','--intentos=2','--perfiles='+perfiles,'--salida='+archivo],{stdio:'inherit'})
  const datos=JSON.parse(fs.readFileSync(archivo,'utf8'))
  for(const p of perfiles.split(',')) for(const i of [1,2]){
    const seleccionar=d=>d.filas.filter(f=>f.semilla===19026 && f.perfil===p && f.intento===i)
    const valores=g=>{
      for(const [j,f] of g.entries()){
        assert.equal(f.zona,j+1)
        assert.equal(f.entrada+f.ingresos,f.gasto+f.monedas+f.perdidas)
        assert.equal(f.formacion,f.caidos+f.vivos)
        assert.equal(f.semilla_efectiva,19025+i)
      }
      const fin=g.at(-1)
      assert.ok(!fin.victoria || fin.zona===12 && fin.vivos>0 && fin.bajas===24000000)
      const suma=k=>g.reduce((s,f)=>s+f[k],0)
      return [fin.victoria?'Victoria':'Cae Z'+fin.zona,fin.formacion,suma('caidos'),suma('golpes'),suma('gasto_reclutas'),
        suma('gasto_equipo'),suma('gasto_mando'),(100*suma('bajas_mando')/(suma('bajas_frente')||1)).toFixed(2)+'%',
        suma('gana_componentes'),(60*suma('gana_componentes')/suma('duracion_s')).toFixed(2),Math.round(Math.max(...g.map(f=>f.hueco_s)))+' s']
    }
    const a=seleccionar(ref), antes=a.length?valores(a):[]
    const ahora=valores(seleccionar(datos))
    console.log(p,i,ahora.join(' '))
    tabla+='<tr data-i="'+i+'"><th title="'+datos.perfiles[p]+'">'+p+' · '+i+'</th>'+ahora.map((v,j)=>'<td><small>'+(antes[j]??'—')+'</small>'+v+'</td>').join('')+'</tr>'
  }
}
fs.writeFileSync('plan/economia21.html',`<!doctype html><html lang="es"><meta charset="utf-8"><meta name="viewport" content="width=device-width">
<title>Zona Cero · Economía V2.1</title><style>
body{background:#0b141c;color:#edf5f5;font:16px/1.5 system-ui;margin:3vw}a,small{color:#ffc15c}p{max-width:85ch;color:#bed0de}
div{overflow:auto}table{border-collapse:collapse;width:100%;font-size:14px;font-variant-numeric:tabular-nums}
th,td{padding:9px;text-align:right;border-bottom:1px solid #31495c}th{background:#142430}th:first-child{text-align:left;position:sticky;left:0}
td{color:#78edd2}small{display:block;font-size:13px}tr:hover,select{background:#193448}select{padding:8px;color:white}</style>
<a href="equilibrio.html">← Laboratorio de equilibrio</a><h1>Economía V2.1 · Piloto</h1>
<p>Semilla 19026 · 11 perfiles programados · dos expediciones por cuenta. Cada celda muestra <span style="color:#ffc15c">V2 arriba</span> y <span style="color:#78edd2">V2.1 abajo</span>. El guion identifica perfiles nuevos.</p>
<label>Expedición <select onchange="document.querySelectorAll('[data-i]').forEach(r=>r.hidden=!!this.value&&r.dataset.i!==this.value)"><option value="">Ambas</option><option>1</option><option>2</option></select></label>
<div><table><thead><tr>${['Perfil · intento','Resultado','Puestos finales','Caídos','Golpes al muro','Reclutas 🪙','Equipo 🪙','Mando 🪙','Bajas mando','Componentes','Comp./min','Pausa máxima'].map(x=>'<th>'+x+'</th>').join('')}</tr></thead><tbody>${tabla}</tbody></table></div>
<p>Compara Guiado con Aprendiz y Equipar con Reclutar. El mando se mide sobre las bajas del frente cercano. Los golpes excluyen duelos. La pausa mide tiempo de combate sin decisiones de gestión. Los puestos incluyen los caídos de la última zona.</p></html>`)
