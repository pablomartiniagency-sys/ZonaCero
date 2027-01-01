// Reconstrucción del informe a partir de las batallas individuales de Godot.
const fs=require('node:fs'),path=require('node:path'),vm=require('node:vm'),assert=require('node:assert/strict')
const leer=n=>fs.readFileSync(path.join(__dirname,n),'utf8').replaceAll('\r','')
const [cab,...filas]=leer('c209.csv').trim().split('\n')
const [otra,...extra]=leer('c209_moderado.csv').trim().split('\n')
assert.equal(otra,cab)
console.log(filas.length,'batallas principales y',extra.length,'del control de riesgo medio')
filas.push(...extra)
const claves=cab.split(','), cuentas=new Map(), variantes=new Map()
for(const linea of filas){
 const partes=linea.split(',')
 assert.equal(partes.length,claves.length)
 const r=Object.fromEntries(claves.map((k,i)=>[k,Number.isNaN(+partes[i])?partes[i]:+partes[i]]))
 const {semilla,perfil,ruta,adelanto,inversion,variante,expedicion,zona}=r
 const id=variante+'-'+semilla
 if(!cuentas.has(id))cuentas.set(id,{semilla,variante,salidas:[]})
 const info={perfil,ruta,adelanto,inversion}
 if(!variantes.has(variante))variantes.set(variante,info)
 assert.deepEqual(variantes.get(variante),info)
 const {salidas}=cuentas.get(id)
 if(zona===1){
  assert.equal(expedicion,salidas.length+1)
  salidas.push({z:0,g:0,t:0,b:0})
 }
 const f=salidas.at(-1), anterior=zona===1?salidas.at(-2):f
 assert.equal(expedicion,salidas.length)
 assert.equal(zona,f.g+1)
 assert.equal(zona,f.z+1)
 assert.equal(r.semilla_zona,semilla+10007*(expedicion-1)+zona-1)
 assert.ok(zona<=4 && [0,1].includes(r.victoria))
 assert.equal(r.total,zona===4?251:181)
 assert.equal(r.limite,zona===4?10:7)
 assert.ok(r.reclutas<=r.limite&&r.vivos<=r.reclutas&&r.habilidades<=r.vivos)
 assert.equal(r.victoria,Number(r.bajas===r.total&&r.vivos>0))
 assert.ok(Math.min(r.oro,r.herramientas,r.meritos)>=0)
 assert.equal(r.oro_inicial,zona===1?36:f.o)
 assert.equal(r.oro,r.oro_inicial+r.oro_convoy+Math.min(r.bajas,r.total-1)+30*Number(r.bajas===r.total)+r.bonus+r.oro_madera-r.oro_gastado)
 assert.equal(r.herramientas,(anterior?.h??0)+r.herramientas_ganadas-r.herramientas_gastadas)
 assert.equal(r.meritos,(anterior?.m??0)+r.meritos_ganados-r.meritos_gastados)
 if(perfil==='automatico')assert.equal(r.disparos+r.granadas+r.minas+r.bajas_torreta+r.bajas_granadas+r.bajas_minas,0)
 if(adelanto==='nunca'||zona>1)assert.equal(r.adelantos,0)
 assert.equal(r.bonus,5*r.adelantos)
 f.z=zona; f.g+=r.victoria; f.t+=r.pasos; f.b+=r.bonus
 Object.assign(f,{o:r.oro,h:r.herramientas,m:r.meritos,a:r.aserradero,l:r.logistica,e:r.especializacion,
  c:r.motor+r.arma+r.blindaje+r.capacidad,v:r.vivos,p:r.habilidades})
}
const datos=[...cuentas.values()]
assert.equal(variantes.size,13)
assert.equal(datos.length,65)
for(const v of variantes.keys())assert.deepEqual(datos.filter(d=>d.variante===v).map(d=>d.semilla).sort(),[19026,20035,21044,22053,23062])
for(const c of datos){
 assert.equal(c.salidas.length,40)
 for(const f of c.salidas)assert.ok(f.g===4||f.z===f.g+1)
}
const html=leer('c209_plantilla.html').replace('/*DATOS*/',()=>JSON.stringify({datos,tipos:Object.fromEntries(variantes)}).replaceAll('<','\\u003c'))
const nodos={semilla:{value:''},hito:{value:'40'},grupo:{value:'todas'}}
const entorno={document:{getElementById:k=>nodos[k]??={},querySelectorAll:()=>[]}}
vm.runInNewContext(html.split('<script>')[1].split('</script>')[0],entorno)
assert.match(nodos.res.textContent,/2600/)
assert.equal((nodos.tabla.innerHTML.match(/<tr>/g)||[]).length,13)
for(const h of [5,10,20,40]){
 nodos.hito.value=String(h); nodos.semilla.value='21044'; nodos.grupo.value='riesgo'
 entorno.mostrar()
 assert.match(nodos.tabla.innerHTML,new RegExp('/'+h+'\\b'))
 assert.equal((nodos.tabla.innerHTML.match(/<tr>/g)||[]).length,4)
}
if(process.argv.includes('--comprobar'))assert.ok(html===leer('c209.html'),'Regenera con node plan/c209.cjs')
else fs.writeFileSync(path.join(__dirname,'c209.html'),html)
console.log('C20.9 · 65 cuentas, 2600 salidas,',filas.length,'batallas. Verificados saldos, perfiles, rutas, filtros y archivo.')
