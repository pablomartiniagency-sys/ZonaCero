const fs=require('node:fs'),path=require('node:path')
const {execFileSync}=require('node:child_process')
const cwd=path.resolve(__dirname,'..'),dir=path.join(cwd,'capturas/pinar')
const json=path.join(dir,'v2.json')
fs.mkdirSync(dir,{recursive:true})
if(!process.argv.includes('--reunir')){
 const log=path.join(dir,'lab.log')
 execFileSync(path.join(cwd,'motor/Godot_v4.8-stable_win64_console.exe'),['--headless','--path','juego','--log-file',log,'--script','../pruebas/c20_laboratorio.gd','--',json],{cwd,stdio:'inherit'})
 if(/ERROR:/.test(fs.readFileSync(log,'utf8'))) throw Error('Revisar '+log)
}
const rows=JSON.parse(fs.readFileSync(json,'utf8'))
const perfiles=['testigo','peloton','apoyo','torreta','mixto']
const variantes=rows.filter(f=>f.perfil==='mixto')
for(const semilla of [19026,20261,7741]) for(const demora of [1,6,12])
 for(const punteria of ['alta','media','baja']) for(const dinamica of [true,false]){
  const a=variantes.filter(f=>f.semilla===semilla&&f.demora===demora&&f.punteria===punteria&&f.dinamica===dinamica)
  if(a.length!==1)throw Error('Falta una defensa emparejada')
 }
if(rows.length!==66) throw Error('Muestra incompleta')
for(const semilla of [19026,20261,7741]) for(const perfil of perfiles){
 const f=rows.find(x=>x.semilla===semilla && x.perfil===perfil && x.demora===1 && x.punteria==="alta" && x.dinamica)
 if(!f || f.armas.reduce((a,b)=>a+b,f.peloton)!==f.bajas || f.victoria!==(f.vivos>0 && f.bajas===181)) throw Error(perfil+' '+semilla)
}
fs.writeFileSync(path.join(__dirname,'pinar.html'),`<!doctype html>
<html lang="es"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>El Pinar · Laboratorio C20</title>
<style>
*{box-sizing:border-box}body{background:#0b171c;color:#f8efd9;font:16px/1.5 system-ui;margin:auto;max-width:1220px;padding:4vw 3vw}a,b,h2{color:#7fe4b0}header{display:flex;flex-wrap:wrap;justify-content:space-between;gap:12px}h1{font-size:clamp(34px,6vw,72px);line-height:1;margin:38px 0 16px}p{color:#c6d6d8;max-width:82ch}select{font:inherit;padding:8px;color:#ffcc73;background:#152a31}section{overflow:auto;margin:20px 0}table{width:100%;border-collapse:collapse;text-align:right;font-variant-numeric:tabular-nums}th,td{padding:12px;border-bottom:1px solid #33515b;white-space:nowrap}th{color:#ffcc73}td:first-child,th:first-child{text-align:left}tr:hover{background:#172d32}div{display:flex;height:7px;background:#21353b;margin-top:8px}article{padding:12px 24px;background:#14272e;border-left:3px solid #7fe4b0}small{color:#b4c6ce}strong{color:#ffc86b}
</style>
<header><b>ZONA CERO　/　C20</b><a href="progresion.html">C20.3 · Dos zonas</a><a href="equilibrio.html">Laboratorio de campaña</a><a href="../Plan.html">Tablero</a></header>
<h1>El Pinar · Campo abierto</h1>
<p>Un Voluntario, torreta I y 36 de oro. La primera decisión enfrenta otro Voluntario por 31 con la torreta II por 35. Cuatro oleadas y un Velocista. El reloj comienza al iniciar la defensa.</p>
<label>Semilla　<select id="seed"><option value="">Todas · 66 defensas</option><option>19026</option><option>20261</option><option>7741</option></select></label>
<h2>¿Merece la pena adelantar?</h2>
<p>Comparamos la estrategia mixta con oleadas fijas y con adelantos en cuanto están disponibles. Cada adelanto concede 5 de oro. La primera compra se hace en preparación. El intervalo controla las siguientes. El error máximo de puntería de la torreta es de 0, 65 o 120 píxeles lógicos y cambia cada 25 pasos. Los explosivos siguen la misma regla en ambos casos.</p>
<article id="delta"></article>
<section><table><thead><tr><th>Compras</th><th>Puntería</th><th>Victorias fijas</th><th>Con adelanto</th><th>Tiempo fijo</th><th>Adelantando</th><th>Oro extra</th><th>Brechas¹</th></tr></thead><tbody id="pairs"></tbody></table></section>
<small>¹ Media de brechas con adelantos. Las duraciones incluyen las derrotas. Cada par usa la misma semilla.</small>
<h2>Quién frena la horda</h2>
<p>Los cinco perfiles de referencia revisan compras cada segundo con puntería alta. Solo el mixto adelanta oleadas. Sus tres partidas ya están incluidas en la comparativa anterior.</p>
<small>La barra representa 181 enemigos. El tramo oscuro indica cuántos quedaron sin abatir.</small>
<section><table><thead><tr><th>Estrategia</th><th>Victorias</th><th>Tiempo</th><th style="color:#7fe4b0">Pelotón</th><th style="color:#ffcc73">Torreta</th><th style="color:#ff896d">Granada</th><th style="color:#8acbff">Mina</th><th>Brechas</th><th>Vivos</th></tr></thead><tbody id="battle"></tbody></table></section>
<article id="readout"></article>
<h2>Compras y recompensa de sesión</h2>
<section><table><thead><tr><th>Estrategia</th><th>Tropas¹</th><th>Torreta</th><th>Gasto</th><th>Oro final</th><th>Herramientas</th><th>Méritos</th><th>p95 máx.</th></tr></thead><tbody id="wallet"></tbody></table></section>
<small>¹ Incluye al Voluntario inicial. Medias por defensa salvo victorias y peor p95 de simulación por paso, sin dibujo ni decisiones del bot. El oro se reinicia y las reservas se pierden al cerrar.</small>
<h2>Cómo leer las estrategias</h2>
<p><b>Sin órdenes</b> deja solo al defensor. <b>Pelotón</b> recluta sin disparar. <b>Apoyo sin compras</b> usa las tres armas con el soldado inicial. <b>Torreta primero</b> mejora hasta III antes de reclutar y prescinde de explosivos. <b>Mixto</b> intercala tropas, mejoras y las tres armas.</p>
<p>Cada simulación empieza con una cuenta nueva sin botiquín. Falta contrastar los resultados con jugadores. Estos resultados no se suman a las expediciones de V2.2.</p>
<script>
const data=${JSON.stringify(rows)},keys=${JSON.stringify(perfiles)}
const names=['Sin órdenes','Pelotón','Apoyo sin compras','Torreta primero','Mixto']
const colors=['#7fe4b0','#ffcc73','#ff896d','#8acbff']
const fmt=n=>n.toLocaleString('es-ES',{maximumFractionDigits:1})
const row=arr=>'<tr>'+arr.map(x=>'<td>'+x+'</td>').join('')+'</tr>'
function render(){
 const muestra=data.filter(f=>!seed.value||f.semilla===Number(seed.value))
 const list=muestra.filter(f=>f.demora===1&&f.punteria==='alta'&&f.dinamica)
 const m=muestra.filter(f=>f.perfil==='mixto')
 const mean=(a,k)=>a.reduce((s,f)=>s+f[k],0)/a.length
 const wins=a=>a.filter(f=>f.victoria).length+'/'+a.length
 const time=a=>fmt(mean(a,'segundos'))+' s'
 const split=a=>[a.filter(f=>!f.dinamica),a.filter(f=>f.dinamica)]
 const [fixed,early]=split(m)
 delta.textContent=fixed.length+' pares · Tiempo medio de '+time(fixed)+' con oleadas fijas y '+time(early)+' con adelantos. Victorias '+wins(fixed)+' y '+wins(early)+', respectivamente.'
 pairs.innerHTML=''
 for(const d of [1,6,12]) for(const p of ['alta','media','baja']){
  const [a,b]=split(m.filter(f=>f.demora===d&&f.punteria===p))
  pairs.innerHTML+=row([d+' s',p,wins(a),wins(b),time(a),time(b),fmt(mean(b,'bonus')),fmt(mean(b,'brechas'))])
 }
 battle.innerHTML=wallet.innerHTML=''
 keys.forEach((key,i)=>{
  const a=list.filter(f=>f.perfil===key)
  const avg=fn=>a.reduce((n,f)=>n+fn(f),0)/a.length
  const val=k=>fmt(avg(f=>f[k]))
  const hits=[avg(f=>f.peloton),...[0,1,2].map(j=>avg(f=>f.armas[j]))]
  const bar='<div>'+hits.map((h,j)=>'<i style="background:'+colors[j]+';width:'+h*100/181+'%"></i>').join('')+'</div>'
  battle.innerHTML+=row([names[i]+bar,a.filter(f=>f.victoria).length+'/'+a.length,val('segundos')+' s',...hits.map(fmt),val('brechas'),val('vivos')])
  wallet.innerHTML+=row([names[i],val('reclutas'),val('nivel'),val('gasto'),val('oro'),val('herramientas'),val('meritos'),Math.max(...a.map(f=>f.p95)).toFixed(3)+' ms'])
  if(key==='mixto')readout.innerHTML='En la estrategia mixta, el apoyo manual consiguió <strong>'+fmt(100*(1-hits[0]/avg(f=>f.bajas)))+' % de las bajas</strong>. El pelotón abatió una media de '+fmt(hits[0])+' enemigos.'
 })
}
seed.onchange=render
render()
</script></html>`)
