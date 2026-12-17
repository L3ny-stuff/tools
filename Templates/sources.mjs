// Dependency and file checks shared by project generation and each standalone build.
import fs from 'node:fs'
import path from 'node:path'
import {createHash} from 'node:crypto'
const sorted = values => [...values].sort()
export const hash = contents => createHash('sha256').update(contents).digest('hex')
export const json = object => JSON.stringify(object,null,2)+'\n'
export function filesAt(root,dir) {
  const files=[]
  for(const entry of fs.readdirSync(path.join(root,dir),{withFileTypes:true})){
    const file=dir+'/'+entry.name
    if(entry.isSymbolicLink()) throw Error('Use a local file in the project: '+file)
    if(entry.isDirectory()) files.push(...filesAt(root,file))
    else if(entry.isFile()) files.push(file)
  }
  return sorted(files)
}
function discover(root){
  const all=filesAt(root,'src')
  if(fs.existsSync(path.join(root,'Examples'))) all.push(...filesAt(root,'Examples'))
  for(const file of all) {
    if(/\.lua$/i.test(file)) throw Error('Use .luau for editable Luau source: '+file)
    if(/\.luau$/i.test(file) && !file.endsWith('.luau')) throw Error('Use lowercase .luau: '+file)
  }
  return sorted(all.filter(file=>file.endsWith('.luau')))
}

// The contract records expected inputs independently of the files present at the next build.
export function createContract(root,name,components) {
  const inputs=discover(root)
  const required=sorted(new Set([...components,...inputs.filter(f=>f.startsWith('src/Components/')).map(f=>f.slice(15,-5))]))
  const contract={name,components:required,inputs}
  fs.writeFileSync(path.join(root,'Project.json'),json(contract),{flag:'wx'})
  return contract
}

// Ignore comments and strings before interpreting require calls. Preserve literal child names.
function tokens(text) {
  const out=[]
  const re=/--\[(=*)\[.*?\]\1\]|--[^\r\n]*|\[(=*)\[.*?\]\2\]|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|`(?:\\.|[^`\\])*`|[a-zA-Z_]\w*|[^\s]/gs
  for(const m of text.matchAll(re)) if(!m[0].startsWith('--')) out.push(m[0])
  return out
}
function dependencies(file,text,name,modules) {
  const t=tokens(text)
  const example=file.startsWith('Examples/')
  const own=file==='src/Library.luau' ? [name] : example ? ['Examples',file.slice(9)] :
    file.endsWith('.client.luau') ? ['Client'] : [name,...file.slice(4,-5).split('/')]
  const aliases=new Map([['script',own]])
  const deps=new Set()
  function resolve(start) {
    let pos=start
    let parts=aliases.get(t[pos++])?.slice()
    if(!parts && t[start]==='game' && t[pos]===':' && t[pos+1]==='GetService' && t[pos+3]?.slice(1,-1)==='ReplicatedStorage'){
      parts=['ReplicatedStorage'];pos+=5
    }
    if(!parts) return
    while(pos<t.length){
      let key
      if(t[pos]==='.' && /^\w+$/.test(t[pos+1])) {key=t[pos+1];pos+=2}
      else if(t[pos]===':' && ['FindFirstChild','WaitForChild'].includes(t[pos+1]) && t[pos+2]==='(' && /^["']/.test(t[pos+3]) && t[pos+4]===')'){
        key=t[pos+3].slice(1,-1);pos+=5
      } else if(t[pos]==='[' && /^["']/.test(t[pos+1]) && t[pos+2]===']') {
        key=t[pos+1].slice(1,-1);pos+=3
      } else break
      if(key==='Parent') parts.pop()
      else parts.push(key)
    }
    if(example && parts[0]==='Examples' && parts[1]===file.slice(9) && parts[2]===name) parts.splice(0,2)
    if(['Client','Examples','ReplicatedStorage'].includes(parts[0]) && parts[1]===name) parts.shift()
    return {parts,pos}
  }
  for(let i=0;i<t.length;i++){
    if(t[i]==='local' && t[i+2]==='='){
      const a=resolve(i+3)
      if(a) aliases.set(t[i+1],a.parts)
      else aliases.delete(t[i+1])
    }
    if(t[i]!=='require'||t[i+1]!=='(')continue
    let pos=i+2
    while(true) {
      const result=resolve(pos)
      if(!result || !['or',')'].includes(t[result.pos])) {
        throw Error(file+': cannot verify require('+t.slice(pos,pos+6).join(' ')+'). Use an explicit local ModuleScript path.')
      }
      const target=result.parts.join('/')
      const dest=modules.get(target)
      if(!dest) throw Error(file+': unresolved require '+target+' (check the source path and capitalization)')
      if(dest===file) throw Error(file+': module requires itself')
      deps.add(dest)
      if(t[result.pos]===')') break
      pos=result.pos+1
    }
  }
  return sorted(deps)
}

export function inspect(root,name) {
  const read=f=>fs.readFileSync(path.join(root,f),'utf8')
  const plan=JSON.parse(read('Project.json'))
  if(plan.name!==name || !Array.isArray(plan.inputs) || !Array.isArray(plan.components)) throw Error('Invalid Project.json for '+name)
  const files=discover(root)
  const expected=new Set([...plan.inputs,'src/Library.luau','src/'+name+'Storage.server.luau'])
  if(!plan.inputs.some(f=>['src/Demo.client.luau','src/MainExample.client.luau'].includes(f))) throw Error('Register a client entry script in Project.json')
  const families=new Set(plan.components)
  if(fs.existsSync(path.join(root,'Selection.json'))){
    for (const [family,ids] of Object.entries(JSON.parse(read('Selection.json')))) {
      if(ids.length) families.add(family)
    }
  }
  const controls=new Set(['Button','Buttons','Checkbox','Switch','Slider','RangeSlider','Section','Dropdown','Input','TextArea','Keybind','Label','ListBox','ColorPicker','Progress','Divider','Segments','IconStrip','Curve','ItemGrid','BarChart','BindTable'])
  for(const file of files) {
    if(file.startsWith('src/Components/')) families.add(file.slice(15,-5))
    if(!file.startsWith('src/') || !file.endsWith('.client.luau')) continue
    const t=tokens(read(file))
    for(let i=0;i<t.length;i++) if(t[i]===':' && /^create[A-Z]/.test(t[i+1]) && ['(','{'].includes(t[i+2])){
      const method=t[i+1].slice(6)
      if(method==='Picker') families.add('ColorPicker')
      else if(method==='Toggle') families.add(files.includes('src/Components/Toggle.luau')?'Toggle':'Switch')
      else if(controls.has(method)) families.add(method)
    }
  }
  if(!families.size) throw Error('Register an implementation for each control in src/Components and Project.json')
  for(const key of families) expected.add('src/Components/'+key+'.luau')
  const missing=sorted(expected).filter(file=>!files.includes(file))
  if(missing.length) throw Error('Missing required Luau source:\n  '+missing.join('\n  '))
  const registered=new Set(plan.inputs)
  const extra=files.filter(file=>!registered.has(file))
  if(extra.length) throw Error('Register new files in Project.json inputs:\n  '+extra.join('\n  '))
  const modules=new Map(), data=new Map(), seen=new Set()
  for(const file of files) {
    const code=read(file)
    if(!code.trim() || !tokens(code).length) throw Error('Empty Luau source: '+file)
    if(seen.has(file.toLowerCase())) throw Error('Duplicate source path '+file)
    seen.add(file.toLowerCase())
    let kind='ModuleScript',target
    if(file==='src/Library.luau') target=name
    else if(file==='src/'+name+'Storage.server.luau') {kind='Script';target=name+'Storage'}
    else if(file==='src/MainExample.client.luau'||file==='src/Demo.client.luau') {
      kind='LocalScript';target=name+path.basename(file,'.client.luau')
    } else if(/^Examples\/[^/]+\.client\.luau$/.test(file)) {
      kind='LocalScript';target='Examples/'+path.basename(file,'.client.luau')
    } else if(/^src\/(?:[a-zA-Z_]\w*\/)+[a-zA-Z_]\w*\.luau$/.test(file)) {
      target=name+'/'+file.slice(4,-5)
    } else throw Error('Unrecognized source location: '+file)
    if(kind==='ModuleScript') {
      if(modules.has(target)) throw Error('Duplicate module '+target)
      modules.set(target,file)
    }
    data.set(file,{code,kind,target})
  }
  for (const target of modules.keys()) {
    const parts=target.split('/')
    for(let i=2;i<parts.length;i++){
      const parent=parts.slice(0,i).join('/')
      if(modules.has(parent)) throw Error('Both a module and a folder use '+parent)
    }
  }
  const entries={}
  for(const [file,{code,kind,target}] of data) {
    const requires=dependencies(file,code,name,modules)
    if(kind==='LocalScript' && !requires.includes('src/Library.luau')) throw Error(file+': link the client to '+name)
    entries[file]={kind,target,requires,sha256:hash(code)}
  }
  const reached=new Set()
  function visit(file){
    if(reached.has(file)) return
    reached.add(file)
    for(const dep of entries[file].requires) visit(dep)
  }
  visit('src/Library.luau')
  for(const [file,{kind}] of data) {
    if(kind==='ModuleScript' && file.startsWith('src/') && !reached.has(file)) throw Error(file+' is disconnected from src/Library.luau')
  }
  const components=Object.fromEntries(files.filter(f=>f.startsWith('src/Components/')).map(f=>[f.slice(15,-5),f]))
  return {data,manifest:{name,components,files:entries}}
}
export function sourceGuide(manifest) {
  const link=f=>'['+f+']('+f+')'
  const rows=['# '+manifest.name+' source index','','This file is generated by build.mjs. Edit the linked Luau files, then rebuild.','',
    '## Components','','| Component | Implementation |','| --- | --- |']
  for(const [name,file] of Object.entries(manifest.components)) rows.push('| '+name+' | '+link(file)+' |')
  rows.push('','## Script references','','| Studio path | Editable source | Direct dependencies |','| --- | --- | --- |')
  for(const [file,e] of Object.entries(manifest.files)) rows.push('| '+e.target+' | '+link(file)+' | '+(e.requires.map(link).join(' · ')||'—')+' |')
  return rows.join('\n')+'\n'
}

