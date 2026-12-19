// Build-time filtering of the kit's own sources. Never rewrites caller scripts.
import path from 'node:path'
export function readCatalog(lua) {
  const families = {}
  for (const [,name,list] of lua.matchAll(/^\s*(\w+) = table\.freeze\(\{("[^\n]+)\}\),/gm))
    families[name]=JSON.parse('['+list+']')
  if (!families.Checkbox || !families.Section) throw Error('Missing variant catalog')
  families.RangeSlider=families.Slider
  return families
}

export function selectTypes(spec,catalog) {
  const selected = Object.fromEntries(Object.keys(catalog).map(k=>[k,[]]))
  if (!spec.trim()) throw Error('Supply Family=1,2 separated by semicolons')
  for (const pair of spec.split(';')) {
    const m=/^([A-Za-z]+)=(\d+(?:,\d+)*)$/.exec(pair.trim())
    if (!m) throw Error('Invalid variant list '+pair)
    const family=m[1]==='Toggle'?'Checkbox':m[1]
    if (!Object.hasOwn(catalog,family)) throw Error('Unknown family '+family)
    for (const id of m[2].split(',').map(Number)) {
      if (!catalog[family][id-1]) throw Error('Unknown '+family+' type '+id)
      if (!selected[family].includes(id)) selected[family].push(id)
    }
  }
  // Declaration order matters. The first retained ID is the project default.
  return selected
}

// Extract a known if/elseif chain at one indentation level. Keep the original
// guards for shared code. Abort on drift instead of silently pruning the wrong block.
function branches(text,first,groups,ids,indent='\t') {
  const lines=text.split('\n')
  let start=lines.indexOf(indent+first)
  if (start<0) throw Error('Expected branch '+first)
  const parts=[]
  let end=start
  for (;end<lines.length;end++) {
    const line=lines[end]
    if(line===indent+'end') break
    if (end===start || line.startsWith(indent+'elseif ') || line===indent+'else') {
      parts.push([line])
      if (line.endsWith(' end')) {
        parts.at(-1)[0]=line.slice(0,-4)
        break
      }
    } else parts.at(-1).push(line)
  }
  if (end===lines.length || parts.length!==groups.length) throw Error('Branch mismatch '+first)
  const kept=parts.filter((_,i)=>groups[i].some(n=>ids.includes(n)))
  let replacement=''
  if (kept.length) {
    replacement=kept.flat().join('\n').replace(/^\s*elseif /,indent+'if ')
      .replace(/^\s*else\n/,indent+'if n==12 then\n')+'\n'+indent+'end'
  }
  lines.splice(start,end-start+1,replacement)
  return lines.join('\n')
}

export function reduceSource(file,text,selection,catalog,popupId) {
  if(file.endsWith('PickerPopup.luau') && (selection || popupId!==undefined)){
    const id=popupId??1
    const names=JSON.parse('['+text.match(/View\.names=table\.freeze\(\{([^}]+)\}/)[1]+']')
    if(!Number.isInteger(id)||!names[id-1]) throw Error('Invalid picker popup')
    // Retain the stable ID and the chosen menu only. The shared editor and
    // layout order are independent of the presentation around the picker.
    const reduced=text.replace(/View\.names=table\.freeze\(\{[^}]+\}\)/,'View.names=table.freeze({['+id+']='+JSON.stringify(names[id-1])+'})')
      .replace('View.default=1','View.default='+id)
      .replace(/^\t-- popup (\d+)\n([\s\S]*?)^\t-- end popup\n/gm,(_,n,body)=>Number(n)===id?body:'')
    if(id===1) return reduced.replace(/\tif id==1 then return end[\s\S]*?\nend\nreturn table.freeze\(View\)/,'\treturn\nend\nreturn table.freeze(View)')
    return reduced
  }
  if (!selection) return text
  // The public catalog stays sparse. Keep only the geometry a selected
  // treatment reuses, without exposing that base ID to application code.
  const finishes=new Set()
  const geometry=Object.fromEntries(Object.entries(selection).map(([kind,ids])=>{
    const extra={Checkbox:[1,2],Switch:[3,2],Slider:[4,2],RangeSlider:[4,2],Dropdown:[7,1],Button:[1,4],Input:[1,2],ColorPicker:[1,2],Section:[1,1,1,1]}
    const limit=catalog[kind].length-10-(extra[kind]?.length??0)
    const base=ids.map(id=>{
      if(id<=limit || kind==='Divider' || kind==='Keybind') return id
      if(id>limit+10 && extra[kind]) return extra[kind][id-limit-11]
      finishes.add(id-limit)
      return kind==='Section'?1:1+(id-limit-1)%limit
    })
    return [kind,Array.from(new Set(base))]
  }))
  const v=file.endsWith('Variants.luau')?selection:geometry, single=(from,to)=>Array.from({length:to-from+1},(_,i)=>[from+i])
  const fields=[...v.Input,...v.Dropdown],tracks=[...v.Slider,...v.RangeSlider]
  const table=(name)=>'{'+v[name].map(n=>'['+n+']='+JSON.stringify(catalog[name][n-1])).join(', ')+'}'
  switch(file.split(path.sep).join('/')) {
    case 'Modules/Variants.luau': {
      const defaults=Object.entries(v).filter(([,ids])=>ids.length).map(([key,ids])=>key+' = '+ids[0])
      const configured='local projectDefaults = table.freeze({'+defaults.join(', ')+'})'
      if (!text.includes('local projectDefaults = table.freeze({})')) throw Error('Missing project default table')
      return text.replace('local projectDefaults = table.freeze({})',configured).replace(/^(\s*)(\w+) = table\.freeze\(\{"[^\n]+\}\),/gm,(_,pad,key)=>pad+key+' = table.freeze('+table(key)+'),')
        .replace('catalog.RangeSlider = catalog.Slider','catalog.RangeSlider = table.freeze('+table('RangeSlider')+')')
        .replace('index >= 1 and index <= #names','names[index] ~= nil')
        .replace('"use an integer from 1 to " .. #names','"type excluded from this build. Check Selection.json"')
    }
    case 'Views/Finishes.luau':
      return branches(text,'if n==1 then',single(1,10),Array.from(finishes))
    case 'Views/Marks.luau':
      if (!v.Checkbox.length && !v.Switch.length) return 'return {}\n'
      if (!v.Checkbox.length) text=text.replace(/function Marks\.checkbox[^]*?\nend\n/,'')
      else text=branches(text,'if n <= 3 then',[[1,2,3],[4,5,6,10],[7,8],[9],[11],[12]],v.Checkbox)
      if (!v.Switch.length) text=text.replace(/function Marks\.switch[^]*?\nend\n/,'')
      else text=branches(text,'if n==5 then',[[5],[6],[8],[9],[10]],v.Switch)
      return text
    case 'Views/Skins.luau':
      { const i=text.indexOf('function Skins.section')
        text=branches(text.slice(0,i),'if n==2 then',single(2,12),fields)+branches(text.slice(i),'if n==2 then',single(2,20),v.Section) }
      text=branches(text,'if n==3 then ui:outline(box,"PrimaryColor")',[[3],[6],[7],[8],[10],[11],[12]],v.Button)
      return text
    case 'Views/ColorPicker.luau':
      text=branches(text,'if n==4 then',[[4]],v.ColorPicker)
      text=branches(text,'if n==3 then',[[3],[5]],v.ColorPicker)
      text=branches(text,'if n==5 then',[[5],[6]],v.ColorPicker)
      if(!v.ColorPicker.includes(6)) {
        text=branches(text,'if n==6 then',[[6]],[])
          .replace(/if n==6 then onChange\([^\n]+? else (onChange\([^\n]+?\)) end/g,'$1')
          .replace(/\t\tif n==6 then\n[^]*?\t\telse\n([^]*?)\t\tend\n\tend\nend\nreturn View/,'$1\tend\nend\nreturn View')
      }
      return text
    case 'Views/Slider.luau':
      text=branches(text,'if n==3 then',[[3],[5]],tracks,'\t\t')
      text=branches(text,'if Control.type==23 then',[[23],[4,11],[6],[2],[9],[10]],[...tracks,...[...selection.Slider,...selection.RangeSlider].filter(n=>n===23)],'\t\t')
      return text
    case 'Components/Progress.luau':
      return branches(text,'if n==2 or n==5 or n==6 or n==8 then',[[2,5,6,8],[3],[7]],v.Progress)
    case 'Components/Divider.luau':
      text=branches(text,'if n==7 then',single(7,16),v.Divider,'\t\t')
      text=branches(text,'if n==4 or n==6 then',[[4,6]],v.Divider)
      return branches(text,'if n==2 then',[[2],[3],[5]],v.Divider)
    default: return text
  }
}

// The focused sample exercises only the selected families. Defaults belong
// to the generated library so every LocalScript gets the same result.
export function focusedExample(selection) {
  const lines=[
    '-- The first ID in each selected family is the module default. Omit type to inherit it.',
    '-- Use UI.defaultTypes to inspect defaults. UI.types lists the IDs retained by this build.',
    '-- Stable IDs let profile values follow controls even when their labels change.',
    'local UI = require(script:FindFirstChild("Leny") or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))',
    'local window = UI.new({title = "User Interface", settingsTab = false})',
    'local page = window:createTab({text="Interface",icon="grid"}):createSubTab({text="General"})',
    'local controls = page:createSection({text="Controls",id="controls"})'
  ]
  if(selection.BindTable?.length) lines.push('window:bindKey({id="shortcut",text="Preview",default="B"})')
  const samples={
    Segments:'text="Segment selectors",items={"Near","Mid","Far"}',
    IconStrip:'text="Icon strips",items={"grid","eye","sun","camera"}',
    Curve:'text="Curve editors"',
    ItemGrid:'text="Item grids",items={{id="Mint",group="Cool",color=Color3.fromHex("69D8B8")},{id="Ice",group="Cool",color=Color3.fromHex("80AFFF")},{id="Rose",group="Warm",color=Color3.fromHex("F18FA3")},{id="Honey",group="Warm",color=Color3.fromHex("F6C887")},"Slate","Pearl","Ocean"}',
    BarChart:'text="Bar charts",items={{id="A",value=31},{id="B",value=62},{id="C",value=40},{id="D",value=85}}',
    BindTable:'text="Shortcut tables"', Keybind:'text="Shortcut",default="K"',

    Checkbox:'text="Enabled",state=true', Switch:'text="Preview",state=true',
    Slider:'text="Level",default=60,suffix="%"',RangeSlider:'text="Range",default={15,85}',
    Dropdown:'text="Quality",list={"Low","Medium","High"},default="High"',
    Button:'text="Apply",callback=function() window:notify({text="Applied"}) end',
    ColorPicker:'text="Accent",key="PrimaryColor"',Input:'text="Title",placeholder="Type here"',
    Progress:'text="Progress",default=65',Divider:''
  }
  let count=0
  for(const [family,body] of Object.entries(samples)){
    if(!selection[family]?.length) continue
    lines.push('controls:create'+family+'({id="example.'+family+'"'+(body?','+body:'')+'})')
    count++
  }
  if(!count)lines.push('controls:createLabel({text="Section preview"})')
  lines.push('window:mount()','')
  return lines.join('\n')
}
