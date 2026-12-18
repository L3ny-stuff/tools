// Run node build.mjs in the project directory after a source edit.
import fs from 'node:fs'
import {fileURLToPath} from 'node:url'
process.chdir(fileURLToPath(new URL('.', import.meta.url)))
import {inspect, json, sourceGuide, filesAt} from './sources.mjs'
import {bundle} from './package.mjs'
const name = '__NAME__'
const {data,manifest}=inspect('.',name)
const check=process.argv.includes('--check')
const pack=process.argv.includes('--package')
const examples=process.argv.includes('--examples') || fs.existsSync(name+'Examples.rbxmx')
const read=file=>data.get(file).code
// Literal choices in the two entry scripts can be verified before export.
// The client validates computed indices at construction, before flag registration.
if (fs.existsSync('Selection.json')) {
  const allowed=JSON.parse(fs.readFileSync('Selection.json','utf8'))
  for (const file of ['src/MainExample.client.luau','src/Demo.client.luau']) {
    if (!fs.existsSync(file)) continue
    const text=fs.readFileSync(file,'utf8').replace(/--[^\n]*/g,'')
    for (const [,method,body] of text.matchAll(/:create(\w+)\s*\(\s*\{([^{}]*)\}/gs)) {
      const literal=/\btype\s*=\s*(\d+)\s*(?=,|$)/.exec(body)
      if (!literal) continue
      const family=method==='Picker'?'ColorPicker':method==='Toggle'?(/style\s*=\s*["']Switch/.test(body)?'Switch':'Checkbox'):method
      if (allowed[family] && !allowed[family].includes(+literal[1]))
        throw Error(file+' uses excluded '+family+' type '+literal[1]+'. Regenerate with an expanded --only list.')
    }
  }
}
let ref = 0
function item(type, title, code, children='', disabled=false) {
  const id = 'RBX' + (++ref).toString(16).padStart(32,'0')
  const escaped = title.replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;')
  let properties = '<string name="Name">' + escaped + '</string>'
  if (code != null) {
    properties += '<ProtectedString name="Source"><![CDATA[' + code.replaceAll(']]>',']]]]><![CDATA[>') + ']]></ProtectedString>'
  }
  if (type === 'LocalScript' || type === 'Script') properties += '<bool name="Disabled">' + disabled + '</bool>'
  return '<Item class="' + type + '" referent="' + id + '"><Properties>' + properties + '</Properties>' + children + '</Item>\n'
}
// Compile every registered module, including nested folders, into the same Studio hierarchy.
const byFolder=new Map()
for(const [file,v] of data) {
  if(!file.startsWith('src/')||v.kind!=='ModuleScript'||file==='src/Library.luau') continue
  const parts=file.slice(4,-5).split('/')
  let group=byFolder
  for(const part of parts.slice(0,-1)){
    if(!group.has(part)) group.set(part,new Map())
    group=group.get(part)
  }
  group.set(parts.at(-1),file)
}
function compile(folder) {
  return [...folder.keys()].sort().map(label=>{
    const value=folder.get(label)
    return typeof value==='string' ? item('ModuleScript',label,read(value)) : item('Folder',label,null,compile(value))
  }).join('')
}
const library=item('ModuleScript',name,read('src/Library.luau'),compile(byFolder))
const storage=item('Script',name+'Storage',read('src/'+name+'Storage.server.luau'))
const models=[['',library],['Storage',storage]]
for(const key of ['MainExample','Demo']) {
  const file='src/'+key+'.client.luau'
  if(data.has(file)) models.push([key,item('LocalScript',name+key,read(file),library)])
}
if(examples) {
  const samples=[...data].filter(([file,entry])=>file.startsWith('Examples/') && entry.kind==='LocalScript')
    .map(([file,entry])=>{
      const label=entry.target.slice(9)
      return item('LocalScript',label===name ? label+' sample' : label,read(file),'',true)
    })
  if(!samples.length) throw Error('No examples are registered for this project.')
  models.push(['Examples',item('Folder',name+'Examples',null,library+samples.join(''))])
}
const outputs=new Map([['Sources.json',json(manifest)],['Sources.md',sourceGuide(manifest)]])
for (const [suffix, body] of models) {
  const xml = '<roblox version="4" xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">\n<External>null</External><External>nil</External>\n' + body + '</roblox>\n'
  outputs.set(name+suffix+'.rbxmx',xml)
}
// Check every target before packaging. A failed source check never changes the last good models.
for(const [file,body] of outputs) {
  if(!check) fs.writeFileSync(file,body)
  if(!fs.existsSync(file)||fs.readFileSync(file,'utf8')!==body) throw Error('Missing or stale '+file+' — run node build.mjs')
}
if(pack || (!check && fs.existsSync(name+'-Source.zip'))) {
  const files=new Set(['build.mjs','package.mjs','sources.mjs','Project.json',...data.keys(),...outputs.keys()])
  for(const file of ['Selection.json','README.md','AGENTS.md','AI-GUIDE.md','Components.md','Flow.md','Variants.md','Examples/README.md',name+'-Studio.jpg']) {
    if(fs.existsSync(file)) files.add(file)
  }
  for(const dir of ['Documentation','Tests','Previews']) if(fs.existsSync(dir)) {
    for(const file of filesAt('.',dir)) if(/\.(?:luau|json|md|jpg|png|mjs)$/i.test(file)) files.add(file)
  }
  bundle(name,[...files].sort())
}
console.log((check?'Verified ':'Built ')+name+' · '+data.size+' Luau files · '+Object.keys(manifest.components).length+' component modules · '+models.length+' Studio models')

