'use strict'
// Verificación sin navegador. El panel procede del módulo local y los datos del informe.
const fs = require('node:fs')
const assert = require('node:assert/strict')
const render = require('./largo-informe.cjs')
const path = require('node:path')
const vm = require('node:vm')
function comprobar(archivo, real) {
  const pagina = fs.readFileSync(path.join(__dirname,archivo),'utf8')
  const json = pagina.match(/<script id="resultados" type="application\/json">([\s\S]*?)<\/script>/)[1]
  const datos = JSON.parse(json)
  const html = render(datos,real)
  assert.equal(pagina===html,true,'Regenerar '+archivo)
  const campos = {}
  for (const [,id] of html.matchAll(/\bid="([^"]+)"/g)) campos[id]={value:'',children:[]}
  campos.resultados.textContent=json
  vm.runInNewContext(html.match(/<script>([\s\S]*?)<\/script>/)[1],{document:{getElementById:id=>campos[id]}})
  function cambiar(k,v){
    campos[k].value=String(v)
    campos[k].onchange()
  }
  const perfiles = [...new Set(datos.map(f=>f.perfil))]
  for(const n of [5,10,20]){
    cambiar('perfil','')
    cambiar('semilla','')
    cambiar('horizonte',n)
    assert.equal(campos.detalle.innerHTML.split('<tr>').length-2,perfiles.length*3*n)
    for (const p of perfiles){
      cambiar('perfil',p)
      for (const s of [19026,20261,7741]){
        cambiar('semilla',s)
        const filas = datos.filter(f=>f.perfil===p && f.semilla===s && f.intento<=n)
        assert.equal(filas.length,n)
        if(real){
          const victoria=filas.find(f=>f.victoria)
          const hasta=filas.slice(0,victoria?.intento??n)
          const segundos=Math.round(hasta.reduce((t,f)=>t+f.duracion_s,0))
          const reloj=[Math.floor(segundos/3600),String(Math.floor(segundos/60)%60).padStart(2,'0'),String(segundos%60).padStart(2,'0')].join(':')
          assert.ok(campos.primeraCuenta.innerHTML.includes(reloj))
          assert.equal(campos.primeraCuenta.innerHTML.includes('Sin victoria'),!victoria)
        }
        assert.doesNotMatch(campos.detalle.innerHTML,/NaN|undefined/)
      }
    }
  }
  console.log(archivo,datos.length,'expediciones · filtros y cortes verificados')
}
comprobar('largo.html',false)
comprobar('controles.html',true)
