// Informe sin servidor. Igual que en C20.7, comprobar sin modificar con --comprobar.
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict')
const leer=n=>fs.readFileSync(path.join(__dirname,n),'utf8').replaceAll('\r','')
function agrupar(nombre,ncuentas,nexp) {
 const [cab,...filas]=leer(nombre).trim().split('\n')
 const campos=cab.split(','), cuentas=new Map()
 for(const linea of filas) {
  const partes=linea.split(',')
  assert.equal(partes.length,campos.length)
  const r=Object.fromEntries(campos.map((k,i)=>[k,Number.isNaN(+partes[i])?partes[i]:+partes[i]]))
  const {semilla,ruta,perfil,variante,expedicion,zona}=r
  const clave=[semilla,ruta,perfil,variante].join('/')
  if(!cuentas.has(clave))cuentas.set(clave,{semilla,ruta,perfil,variante,salidas:[]})
  const {salidas}=cuentas.get(clave)
  if(zona===1){
   assert.equal(expedicion,salidas.length+1)
   salidas.push({z:0,ganadas:0,torre:0,bombas:0,bajas:0})
  }
  const f=salidas.at(-1)
  assert.equal(expedicion,salidas.length)
  assert.equal(zona,f.ganadas+1)
  assert.equal(zona,f.z+1)
  assert.equal(r.semilla_zona,semilla+10007*(expedicion-1)+zona-1)
  assert.ok([0,1].includes(r.victoria)&&zona<=3)
  assert.ok(Math.min(r.oro,r.herramientas,r.meritos)>=0)
  assert.equal(r.oro_inicial,zona===1?36:f.oro)
  assert.equal(r.victoria,Number(r.bajas===181 && r.vivos>0))
  assert.ok(r.bajas>=r.bajas_torreta+r.bajas_granadas+r.bajas_minas)
  if(['prudente','automatico','sin_torreta'].includes(perfil))assert.equal(r.disparos+r.bajas_torreta,0)
  if(['prudente','automatico','solo_torreta'].includes(perfil))assert.equal(r.granadas+r.minas+r.bajas_granadas+r.bajas_minas,0)
  const anterior=zona===1?salidas.at(-2):f
  for(const k of ['herramientas','meritos'])assert.equal((anterior?.[k]??0)+r[k+(k==='meritos'?'_ganados':'_ganadas')]-r[k+(k==='meritos'?'_gastados':'_gastadas')],r[k])
  f.z=zona; f.ganadas+=r.victoria
  f.torre+=r.bajas_torreta; f.bombas+=r.bajas_granadas+r.bajas_minas; f.bajas+=r.bajas
  Object.assign(f,{oro:r.oro,herramientas:r.herramientas,meritos:r.meritos,piezas:r.motor+r.blindaje+r.arma+r.capacidad})
 }
 assert.equal(cuentas.size,ncuentas)
 for(const c of cuentas.values()){
  assert.equal(c.salidas.length,nexp)
  for(const f of c.salidas)assert.ok(f.ganadas===3||f.ganadas===f.z-1)
 }
 console.log(nombre,ncuentas*nexp,'expediciones',filas.length,'batallas')
 return [...cuentas.values()]
}
const datos=[...agrupar('c208.csv',51,20),...agrupar('c208_prudente.csv',9,20)]
const precios=agrupar('c208_precios.csv',12,3)
const html=leer('c208_plantilla.html').replace('/*DATOS*/',()=>JSON.stringify({datos,precios}).replaceAll('<','\\u003c'))
const nodos={semilla:{value:''},hito:{value:'20'},ruta:{value:'mixta'}}
const entorno={document:{getElementById:k=>nodos[k]??={},querySelectorAll:()=>[]}}
require('node:vm').runInNewContext(html.split('<script>')[1].split('</script>')[0],entorno)
assert.match(nodos.tabla.innerHTML,/52\/60/)
assert.match(nodos.corto.innerHTML,/7\/9/)
nodos.semilla.value='19026';nodos.ruta.value='especialistas';nodos.hito.value='5'
entorno.mostrar()
assert.match(nodos.tabla.innerHTML,/\/5\b/)
if(process.argv.includes('--comprobar')) assert.ok(leer('c208.html')===html,'Regenera el informe con node plan/c208.cjs')
else fs.writeFileSync(path.join(__dirname,'c208.html'),html)
console.log('C20.8 · Verificados saldos, perfiles, victorias, filtros y series.')
