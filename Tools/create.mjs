import {createContract,filesAt} from '../Templates/sources.mjs'
// Pass the developer’s library name as the first argument.
import {randomInt} from 'node:crypto'
import {writeProjectDocs} from './projectDocs.mjs'
import fs from 'node:fs'
import {readCatalog, selectTypes, reduceSource, focusedExample} from './select.mjs'
import path from 'node:path'
import {fileURLToPath} from 'node:url'
import {execFileSync} from 'node:child_process'

const root = fileURLToPath(new URL('../', import.meta.url))
// Resolve --out from the caller's workspace, even if this script is in a temporary checkout.
const [name, ...args] = process.argv.slice(2)
function choiceFlag(yes,no) {
  const flags=args.filter(arg=>arg===yes || arg===no)
  if (flags.length>1) {
    console.error('Specify only one of '+yes+' or '+no+'.')
    process.exit(1)
  }
  if (!flags.length) return
  args.splice(args.indexOf(flags[0]),1)
  return flags[0]===yes?'included':'excluded'
}
let mobile=choiceFlag('--mobile','--desktop-only')
let settings=choiceFlag('--settings','--no-settings')
let profiles=choiceFlag('--profiles','--no-profiles')
let components=choiceFlag('--components','--no-components')
let themes=choiceFlag('--themes','--no-themes')
if(themes==='included' && settings==='excluded') throw Error('--themes requires Settings')
if(themes==='included') settings='included'
async function askChoices() {
  if (mobile && settings && profiles && components && (settings==="excluded" || themes)) return
  const interactive=process.stdin.isTTY && process.stdout.isTTY
  const prompt=interactive ? (await import('node:readline/promises')).createInterface({
    input:process.stdin,output:process.stdout
  }) : null
  async function ask(question,flags) {
    if (!prompt) {
      console.warn(question+' Scope pending. Use '+flags+' for unattended generation.')
      return 'pending'
    }
    for (;;) {
      const reply=(await prompt.question(question+' [y/n] ')).trim().toLowerCase()
      if (['y','yes'].includes(reply)) return 'included'
      if (['n','no'].includes(reply)) return 'excluded'
      console.log('Enter yes or no.')
    }
  }
  try {
    mobile ??= await ask('Would you like me to add and test mobile compatibility for phones and tablets?','--mobile or --desktop-only')
    settings ??= await ask('Would you like a Settings tab for appearance, window behavior and shortcuts?','--settings or --no-settings')
    profiles ??= await ask('Would you like a separate Profiles tab for saving and loading configurations?','--profiles or --no-profiles')
    components ??= await ask('Would you like a Components tab to review all the control styles together and decide what to keep or redesign?','--components or --no-components')
    if(settings==='included') themes ??= await ask('Would you like 10 color themes, including the original design as the default?','--themes or --no-themes')
  } finally {
    prompt?.close()
  }
}
const menu = args.indexOf('--picker-popup')
const popupId = menu<0 ? undefined : Number(args.splice(menu,2)[1])
const pick = args.indexOf('--only')
const subset = pick<0 ? null : args.splice(pick,2)[1] || ''
const mode = args.length && args[0] !== '--out' ? args.shift() : '--default'
const hasOutput = args.length === 2 && args[0] === '--out' && args[1].trim().length > 0 && !args[1].startsWith('--')
if (!/^[A-Za-z][A-Za-z0-9_]{0,29}$/.test(name || '') ||
    /^(con|prn|aux|nul|com[0-9]|lpt[0-9])$/i.test(name) ||
    !['--default','--leny','--dashboard','--showcase','--gallery'].includes(mode) || (mode==='--gallery' && subset!==null) ||
    (menu>=0 && (!Number.isInteger(popupId) || popupId<1 || popupId>13 || mode==='--gallery' || mode==='--leny')) || (args.length && !hasOutput)) {
  console.error('Usage: node Tools/create.mjs <LibraryName> [--mobile | --desktop-only] [--settings | --no-settings] [--profiles | --no-profiles] [--components | --no-components] [--themes | --no-themes] [--leny | --dashboard | --showcase | --gallery] [--only "Checkbox=1;ColorPicker=2,4"] [--picker-popup 1..13] [--out directory]. Start with a letter. Use 1–30 letters, digits or underscores and avoid reserved device names.')
  process.exit(1)
}
const parent = hasOutput ? path.resolve(args[1]) : path.join(root, 'Build')
const target = path.join(parent, name)
const full = mode === '--leny'
const showcase = mode === '--showcase'
const dashboard = mode === '--dashboard'
const read = (...parts) => fs.readFileSync(path.join(root,...parts),'utf8')
const source = path.join(root,'Framework')
const catalog = readCatalog(read('Framework','Modules','Variants.luau'))
// Ordinary projects inherit one design per family. Only the explicitly requested
// Leny comparison starters retain the complete developer catalog.
const compare = subset===null && (full || mode==='--gallery')
const selection = compare ? null : selectTypes(subset ?? Object.keys(catalog).map(f=>f+'=1').join(';'),catalog)
const template = file => fs.readFileSync(path.join(root,'Templates', file),'utf8').replaceAll('__NAME__', name)
  .replaceAll('__REVIEW_SCOPE__',reviewScope).replaceAll('__THEMES_SCOPE__',themesScope)
  .replaceAll('__PROFILES_SCOPE__',profilesScope).replaceAll('__SETTINGS_SCOPE__',settingsScope)
  .replaceAll('__MOBILE_SCOPE__',scope).replaceAll('__MOBILE_CHOICE__',mobile)
const required=JSON.parse(read('Templates','FrameworkFiles.json'))
const sources=filesAt(root,'Framework').filter(f=>f.endsWith('.luau')).map(f=>f.slice('Framework/'.length))
for(const file of required) if(!sources.includes(file)) throw Error('DevKit source is missing: Framework/'+file)
if (fs.existsSync(target)) {
  console.error('Project already exists at '+target+'. Choose a new name or run node build.mjs inside that project.')
  process.exit(1)
}
await askChoices()
function applyProfiles(code) {
  if (profiles==='included') {
    if (!code.includes(':createProfiles(')) {
      code=code.replace(/^([ \t]*)(\w+):mount\(\)/m,'$1$2:createProfiles()\n$1$2:mount()')
    }
    if ((code.match(/:createProfiles\(/g)||[]).length!==1) throw Error('Expected one Profiles page')
    return code
  }
  // Preserve the storage API and gallery state without a dedicated navigation page.
  return code.replace(/(local \w+\s*=\s*)(\w+):createProfiles\([^\n]*\)/g,'$1$2.SaveManager')
    .replace(/^[ \t]*\w+:createProfiles\([^\n]*\)\n/gm,'')
    .replace(/local Help = Journal:createSection[^]*?(?=Window:mount\(\))/,'')
    .replace('Create profiles once before mounting the window.','Use SaveManager for profile operations.')
    .replace('-- 5. Add profile management and mount once','-- 5. Mount once')
}
const profilesScope={
  included:'Included. Create one Profiles tab before mounting.',
  excluded:'Excluded. Retain the profile API without a dedicated tab.',
  pending:'Pending. Check the reference and confirm the choice before adding a tab.'
}[profiles]
const reviewScope=components==='included'?'Included. Review every project control in context.':
  components==='excluded'?'Hidden. Keep the review out of the application.':'Pending. Ask whether to show the review tab.'
const themesScope=settings==='excluded'?'Outside scope.':themes==='included'?'Ten palettes include Default, Light, Midnight and seven chosen at project creation.':
  themes==='excluded'?'Use manual colors and reset only.':'Pending. Confirm whether to include presets.'
function projectSource(file,code) {
  if(file==='Library.luau') return settingsDefaults(code)
  if(file==='Modules/DesignProfile.luau' && components==='included') {
    // The temporary review uses a reserved namespace. Exclude its style overrides too.
    return code.replace('\treturn data\nend', [
      '\tfor id in pairs(data.elements) do',
      '\t\tif id:match("^designReview%.") or id:match("^section/designReview%.") then data.elements[id]=nil end',
      '\tend','\treturn data','end'
    ].join('\n'))
  }
  if(file==='Themes/Presets.luau' && themes==='included') {
    const pool=[...code.matchAll(/^\s*\["([^"]+)"\]\s*=\s*\{"[A-Fa-f0-9]{6}"/gm)]
      .map(match=>match[1]).filter(n=>!['Default','Light','Midnight'].includes(n))
    const names=['Default','Light','Midnight']
    if(new Set(pool).size!==pool.length || pool.length<7) throw Error('Expected seven or more distinct color palettes')
    // Sample once at project creation. Rebuilding or loading a profile must never reshuffle this list.
    while(names.length<10) names.push(...pool.splice(randomInt(pool.length),1))
    const row=(label,items)=>'\t{text="'+label+'",values={'+items.map(n=>JSON.stringify(n)).join(',')+'}},'
    return code.replace(/Presets\.pages = \{[\s\S]*?\n\}/,
      ['Presets.pages = {',row('Core',names.slice(0,5)),row('More',names.slice(5)),'}'].join('\n'))
  }
  if(file==='Components/Settings.luau' && themes!=='included') {
    // Keep the palette editor and reset action. Omit preset browsing and the cycle shortcut.
    return code.replace(/local presets = section\(window, page, 1, "Theme"\)[\s\S]*?(?=local surfaces = section)/,
      'local editor = section(window, page, 1, "Theme")\n\teditor:createLabel({text="Custom colors"})\n\t')
      .replace('if key == nil then key = "P" end','if key == nil then key = false end')
  }
  return code
}
function entryScript(source) {
  const app=applyProfiles(applySettings(source))
  if(components!=='included') return app
  const owner=app.match(/local (\w+)\s*=\s*\w+\.new\(\{/)[1]
  const families=selection || Object.fromEntries(Object.keys(catalog).map(k=>[k,[1]]))
  const review=focusedExample(families).split('\n').filter(s=>s.startsWith('controls:create'))
    .map((line,i)=>line.replace('controls:',i%2?'right:':'left:').replace('id="example.','save=false,id="designReview.')
      .replace('key="PrimaryColor"','default=Color3.fromHex("5480F8")').replace('window:notify(',owner+':notify('))
  if(!selection || subset===null) review.push(
    'right:createLabel({text="Secondary information"})',
    'right:createParagraph({text="Check labels, actions and selected states in the current palette."})',
    'left:createTextArea({text="Notes",id="designReview.notes",save=false,placeholder="Write a note",height=72})',
    'left:createListBox({text="List",id="designReview.list",save=false,values={"North","South","West"},default="North",rows=3})',
    'right:createDataTable({text="Table",id="designReview.table",save=false,columns={"Color","Count"},values={{"Blue","3"},{"Green","5"}},default="Blue",rows=2})',
    'right:createDisclosure({text="More options",id="designReview.more",rows={{kind="Slider",text="Amount",flag="designReview.amount",save=false,default=50}}})',
    'right:createButtons({id="designReview.actions",buttons={{text="Try",callback=function() '+owner+':notify({text="Ready"}) end},{text="Dismiss",callback=function() end}}})',
    'right:createButtonColumn({id="designReview.column",buttons={{text="Test message",callback=function() '+owner+':notify({text="Ready"}) end}}})')
  const block=[
    '-- Optional design review. Keep these sample values out of user profiles.',
    'do','\tlocal review = '+owner+':createTab({text="Component review",icon="grid"})',
    '\tlocal left = review:createSection({text="Controls",id="designReview.left"})',
    '\tlocal right = review:createSection({text="Interaction",id="designReview.right",position="Right"})',
    ...review.map(s=>'\t'+s),'end',''
  ].join('\n')
  return app.replace(/^([ \t]*)(\w+):mount\(\)/m,block+'$1$2:mount()')
}
const settingsScope={
  included: 'Included. Use one Settings tab with General and Appearance.',
  excluded: 'Excluded. Keep the Settings tab and its shortcuts out of the application.',
  pending: 'Pending. Ask the user before including a Settings tab.'
}[settings]
const includeSettings=settings==='included'
// Apply the choice to generated windows while preserving explicit overrides.
function settingsDefaults(code) {
  return code.replace('self.settingsTab = options.settingsTab ~= false',
      'self.settingsTab = options.settingsTab '+(includeSettings?'~= false':'== true'))
    .replace('self.appearanceSettings = options.appearanceSettings == true',
      'self.appearanceSettings = self.settingsTab and options.appearanceSettings ~= false\n\tif options.saveDesign==nil then self.saveDesign=self.appearanceSettings end')
}
function applySettings(code) {
  const value=String(includeSettings)
  code=code.replace(/\b(settingsTab|appearanceSettings)\s*=\s*(true|false),?\s*/g,'')
    .replace(/^\s*-- Add the grouped appearance pages to Settings\.\s*$/gm,'')
    .replace(/(\b\w+\.new\(\{)/, '$1\n\tsettingsTab = '+value+', appearanceSettings = '+value+',')
  if(!includeSettings) code=code
    .replace(/^\tif window\.settingsTab and window\.appearanceSettings then\r?\n\t\t[^\n]*"gallery\.subtabSettings"[^\n]*\n\tend\r?\n/m,'')
    .replace(/-- Shortcuts navigate to the actual settings pages[\s\S]*?\n\}\}\)\n/,'')
    .replace(/^-- Settings > Appearance.*\n/gm,'')
    .replace(/ -- Enable this in Settings.*$/gm,'')
    .replace(/^\s*-- Turn the floating panel on in Settings.*$/gm,'')
    .replace(' Settings owns the editable shortcut row.','')
  return code
}
const scope = {
  included: 'Included. Build and test phone and tablet support.',
  excluded: 'Desktop only. Skip mobile adaptations and touch tests.',
  pending: 'Pending. Ask the user before adding or testing mobile support.'
}[mobile]
fs.mkdirSync(parent, {recursive:true})
fs.mkdirSync(target)
{
  // Keep the Leny/1 file format. Give each project its own storage names.
  const copySource = (from, to) => {
    const data = reduceSource(from,fs.readFileSync(path.join(source, from), 'utf8').replaceAll('\r\n','\n'),selection,catalog,popupId)
      .replaceAll('LenyProfileStorage', name + 'ProfileStorage')
      .replaceAll('LenyProfiles_v1', name + 'Profiles_v1')
      .replaceAll('LenyStorage.server.luau', name + 'Storage.server.luau')
      .replaceAll('options.folderName or "Leny"', 'options.folderName or "' + name + '"')
      .replaceAll('options.title or options.name or "Leny"', 'options.title or options.name or "' + name + '"')
      .replaceAll('options.name or "Leny"', 'options.name or "' + name + '"')
    fs.mkdirSync(path.dirname(path.join(target,'src',to)),{recursive:true})
    fs.writeFileSync(path.join(target, 'src', to), projectSource(from,data), {flag:'wx'})
  }
  fs.mkdirSync(path.join(target,'src'))
  for(const file of sources){
    const dest=file==='LenyStorage.server.luau' ? name+'Storage.server.luau' : file
    copySource(file,dest)
  }
  // Copy the working examples into the project using its own library name.
  const adapt = source => name==='Leny' ? source : source.replaceAll('"Leny"', '"'+name+'"')
    .replaceAll('Leny.rbxmx', name+'.rbxmx')
    .replaceAll('LenyShowcase', name+'Showcase')
    .replaceAll('LenyMainExample', name+'MainExample')
    .replaceAll('title = "User Interface"', 'title = "'+name+'"')
    .replaceAll('local Leny = require(', 'local UI = require(')
    .replaceAll('LenyExample', name+'Example')
    .replaceAll('LenyGallery', name+'Gallery')
    .replaceAll('LenyPageHolders', name+'PageHolders')
    .replaceAll('LenyEffects', name+'Effects')
    .replace(/\bLeny\.(new|types|defaultTypes|animations|subtabStyles|layoutPresets|headerOrders|pickerOrders|pickerPopupTypes|registerLayout|hasLayout)\b/g, 'UI.$1')
    .replaceAll('LenyStorage.rbxmx', name+'Storage.rbxmx')
    .replaceAll('LenyStorage.server.luau', name+'Storage.server.luau')
    .replaceAll('**Leny**', '**'+name+'**')
  const mainExample=compare ? read('Examples','MainExample.client.luau')
    : subset!==null ? focusedExample(selection) : template('Demo.client.luau')
  for (const file of ['Demo.client.luau','build.mjs','README.md','AGENTS.md']) {
    let content = template(file).replaceAll('../Examples/Components/', 'Examples/')
      .replaceAll('../Documentation/Flow.md', 'Flow.md')
    if (mode==='--default' && selection && file==='Demo.client.luau') content=adapt(mainExample)
    if (mode==='--gallery' && file==='Demo.client.luau') content=adapt(read('Examples','Gallery.client.luau'))
    if (showcase && file === 'Demo.client.luau') content = adapt(read('Examples','DesignShowcase.client.luau'))
    if (dashboard && file === 'Demo.client.luau') content = template('Dashboard.client.luau')
    if (full && file === 'Demo.client.luau') continue
    if(file==='Demo.client.luau') content=entryScript(content)
    if(file==='README.md' && selection){
      content+='\nColor picker popup design **'+(popupId??1)+'** is the default and only enabled menu in this build.\n'
      const fields=Object.entries(selection).filter(([,ids])=>ids.length)
      content+='\n## Selected defaults\n\nThe first ID in each family is the default for new windows. See [available designs](Variants.md) for names and examples.\n\n| Family | Default type | Enabled types |\n| --- | ---: | --- |\n'
      for(const [key,ids] of fields) content+='| '+key+' | '+ids[0]+' | '+ids.join(', ')+' |\n'
    }
    fs.writeFileSync(path.join(target,file==='Demo.client.luau'?'src/'+file:file),content,{flag:'wx'})
  }
  if(selection) fs.writeFileSync(path.join(target,'Selection.json'),JSON.stringify(selection,null,2)+'\n')
  const writeSample = (file, value) => fs.writeFileSync(path.join(target,file),adapt(value),{flag:'wx'})
  writeSample('src/MainExample.client.luau',entryScript(mainExample))
  fs.mkdirSync(path.join(target,'Tests'))
  for(const file of ['compare.mjs','compare.test.mjs','motion.mjs','motion.test.mjs','typography.mjs','StudioFidelity.luau','ReferenceSpec.json','StudioControlInput.luau','StudioRenderers.luau','StudioEditing.luau','StudioVisibility.luau']){
    fs.copyFileSync(path.join(root,'Tools',file),path.join(target,'Tests',file))
  }
  fs.copyFileSync(path.join(root,'Documentation','VisualFidelity.md'),path.join(target,'Tests','VisualFidelity.md'))
  fs.copyFileSync(path.join(root,'Documentation','Motion.md'),path.join(target,'Tests','Motion.md'))
  // Ship a single test runner. The benchmark and project use the same drag checks.
  const dragCheck=read('Tools','StudioWindowDrag.luau')
  const mobileCheck=read('Tools','StudioMobileControls.luau')
  const runner=template('StudioCheck.luau').replace('require(script.Parent.StudioWindowDrag)',
    () => '(function()\n'+dragCheck.trimEnd()+'\nend)()')
    .replace('require(script.Parent.StudioMobileControls)',
      () => '(function()\n'+mobileCheck.trimEnd()+'\nend)()')
  writeSample('Tests/StudioCheck.luau',runner)
  writeSample('Tests/README.md',template('Checks.md')
    .replaceAll('../Documentation/RobloxUI.md','RobloxUI.md')
    .replaceAll('../Documentation/Components.md','../Components.md'))
  writeSample('Tests/Results.md',template('Results.md'))
  fs.copyFileSync(path.join(root,'Documentation','RobloxUI.md'),path.join(target,'Tests','RobloxUI.md'))
  fs.mkdirSync(path.join(target,'Examples'))
  // Standalone samples use the same module as the project. A focused sample must
  // inherit the requested design and never offer an unavailable numeric choice.
  const excluded = new Set()
  const comparisons=[]
  for (const file of fs.readdirSync(path.join(root,'Examples','Components'))) {
    if (!file.endsWith('.client.luau')) continue
    const family = file.split('.')[0]
    if (selection && (family==='Onyx' || (['Checkbox','Switch'].includes(family) && !selection[family].length))) {
      excluded.add(file)
      continue
    }
    let sample = read('Examples','Components',file).replaceAll('\r\n','\n')
    // Standalone editor examples explicitly opt in.
    if(sample.includes(':openSettings(') && !sample.includes('settingsTab')) sample=sample.replace(/(\b\w+\.new\(\{)/,'$1settingsTab=true,')
    writeSample(path.join('Examples',file),sample)

    // Keep normal examples direct. Comparison scripts are optional test inputs.
    const source=path.join(root,'Examples','Comparisons',file)
    if (!fs.existsSync(source)) continue
    let comparison=fs.readFileSync(source,'utf8').replaceAll('\r\n','\n')
    if (selection) {
      comparison=comparison.replace(/^\ttypes = \{[^\n]+\}, -- Full kit default\..*\n/m,'')
      const start=comparison.indexOf('-- Design and animation examples.')
      const finish=comparison.indexOf('Library:createProfiles()',start)
      if(start<0 || finish<0) throw Error('Missing comparison boundaries in '+file)
      let pages=comparison.slice(start,finish)
      pages=pages.replace(/^(\t+)-- (\w+) designs\n\1do\n[\s\S]*?^\1end\n/gm,
        (block,indent,key)=>selection[key].length>1 ? block : '')
      let retained=false
      pages=pages.replace(/local (\w+)Types = \{[\d, ]+\}/g,(list,key)=>{
        const ids=selection[key]
        if(ids.length<2) return list
        retained=true
        return 'local '+key+'Types = {'+ids.join(', ')+'}'
      })
      if(!retained) continue
      // Focused projects include a single picker menu.
      pages=pages.replace(/\n\t-- Popup menus\.[\s\S]*?\nend\n/,'\nend\n')
      comparison=comparison.slice(0,start)+pages+comparison.slice(finish)
    }
    const dest=path.join('Tests','Comparisons')
    fs.mkdirSync(path.join(target,dest),{recursive:true})
    writeSample(path.join(dest,file),comparison)
    comparisons.push(family)
  }
  // Filter links to family-specific samples that cannot run in this build.
  const stripMissing = text => text.split('\n').filter(line =>
    ![...excluded].some(file => line.includes('/'+file+')'))).join('\n')
  const index = stripMissing(read('Examples','README.md').split('## Component index')[1])
    .replaceAll('](Components/', '](')
  const intro = [
    '# '+name+' examples', '',
    'Use these examples to explore '+name+' and adapt individual controls to your application. Each script uses the project module and its selected designs.', '', '## Run an example', '', 'Run `node build.mjs --examples` from the project root. Import `'+name+'Examples.rbxmx` into **StarterPlayer → StarterPlayerScripts**. Enable one LocalScript and press **Play**. The folder includes its own module.',
    '', 'To run a script independently, import `'+name+'.rbxmx` into **ReplicatedStorage** and place the LocalScript in **StarterPlayerScripts**. See the [component API](../Components.md) and [available designs](../Variants.md).',
    '', '## Direct and deferred controls', '',
    'Use [direct calls](../Components.md#creating-controls-directly) for any or all pages. See [Slider](Slider.client.luau) for a direct declaration. The [optional `build` callback](../Components.md#large-page-lists) creates controls on the first visit. [Navigation](Navigation.client.luau) combines direct General and Notes pages with a deferred Layout page. Change Spacing, leave Layout and return to check that the value remains.',
    '', '## Adding a feature', '',
    'Register new scripts in `Project.json` under `inputs`. Update the runnable example, its entry in the [component index](#component-index) and the [component API](../Components.md). Show which values survive a reload and which reset. Rebuild the examples and test the changed script in Studio. Follow the [feature checklist](../Tests/README.md#when-a-feature-changes) for optimization and regression tests.',
    '', '## Available designs', '',
    'Each example uses the library defaults. Copy the control call into your own section and keep one mount per window.',
    ...(comparisons.length ? ['', 'For optional design and animation tests, copy a [comparison script](../Tests/Comparisons) into StarterPlayerScripts with the library in ReplicatedStorage. Run one at a time.'] : []),
    '', '## Component index'
  ]
  writeSample('Examples/README.md',intro.join('\n')+index)
  let guide=stripMissing(read('Documentation','Components.md')).replaceAll('`Leny.', '`UI.')
    .replaceAll('../Examples/Components/', 'Examples/')
    .replaceAll('../Examples/MainExample.client.luau', 'src/MainExample.client.luau')
    .replaceAll('../Examples/', '')
    .replaceAll('../Framework/', 'src/')

  let variants=read('Documentation','Variants.md').replaceAll('../Examples/Comparisons/', 'Tests/Comparisons/').replaceAll('../Framework/','src/')
    .replaceAll('../Examples/Components/', 'Examples/')
    .replaceAll('../Examples/README.md', 'Examples/README.md')
    .replace('[generate a focused build](QuickStart.md#select-a-reference-design)','generate a focused build with the DevKit')
  if (selection) {
    // Give the selected project runnable examples using its own inherited IDs.
    const rows=Object.entries(selection).filter(([,ids])=>ids.length).map(([family,ids])=>{
      const label=n=>n+' · '+catalog[family][n-1]
      return '| '+family+' | '+label(ids[0])+' | '+(ids.slice(1).map(label).join(', ') || '—')+' |'
    })
    const help=[
      '# Selected designs', '',
      'New windows inherit the defaults listed below. Omit `type` to use the default for a component. Specify a numeric ID only for a listed alternative. The module exposes `UI.defaultTypes` for defaults and `UI.types` for all available IDs. Design IDs are stable and may be nonconsecutive.',
      '', '| Family | Default | Alternatives |', '| --- | --- | --- |', ...rows,
      '', '## Working example', '', '```luau', mainExample.trimEnd(), '```', ''
    ].join('\n')
    const start=variants.indexOf('## Animation numbers')
    if(start<0) throw Error('Missing animation guide')
    variants=help+'\n'+variants.slice(start)
      .replace(/^enabled:set\(false\)\r?\n/m,'')
      .replace(/^The demo gallery .*$/m,'For storage configuration see [Profiles](Components.md#what-a-profile-restores).')
    guide=guide.replace('type = 31, tabs = {"Color", "Keys"}','tabs = {"Color", "Keys"}')
      .replace('type = 21, popupType = 12, motion = true','motion = true')
      .replace('type = 3, default = "K", mode = "Toggle"','default = "K", mode = "Toggle"')
    guide=guide.replace(/-- Keep the original card[^]*?(?=```)/,mainExample)
  }
  guide=guide.replace(/^The full DevKit palette browser .*$/m,themes==='included'?
    'The theme picker contains ten colors on two pages. Default, Light and Midnight are always available. Seven additional palettes are selected when the project is created. Use `Window:randomPreset()` to choose a different palette or `Window:setPreset("Light")` to select one by name.':
    'The example uses the original project colors without a theme browser. Edit the constructor theme or use `Window.Theme:setTheme(name, value)` for manual adjustments.')
  // Read the generated palette list so the handbook names the same choices as the project.
  const paletteSource=fs.readFileSync(path.join(target,'src/Themes/Presets.luau'),'utf8').split('Presets.names =')[0]
  const paletteRows=[...paletteSource.matchAll(/text="([^"]+)",values=\{([^}]+)\}/g)]
    .map(([,page,items])=>'| '+page+' | '+JSON.parse('['+items+']').join(', ')+' |')
  if(themes==='included' && paletteRows.length!==2) throw Error('Expected two project palette pages')
  const catalogText=themes==='included' ? ['| Page | Presets |','| --- | --- |',...paletteRows].join('\n') :
    'This project has no preset browser. Set colors in the constructor or use the theme editor when Settings is enabled.'
  guide=guide.replace(/(## Theme catalog\s+)[\s\S]*?(?=## What a profile restores)/,'$1'+catalogText+'\n\n')
  writeSample('Components.md',guide)
  writeSample('Variants.md',variants)
  // Keep the diagram available outside the DevKit.
  fs.copyFileSync(path.join(root,'Documentation','Flow.md'),path.join(target,'Flow.md'))
  for(const file of ['sources.mjs','package.mjs']) fs.copyFileSync(path.join(root,'Templates',file),path.join(target,file))
  const families=Object.keys(catalog).filter(f=>!selection || selection[f].length)
  writeProjectDocs(target,name,{themes,settings,profiles,components,mobile})
  createContract(target,name,families)
  execFileSync(process.execPath, ['build.mjs','--package'], {cwd:target,stdio:'inherit'})
  console.log('Project created in', target)
}
