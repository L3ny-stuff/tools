// Regenerate release models only. User projects are never touched.
import path from 'node:path'
import fs from 'node:fs'
import os from 'node:os'
import {execFileSync} from 'node:child_process'
import {fileURLToPath} from 'node:url'

const kit=fileURLToPath(new URL('../',import.meta.url))
const tmp=fs.mkdtempSync(path.join(os.tmpdir(),'Leny-examples-'))
try {
  for(const mode of ['gallery','showcase']){
    const parent=path.join(tmp,mode)
    execFileSync(process.execPath,[path.join(kit,'Tools/create.mjs'),'Leny','--'+mode,'--out',parent])
    const get=file=>fs.readFileSync(path.join(parent,'Leny',file+'.rbxmx'),'utf8')
    const save=(name,contents)=>fs.writeFileSync(path.join(kit,'Examples',name+'.rbxmx'),contents)
    if(mode==='gallery'){
      // The release ships the authored library and examples. Project answers
      // (for example, omitting Settings) belong only to generated projects.
      const src=path.join(parent,'Leny','src')
      fs.cpSync(path.join(kit,'Framework'),src,{recursive:true})
      fs.copyFileSync(path.join(kit,'Examples','MainExample.client.luau'),path.join(src,'MainExample.client.luau'))
      fs.copyFileSync(path.join(kit,'Examples','Gallery.client.luau'),path.join(src,'Demo.client.luau'))
      execFileSync(process.execPath,['build.mjs','--examples'],{cwd:path.join(parent,'Leny')})
      save('LenyExamples',get('LenyExamples'))
      save('LenyMainExample',get('LenyMainExample'))
      const demoPath=path.join(parent,'Leny','src','Demo.client.luau')
      const old=fs.readFileSync(demoPath)
      fs.writeFileSync(demoPath,fs.readFileSync(path.join(kit,'Examples','Components','Console.client.luau')))
      execFileSync(process.execPath,['build.mjs'],{cwd:path.join(parent,'Leny')})
      save('LenyConsole',get('LenyDemo').replace('name="Name">LenyDemo</string>','name="Name">LenyConsole</string>'))
      fs.writeFileSync(demoPath,old)
      execFileSync(process.execPath,['build.mjs'],{cwd:path.join(parent,'Leny')})
      save('LenyGallery',get('LenyDemo').replace('name="Name">LenyDemo</string>','name="Name">LenyGallery</string>'))
      for (const name of ['Leny','LenyStorage'])fs.writeFileSync(path.join(kit,name+'.rbxmx'),get(name))
    } else save('LenyDesignShowcase',get('LenyDemo'))
  }
} finally { fs.rmSync(tmp,{recursive:true,force:true}) }
console.log('Rebuilt library, optional storage, four standalone examples and the component folder.')
