// C20.10. El HTML se construye íntegramente a partir de las batallas de Godot.
const fs=require('node:fs'),path=require('node:path'),vm=require('node:vm'),assert=require('node:assert/strict')
const leer=n=>fs.readFileSync(path.join(__dirname,n),'utf8').replaceAll('\r','')
const [cab,...filas]=leer('c210.csv').trim().split('\n')
const claves=cab.split(','), cuentas=new Map(), estados=new Map()
const semillas=[19026,20035,21044,22053,23062]
const planes=['control','aguante','guardia','dual']
const pilotos={automatico:'moderado',ocasional:'selectivo',experto:'siempre'}
const costesVeterania=[5,10,16,24,35]
const costesM={botiquin:[1],ejercito:[1,2,2,3],artilleria:[1,2,2,3],especializacion:[2,4,7],aguante:costesVeterania,guardia:costesVeterania}
const costesH={motor:[1],blindaje:[1],capacidad:[2],arma:[2],aserradero:[0,1,2,3],logistica:[1,3,6]}
function gasto(r,ant,costes){
 let pagado=0
 for(const [k,precios] of Object.entries(costes)){
  const inicial=ant?.[k]??0
  assert.ok(Number.isInteger(r[k])&&r[k]>=inicial&&r[k]<=precios.length,k)
  pagado+=precios.slice(inicial,r[k]).reduce((a,b)=>a+b,0)
 }
 return pagado
}
// Reconstruye premios de una cuenta nueva sin depender de las columnas de gasto.
function premios(r,estado){
 const {zona:z}=r
 if(r.victoria){
  if(z<=estado.record)return [+!!r.adelantos,+(r.reclutas===r.vivos)]
  assert.equal(z,++estado.record)
  return [1+Number(z===2||z===5)+2*Number(z===3),2]
 }
 if(z>estado.record&&r.bajas*2>=r.total-1&&z>estado.derrota){
  estado.derrota=z
  return [1+Math.floor((z-1)/3),1+Number(z>=4)]
 }
 return [0,0]
}
for(const linea of filas){
 const partes=linea.split(',')
 assert.equal(partes.length,claves.length)
 assert.ok(partes.every(Boolean))
 const r=Object.fromEntries(claves.map((k,i)=>[k,Number.isNaN(+partes[i])?partes[i]:+partes[i]]))
 const {semilla,perfil,plan,variante,expedicion,zona}=r
 const id=variante+'-'+semilla
 assert.equal(variante,perfil+'_'+plan)
 assert.equal(r.ruta,'mixta')
 assert.equal(r.inversion,'convoy')
 assert.equal(r.adelanto,pilotos[perfil])
 if(!cuentas.has(id)){
  cuentas.set(id,{semilla,perfil,plan,salidas:[]})
  estados.set(id,{record:0,derrota:0})
 }
 const {salidas}=cuentas.get(id), estado=estados.get(id), ant=estado.ant
 if(zona===1){
  assert.equal(expedicion,salidas.length+1)
  salidas.push({z:0,g:0,t:0})
 }
 const f=salidas.at(-1)
 assert.equal(expedicion,salidas.length)
 assert.equal(zona,f.g+1)
 assert.equal(zona,f.z+1)
 assert.equal(r.semilla_zona,semilla+10007*(expedicion-1)+zona-1)
 assert.ok(zona<=5&&[0,1].includes(r.victoria))
 assert.equal(r.total,[0,181,181,181,251,301][zona])
 assert.equal(r.limite,zona>=4?10:7)
 assert.ok(r.reclutas<=r.limite&&r.vivos<=r.reclutas&&r.habilidades<=r.vivos)
 assert.equal(r.habilidades_entrada,zona===1?0:ant.habilidades)
 const tropas=r.plantilla.split('|').map(s=>s.split(':').map(Number))
 assert.equal(tropas.length,r.reclutas)
 assert.equal(new Set(tropas.map(t=>t[0])).size,tropas.length)
 assert.equal(tropas.filter(t=>t[4]).length,r.vivos)
 assert.equal(tropas.filter(t=>t[4]&&t[3]>=2).length,r.habilidades)
 if(zona>1){
  // Los supervivientes conservan su identidad y clase. Ganar otorga experiencia a los vivos.
  estado.vivos.forEach(([id,clase,xp],i)=>{
   const nuevo=tropas[i]
   assert.deepEqual(nuevo.slice(0,3),[id,clase,xp+r.victoria*nuevo[4]])
  })
 }
 estado.vivos=tropas.filter(t=>t[4])
 assert.equal(r.victoria,Number(r.bajas===r.total&&r.vivos>0))
 assert.ok(Math.min(r.oro,r.herramientas,r.meritos,r.pv_vivos,r.pv_muro)>=0)
 assert.equal(r.oro_inicial,zona===1?36:ant.oro)
 assert.equal(r.oro_convoy,zona===1?0:15*ant.capacidad)
 assert.equal(r.oro,r.oro_inicial+r.oro_convoy+Math.min(r.bajas,r.total-1)+30*Number(r.bajas===r.total)+r.bonus+r.oro_madera-r.oro_gastado)
 const [h,m]=premios(r,estado)
 assert.equal(r.herramientas_ganadas,h)
 assert.equal(r.meritos_ganados,m)
 assert.equal(r.herramientas_gastadas,gasto(r,ant,costesH))
 assert.equal(r.meritos_gastados,gasto(r,ant,costesM))
 assert.equal(r.herramientas,(ant?.herramientas??0)+h-r.herramientas_gastadas)
 assert.equal(r.meritos,(ant?.meritos??0)+m-r.meritos_gastados)
 assert.equal(r.etapa_base,Math.floor(estado.record/3))
 if(perfil==='automatico')assert.equal(r.disparos+r.granadas+r.minas+r.bajas_torreta+r.bajas_granadas+r.bajas_minas,0)
 if(zona>1)assert.equal(r.adelantos,0)
 assert.equal(r.bonus,5*r.adelantos)
 if(r.aguante+r.guardia>0){
  assert.ok(estado.record>=4)
  assert.equal(r.ejercito+r.artilleria+r.especializacion,11)
 }
 if(plan==='control'||plan==='guardia')assert.equal(r.aguante,0)
 if(plan==='control'||plan==='aguante')assert.equal(r.guardia,0)
 if(plan==='dual')assert.ok([0,1].includes(r.aguante-r.guardia))
 f.z=zona; f.g+=r.victoria; f.t+=r.pasos
 Object.assign(f,{o:r.oro,h:r.herramientas,m:r.meritos,a:r.aguante,d:r.guardia,
  c:r.motor+r.arma+r.blindaje+r.capacidad,l:r.logistica,s:r.aserradero})
 if(zona===5){
  assert.ok(r.bajas_torreta+r.bajas_granadas+r.bajas_minas<=r.bajas)
  Object.assign(f,{v:r.vivos,b:r.brechas,p:r.pv_vivos,w:r.pv_muro,k:r.habilidades_entrada,
   o5:r.oro_inicial+r.oro_convoy,g5:r.oro_gastado,t5:r.bajas_torreta,x5:r.bajas_granadas+r.bajas_minas,n5:r.bajas})
 }
 estado.ant=r
}
const datos=[...cuentas.values()]
assert.equal(datos.length,60)
for(const perfil of Object.keys(pilotos))for(const semilla of semillas){
 const ref=cuentas.get(perfil+'_control-'+semilla).salidas
 for(const plan of planes){
  const {salidas}=cuentas.get(perfil+'_'+plan+'-'+semilla)
  assert.equal(salidas.length,40)
  let compra=false
  for(const [i,f] of salidas.entries()){
   assert.ok(f.g===5||f.z===f.g+1)
   compra||=f.a+f.d>0
   if(!compra)assert.deepEqual(f,ref[i])
  }
 }
}
const html=leer('c210_plantilla.html').replace('/*DATOS*/',()=>JSON.stringify(datos).replaceAll('<','\\u003c'))
const nodos={semilla:{value:''},hito:{value:'40'},grupo:{value:'todos'}}
const entorno={document:{getElementById:k=>nodos[k]??={},querySelectorAll:()=>[]}}
vm.runInNewContext(html.split('<script>')[1].split('</script>')[0],entorno)
assert.match(nodos.res.textContent,/2400/)
for(const h of [5,10,20,40])for(const semilla of ['',...semillas])for(const grupo of ['todos',...Object.keys(pilotos)]){
 nodos.hito.value=String(h); nodos.semilla.value=String(semilla); nodos.grupo.value=grupo
 entorno.mostrar()
 const filasEsperadas=grupo==='todos'?12:4
 for(const k of ['tabla','saldo','valle','bloques','gasto']){
  assert.equal((nodos[k].innerHTML.match(/<tr>/g)||[]).length,filasEsperadas)
  assert.doesNotMatch(nodos[k].innerHTML,/NaN|undefined|Infinity/)
 }
 assert.equal((nodos.graficas.innerHTML.match(/<figure>/g)||[]).length,filasEsperadas/4)
 assert.doesNotMatch(nodos.graficas.innerHTML,/NaN|undefined|Infinity/)
 assert.match(nodos.tabla.innerHTML,new RegExp('/'+(semilla?h:5*h)+'\\b'))
 assert.ok(nodos.res.textContent.startsWith(String(filasEsperadas*(semilla?1:5)*h)+' '))
}
if(process.argv.includes('--comprobar'))assert.ok(html===leer('c210.html'),'Regenera con node plan/c210.cjs')
else fs.writeFileSync(path.join(__dirname,'c210.html'),html)
console.log('C20.10 · 60 cuentas, 2400 salidas,',filas.length,'batallas. Verificados saldos, perfiles, rutas, veteranos, 96 filtros y archivo.')
if(process.argv.includes('--resumen')){
 for(const perfil of Object.keys(pilotos))for(const plan of planes){
  const seleccion=datos.filter(c=>c.perfil===perfil&&c.plan===plan)
  const batallas=seleccion.flatMap(c=>c.salidas)
  const saldos=seleccion.map(c=>c.salidas.at(-1))
  const valle=batallas.filter(f=>f.z===5)
  const media=(a,k)=>a.length?+(a.reduce((s,f)=>s+f[k],0)/a.length).toFixed(2):null
  const hito=test=>seleccion.map(c=>c.salidas.findIndex(test)+1||'—').join('/')
  console.log(perfil,plan,JSON.stringify({
   ganadas:[5,10,20,40].map(h=>seleccion.flatMap(c=>c.salidas.slice(0,h)).filter(f=>f.g===5).length),
   visitas:valle.length,brechas:media(valle,'b'),vivos:media(valle,'v'),pv:media(valle,'p'),muro:media(valle,'w'),
   sinCompras:valle.filter(f=>!f.g5).length,oro:media(valle,'o'),gastado:media(valle,'g5'),
   herramientas:media(saldos,'h'),meritos:media(saldos,'m'),aguante:media(saldos,'a'),guardia:media(saldos,'d'),
   primera:hito(f=>f.a+f.d>0),topeRama:hito(f=>Math.max(f.a,f.d)===5),
   topeDual:hito(f=>f.a+f.d===10),infraestructura:hito(f=>f.c+f.l+f.s===11)
  }))
 }
}
