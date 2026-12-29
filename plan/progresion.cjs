const fs=require('node:fs'),path=require('node:path')
const run=require('node:util').promisify(require('node:child_process').execFile)
const root=path.dirname(__dirname),dir=path.join(root,'capturas/pinar/c203')
const godot=path.join(root,'motor/Godot_v4.8-stable_win64_console.exe')
const seeds=[19026,20261,7741],profiles=['ejercito','artilleria','mixto','control','pausado','novato','novato_control']
const tasks=seeds.flatMap(seed=>profiles.map(profile=>({seed,profile,file:path.join(dir,profile+'-'+seed+'.json')})))
fs.mkdirSync(dir,{recursive:true})

async function main(){
 const start=Date.now(),queue=tasks.slice()
 async function worker(){
  while(queue.length){
   const {seed,profile,file}=queue.shift()
   const log=file+'.log'
   await run(godot,['--headless','--path','juego','--log-file',log,'--script','../pruebas/c203_laboratorio.gd','--',file,profile,String(seed)],{cwd:root,windowsHide:true})
   if(/ERROR:/.test(fs.readFileSync(log,'utf8'))) throw Error('Revisar '+log)
   console.log(Math.round((Date.now()-start)/1000)+' s',seed,profile)
  }
 }
 if(!process.argv.includes('--reunir'))await Promise.all(Array.from({length:5},worker))
 const data=tasks.map(({seed,profile,file})=>{
  const a=JSON.parse(fs.readFileSync(file,'utf8'))
  if(a.semilla!==seed||a.perfil!==profile||a.intentos.length!==20)throw Error(file)
  for(const f of a.intentos){
   if(f.zonas.length!==(f.zonas[0].victoria?2:1)||Math.min(f.gasto_h,f.gasto_v,f.herramientas,f.veterania)<0)throw Error(file)
   if(profile.endsWith('control')&&(f.gasto_h||f.gasto_v))throw Error(file)
  }
  return a
 })
 const count=data.flatMap(a=>a.intentos).reduce((n,f)=>n+f.zonas.length,0)
 console.log(data.length+' cuentas · '+data.length*20+' expediciones · '+count+' defensas')
 fs.writeFileSync(path.join(__dirname,'progresion.html'),report(data))
}
main().catch(e=>{console.error(e);process.exitCode=1})

function report(data){
 return `<!doctype html>
<html lang="es"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Progresión de dos zonas · Zona Cero</title>
<style>
*{box-sizing:border-box}body{max-width:1220px;margin:auto;padding:3vw;background:#09171d;color:#f7ecd9;font:16px/1.5 system-ui}
header,nav,aside{display:flex;gap:16px;flex-wrap:wrap;justify-content:space-between}a,h2,b{color:#7ee4ae}
h1{font-size:clamp(35px,5vw,68px);line-height:1.04;margin-bottom:15px}p,small{color:#c3d6d9}p{max-width:88ch}
select{font:inherit;background:#122e37;color:#ffd47c;padding:8px;border:1px solid #375560}
aside{margin:22px 0}article{background:#12272f;padding:16px 22px;flex:1;min-width:215px;border-top:3px solid #78d9ad}
strong{display:block;color:#ffca66;font-size:1.6rem}section{overflow:auto;margin:15px 0}
table{border-collapse:collapse;font-variant-numeric:tabular-nums;width:100%;text-align:right}
th,td{white-space:nowrap;padding:10px;border-bottom:1px solid #284851}tr:hover{background:#142c35}th{color:#ffcd70}
th:first-child,td:first-child{text-align:left;position:sticky;left:0;background:#0d2028}
div{padding:10px 16px;margin:12px 0;background:#142b34;border-left:3px solid #79d8ff}i{color:#ffcd70;font-style:normal}
</style>
<header><b>ZONA CERO　/　C20.3</b><nav><a href="pinar.html">Puntería y oleadas</a><a href="equilibrio.html">Laboratorio</a><a href="../Plan.html">Tablero</a></nav></header>
<h1>De El Pinar a Piedralba</h1>
<p>¿En qué cambia la defensa al invertir las recompensas? Cada cuenta recorre hasta dos zonas por intento y vuelve al campamento. Los tres cortes se toman sobre las mismas 20 expediciones consecutivas.</p>
<nav><label>Expediciones por cuenta　<select id="limit"><option>5</option><option>10</option><option selected>20</option></select></label>
<label>Semilla base　<select id="seed"><option value="">Todas</option><option>19026</option><option>20261</option><option>7741</option></select></label></nav>
<aside id="summary"></aside>
<h2>¿Qué aporta invertir?</h2>
<p>El aserradero concede 5 de oro por oleada desde la segunda. Los niveles siguientes refuerzan la empalizada, reparan tramos en pie y protegen a los soldados. Cada nivel de Ejército suma 12 % de daño al pelotón y cada nivel de Artillería añade 15 % a la torreta.</p>
<p>Cada pareja comparte decisiones de combate, semilla y momento de compra. El control conserva Herramientas y Veteranía. Todos reciben Aserradero I al liberar El Pinar.</p>
<div id="pairs"></div>
<h2>Presión por zona</h2>
<label>Frente　<select id="zone"><option value="0">El Pinar</option><option value="1" selected>Piedralba</option></select></label>
<section><table><thead><tr><th>Perfil</th><th>Victorias</th><th>Tiempo</th><th>Brechas</th><th>En pie</th><th>Bajas</th><th>De apoyo</th><th>Oro gastado</th><th>Oro final</th></tr></thead><tbody id="pressure"></tbody></table></section>
<small>Medias por defensa jugada, incluidas las derrotas. Las victorias se dividen por intentos en esa zona. Piedralba exige superar El Pinar y conserva el oro, los supervivientes y el nivel de torreta.</small>
<h2>Las tres monedas</h2>
<section><table><thead><tr><th>Perfil</th><th>Oro¹</th><th>De madera¹</th><th>Adelantos¹</th><th>Herramientas²</th><th>Veteranía²</th><th>Ejército</th><th>Artillería</th><th>Aserradero</th></tr></thead><tbody id="money"></tbody></table></section>
<small>¹ Oro gastado y bonificaciones por expedición. El oro vuelve a 36 al iniciar otro intento. ² Gasto acumulado / saldo restante por cuenta. Los niveles se miden al volver al campamento, después de comprar.</small>
<h2>Recorrido de cada intento</h2>
<label>Perfil　<select id="profile"></select></label>
<section><table><thead><tr><th>Intento</th><th>El Pinar</th><th>Piedralba</th><th>Oro final</th><th>Herramientas</th><th>Veteranía</th><th>Ejército</th><th>Artillería</th><th>Aserradero</th></tr></thead><tbody id="history"></tbody></table></section>
<small>Victorias por zona sobre defensas iniciadas. Saldos y niveles medios tras cada intento.</small>
<h2>Cómo se hizo la prueba</h2>
<p><b>Ejército</b> recluta cada 6 segundos sin disparar. <b>Artillería</b> mejora primero la torreta, revisa las compras cada segundo y apunta con precisión alta. Ambos priorizan su rama y mejoran el aserradero.</p>
<p><b>Mixto</b> combina reclutas, torreta, explosivos y adelantos con compras cada 6 segundos y precisión media. <b>Pausado</b> usa la misma estrategia con 12 segundos y precisión baja. Ambos alternan Ejército y Artillería y mejoran el aserradero. <b>Novato</b> solo recluta cada 12 segundos y solo invierte en Ejército.</p>
<p>Los bots simulan compras explícitas en el campamento, hasta una por moneda por intento. No compran botiquines. Las cuentas viven en memoria y empiezan vacías. La semilla de El Pinar aumenta en 1009 cada intento y Piedralba usa la siguiente. Cada segundo equivale a 60 pasos. El tiempo excluye la preparación y el campamento. La ruta experimental conecta El Pinar y Piedralba. En la campaña original Piedralba ocupa la cuarta posición.</p>
<script>
const accounts=${JSON.stringify(data)}
const keys=${JSON.stringify(profiles)}
const names=['Ejército','Artillería','Mixto','Mixto · control','Pausado','Novato','Novato · control']
const el=id=>document.getElementById(id)
const fmt=x=>Number.isFinite(x)?x.toLocaleString('es-ES',{maximumFractionDigits:2}):'—'
const mean=(a,key)=>a.reduce((s,f)=>s+f[key],0)/a.length
const wins=a=>a.length?a.filter(f=>f.victoria).length+' / '+a.length:'—'
const line=cells=>'<tr>'+cells.map(c=>'<td>'+c+'</td>').join('')+'</tr>'
const card=(label,x,sub)=>'<article>'+label+'<strong>'+x+'</strong><small>'+sub+'</small></article>'
el('profile').innerHTML=names.map((n,i)=>'<option value="'+keys[i]+'">'+n+'</option>').join('')
el('profile').value='mixto'
function render(){
 const n=Number(el('limit').value),z=Number(el('zone').value),seed=el('seed').value
 const a=accounts.filter(x=>!seed||x.semilla===Number(seed))
 const groups=k=>a.filter(x=>x.perfil===k).map(x=>x.intentos.slice(0,n))
 const attempts=a.flatMap(x=>x.intentos.slice(0,n))
 const zones=(f,j)=>f.map(x=>x.zonas[j]).filter(Boolean)
 const one=zones(attempts,0),two=zones(attempts,1)
 el('summary').innerHTML=card('Expediciones',attempts.length,a.length+' cuentas independientes')+card('El Pinar',wins(one),'Victorias sobre defensas')+card('Piedralba',wins(two),'Victorias sobre defensas')
 el('pairs').innerHTML=['mixto','novato'].map((k,i)=>{
  const first=groups(k).flat(),second=groups(i?'novato_control':'control').flat()
  function metrics(rows){
   const completed=rows.filter(f=>f.zonas[1]?.victoria)
   const time=completed.map(f=>({t:f.zonas.reduce((s,d)=>s+d.pasos,0)/60}))
   return '<i>'+completed.length+'/'+rows.length+'</i> expediciones completas, '+fmt(mean(time,'t'))+' s por victoria y '+fmt(mean(rows.flatMap(f=>f.zonas),'brechas'))+' brechas por defensa'
  }
  return '<p><b>'+(i?'Novato · solo Ejército':'Mixto · tres ramas')+'</b><br>Con inversión　'+metrics(first)+'<br>Sin inversión　'+metrics(second)+'</p>'
 }).join('')
 let battles='',money=''
 keys.forEach((k,i)=>{
  const g=groups(k),all=g.flat(),last=g.map(x=>x.at(-1)),ds=zones(all,z)
  const avg=field=>fmt(mean(ds,field))
  const coins=field=>fmt(all.flatMap(f=>f.zonas).reduce((s,d)=>s+d[field],0)/all.length)
  const bank=(cost,balance)=>fmt(mean(all,cost)*n)+' / '+fmt(mean(last,balance))
  battles+=line([names[i],wins(ds),fmt(mean(ds,'pasos')/60)+' s',...['brechas','vivos','bajas','apoyo','gasto','oro'].map(avg)])
  money+=line([names[i],coins('gasto'),coins('madera'),coins('bonus'),bank('gasto_h','herramientas'),bank('gasto_v','veterania'),...['ejercito','artilleria','aserradero'].map(j=>fmt(mean(last,j)))])
 })
 el('pressure').innerHTML=battles
 el('money').innerHTML=money
 const runs=groups(el('profile').value)
 let rows=''
 for(let i=0;i<n;i++){
  const f=runs.map(x=>x[i])
  rows+=line([i+1,wins(zones(f,0)),wins(zones(f,1)),fmt(mean(f.map(x=>x.zonas.at(-1)),'oro')),...['herramientas','veterania','ejercito','artilleria','aserradero'].map(k=>fmt(mean(f,k)))])
 }
 el('history').innerHTML=rows
}
document.querySelectorAll('select').forEach(x=>x.onchange=render)
render()
</script></html>`
}
