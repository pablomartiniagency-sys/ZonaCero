const fs=require('node:fs'),path=require('node:path')
const root=path.dirname(__dirname)
const source=fs.readFileSync(path.join(root,'PLAN_1_0.md'),'utf8')
function parse(src){
 const groups=[], all=new Map()
 const route=src.split('## Ruta de entregas')[1]?.split('## Referencias para la migración')[0]
 if(!route)throw Error('Falta la ruta de entregas')
 for (const raw of route.split(/^### /m).slice(1)){
  const [title,goal,...lines]=raw.trim().split(/\r?\n/).filter(Boolean)
  const [v,name]=title.split(' · ')
  if(!name||groups.some(g=>g.v===v))throw Error(title)
  const tasks=[]
  for(const line of lines.slice(2)){
   const row=line.split('|').slice(1,-1).map(s=>s.trim())
   const [id,status,area,label,accept,requires,evidence]=row
   if(row.length!==7||row.some(s=>!s)||!/^([A-Z]+)\d+$/.test(id)||all.has(id))throw Error(line)
   if(!['Pendiente','En curso','Revisión','Bloqueada','Cerrada'].includes(status))throw Error(id+' estado')
   const deps=requires==='—'?[]:requires.split(/\s+/)
   for(const dep of deps)if(!all.has(dep))throw Error(id+' requiere un código anterior válido '+dep)
   const missing=deps.filter(d=>all.get(d).status!=='Cerrada')
   if(status==='Bloqueada'&&evidence==='—')throw Error(id+' requiere un motivo')
   if(status==='Cerrada'){
    const [day,...rest]=evidence.split(' ')
    const file=rest.join(' ')
    if(missing.length||!/^\d{4}-\d\d-\d\d$/.test(day)||!file||!fs.statSync(path.join(root,file.split("#")[0])).isFile())throw Error(id+' sin verificar')
    const [page,anchor]=file.split('#')
    if(anchor&&!fs.readFileSync(path.join(root,page),'utf8').includes('id="'+anchor+'"'))throw Error(id+' sin registro')
   }
   const task={id,status,area,label,accept,deps,missing,evidence}
   tasks.push(task)
   all.set(id,task)
  }
  if(!tasks.length)throw Error('Entrega sin tareas '+v)
  groups.push({v,name,goal,tasks})
 }
 if(groups[0]?.v!=='Técnica'||groups.at(-1)?.v!=='1.0')throw Error('Revisar primera o última etapa')
 return groups
}
const data=parse(source)
const template=fs.readFileSync(path.join(__dirname,'vista.html'),'utf8')
const result=template.replace('/*DATOS*/',()=>JSON.stringify(data).replaceAll('<','\\u003c'))
const output=path.join(root,'Plan.html')
if(process.argv.includes('--comprobar')){
 const assert=require('node:assert/strict')
 assert.equal(fs.readFileSync(output,'utf8'),result)
 const sample='## Ruta de entregas\n'+
  ['Técnica','1.0'].map((v,i)=>'### '+v+' · Prueba\nObjetivo\nCabecera\nSeparador\n| X0'+i+' | Pendiente | Área | Tarea | Prueba | '+(i?'X00':'—')+' | — |\n').join('')
 assert.equal(parse(sample).length,2)
 assert.throws(()=>parse(sample.replace('X01','X00')))
 assert.throws(()=>parse(sample.replace('X00 | — |','X99 | — |')))
 assert.throws(()=>parse(sample.replace('Pendiente','Cerrada')))
 assert.throws(()=>parse(sample.replace('Pendiente','Bloqueada')))
 console.log('Tablero actualizado. Comprobados códigos, dependencias y evidencias.')
}else fs.writeFileSync(output,result)
console.log(data.map(g=>g.v+' '+g.tasks.filter(t=>t.status==='Cerrada').length+'/'+g.tasks.length).join(' · '))
