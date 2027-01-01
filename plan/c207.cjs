// Recompone el informe sin servidor y verifica que ambas matrices sean comparables.
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict')
const leer=n=>fs.readFileSync(path.join(__dirname,n),'utf8').replaceAll('\r','')
const csv=['c207.csv','c207_control.csv'].map(leer)
const claves=csv.map(texto=>{
 const filas=texto.trim().split('\n').slice(1).map(l=>l.split(','))
 const salidas=filas.filter(f=>f[4]==='1').map(f=>f.slice(0,6).join(','))
 assert.equal(new Set(salidas).size,135)
 assert.equal(salidas.length,135)
 return [salidas,filas.filter(f=>f[3]==='1')]
})
assert.deepEqual(claves[0],claves[1])
const pagina=leer('c207.html')
const informe=pagina.replace(/(<script id="datos" type="application\/json">).*?(<\/script>)/s,(_,a,b)=>a+JSON.stringify(csv).replaceAll('<','\\u003c')+b)
if(process.argv.includes('--comprobar'))assert.equal(pagina,informe)
else fs.writeFileSync(path.join(__dirname,'c207.html'),informe)
const campos={datos:{textContent:informe.split('<script id="datos" type="application/json">')[1].split('</script>')[0]}}
global.document={getElementById:k=>campos[k]??={value:''},querySelectorAll:()=>[]}
const vm=require('node:vm')
const paginaPrueba={document:global.document}
vm.runInNewContext(informe.split('<script>')[1].split('</script>')[0],paginaPrueba)
console.log(campos.res.textContent)
campos.ruta.value='mixta'
campos.expedicion.value='3'
paginaPrueba.mostrar()
assert.match(campos.res.textContent,/en 15 salidas/)
