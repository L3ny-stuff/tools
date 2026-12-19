// Local generator and documentation tests. No packages or network required.
import fs from 'node:fs'
import path from 'node:path'
import os from 'node:os'
import assert from 'node:assert/strict'
import {spawnSync} from 'node:child_process'
import {fileURLToPath} from 'node:url'
import {readCatalog,selectTypes,reduceSource} from './select.mjs'

const root=fileURLToPath(new URL('../',import.meta.url))
const scratch=fs.mkdtempSync(path.join(os.tmpdir(),'Leny-check-'))
const read=file=>fs.readFileSync(file,'utf8')
const generate=path.join(root,'Tools/create.mjs')
let count=0
function run(args,ok=true){
  const r=spawnSync(process.execPath,args,{encoding:'utf8',cwd:scratch})
  assert.equal(r.status===0,ok,args.join(' ')+'\n'+r.stderr)
  count++
  return r.stderr
}
const headingIndex = new Map()
function links(file) {
  for (const match of read(file).matchAll(/\]\(([^)\n]+)\)/g)) {
    if (match[1].includes('://')) continue
    const [relative,anchor]=match[1].split('#')
    const target=relative ? path.resolve(path.dirname(file),relative) : file
    assert(fs.existsSync(target),file+' missing '+relative)
    if (!anchor || !target.endsWith('.md')) continue
    if (!headingIndex.has(target)) {
      const headings=[...read(target).matchAll(/^#{1,6} +(.+)$/gm)]
      headingIndex.set(target,new Set(headings.map(m=>m[1].toLowerCase().trim()
        .replace(/[^\w\s-]/g,'').replace(/ /g,'-'))))
    }
    assert(headingIndex.get(target).has(anchor),file+' missing heading '+match[1])
  }
}
// Check both the kit and each generated project. Studio still verifies runtime behavior.
function checkFeatureGuidance(dir,kit=false) {
  const file=rel=>read(path.join(dir,rel))
  const checklist=kit?'Documentation/Checks.md':'Tests/README.md'
  if(kit) {
    // Keep the routing question in the assistant instructions. The public
    // entry points link to the shared creation workflow and reference guide.
    for(const entry of ['README.md','AGENTS.md','Documentation/QuickStart.md']) {
      assert(file(entry).includes('AI-GUIDE.md'),entry+' must link to the creation workflow')
      assert(file(entry).includes('Reference.md'),entry+' must link to visual research')
    }
    const creation=file('AI-GUIDE.md')
    for(const section of ['AGENTS.md#choose-the-workflow','Documentation/Reference.md#original-designs-without-a-reference',
      'Documentation/Reference.md#use-a-design-reference','Documentation/Reference.md#review-the-full-reference',
      'Documentation/Checks.md#review-the-design-and-spacing-in-studio','Documentation/SourceDelivery.md']) {
      assert(creation.includes(section),'Missing AI workflow step '+section)
    }
    for (const section of ['AI-GUIDE.md#confirm-navigation-before-generation','AI-GUIDE.md#4-validate-and-deliver',
      'Documentation/Reference.md#original-designs-without-a-reference','Documentation/SourceDelivery.md']) {
      assert(file('AGENTS.md').includes(']('+section+')'),'Missing task instructions for '+section)
    }
    const path='AGENTS.md'
    const guide=file(path)
    const prompt='Would you like to create your own UI library or learn how to use Leny UI?'
    assert.equal(guide.split(prompt).length,2,path+' must ask the DevKit-only question once')
    assert(guide.indexOf(prompt)<1000 && guide.includes('already gives a goal'),path+' must route an explicit request directly')
  }
  const mobileGuide=kit?'Documentation/RobloxUI.md':'Tests/RobloxUI.md'
  assert(file(mobileGuide).includes('## Design for phones and tablets'))
  assert(file('README.md').includes(mobileGuide+'#design-for-phones-and-tablets'))
  if(!kit) assert(file('Tests/Results.md').includes('## Mobile design decisions'))
  const sample=kit?'Examples/Components/*.client.luau':'Examples/*.client.luau'
  const api=kit?'Documentation/Components.md':'Components.md'
  const entry=kit?'AI-GUIDE.md':'AGENTS.md'
  const instructions=file(entry)
  // Check the questions and both answers against the CLI for the kit and generated handbooks.
  const choices=[...read(generate).matchAll(/await ask\('([^']+)','([^']+)'/g)]
  assert.equal(choices.length,5,'Expected project choices for devices, Settings, Profiles, Components and themes')
  for(const [,question,flags] of choices) {
    for(const text of [question,...flags.split(' or ')]) assert(instructions.includes(text),entry+' missing '+text)
  }
  for(const topic of ['1:1','dedicated Profiles page','Theme','Light','Midnight','Tests/StudioCheck.luau',
      'Tests/Results.md','src/Components/<Control>.luau','Project.json','node build.mjs --package','node build.mjs --check']) {
    assert(instructions.includes(topic),entry+' missing library creation guidance for '+topic)
  }
  assert(instructions.includes('Tests/Comparisons/') || (kit && instructions.includes('Examples/Comparisons/')),
    entry+' must keep comparison tests separate')
  assert(instructions.includes('Use Leny motion first for missing states'))
  assert(instructions.includes('Motion.md'),entry+' missing motion guidance')
  assert(instructions.includes('## Plan for mobile before building') && instructions.includes(mobileGuide+'#design-for-phones-and-tablets'))
  for(const text of [sample,'Review Settings','(Examples/README.md)','('+api+')','Implement save and load','Optimize the feature',checklist+'#when-a-feature-changes',checklist+'#verify-window-dragging-in-every-layout']) {
    assert(instructions.includes(text),entry+' missing feature guidance for '+text)
  }
  // Validate both direct and deferred examples for full and focused projects.
  const examples=kit?'Examples/Components/':'Examples/'
  for (const target of [api+'#creating-controls-directly',api+'#large-page-lists',examples+'Navigation.client.luau']) {
    assert(instructions.includes('('+target+')'),entry+' missing page creation guidance for '+target)
  }
  const nav=file(examples+'Navigation.client.luau')
  assert(/Page:createSection\(/.test(nav) && /build\s*=\s*function\(page\)[\s\S]*?page:createSection\(/.test(nav),'Navigation must show both page creation paths')
  assert.equal(nav.match(/Library:mount\(\)/g)?.length,1,'Navigation must mount once')
  assert(file('Examples/README.md').includes('## Direct and deferred controls'))
  // Keep the refinement warning visible to readers as well as the assistant.
  for(const doc of ['README.md','AI-GUIDE.md']){
    const content=file(doc)
    const warning=content.indexOf('> [!WARNING]')
    assert(warning>=0 && (doc!=='README.md' || warning<1200),doc+' missing the introductory reader warning')
    const message=content.slice(warning).split('\n\n')[0]
    for(const phrase of ['first version may not match','timestamp','annotated screenshot','extra reference','what to keep unchanged']){
      assert(message.includes(phrase),doc+' missing reference guidance for '+phrase)
    }
  }
  assert(file('AGENTS.md').includes('tell them once at the start') && file('AGENTS.md').includes('Keep these suggestions optional'))
  assert(file(kit?'Documentation/Reference.md':'README.md').includes('At 0:57, the dropdown'),'Missing feedback example')
  const designGuides=kit?['Documentation/Reference.md']:['README.md','AGENTS.md']
  for (const guide of designGuides) {
    const contents=file(guide)
    for (const topic of ['https://dribbble.com/search/dashboard','https://dribbble.com/search/admin-panel','one primary Dribbble shot','Behance','dashboards','admin panels','Roblox UI libraries','## Refine the first version']) {
      assert(contents.includes(topic),guide+' missing design guidance for '+topic)
    }
    if (guide!=='README.md') {
      assert(contents.includes('Inspect the actual designs') && contents.includes('Check the result against the selected shot'),guide+' must require visual inspection and comparison')
      assert(contents.includes('tell them before starting') && contents.includes('If browsing is unavailable'),guide+' missing research or fallback instructions')
    }
    assert(file(guide).includes('## Original designs without a reference') && file(guide).includes('References are optional.'))
    assert(file(guide).includes('## Use a design reference') && file(guide).includes('inspiration') && file(guide).includes('close recreation'))
  }
  const checks=file(checklist)
  assert(checks.includes('For an original design, review the layout'),checklist+' missing review for original designs')
  assert(checks.includes('primary shot') && checks.includes('compare a Studio capture'),checklist+' missing visual reference check')
  for(const doc of ['AGENTS.md','AI-GUIDE.md',checklist]) {
    assert(file(doc).includes('Expose every new feature through the public library API.'),doc+' missing public API guidance')
  }
  assert(checks.includes('### Make the feature reusable') && checks.includes('Test its alignment and input targets'))
  assert(checks.includes('## Review the design and spacing in Studio') && checks.includes('### Review navigation as a group'))
  for (const term of ['subtabIconGap','tabIconGap','subtabDotGap','autoExpandGroups','Lock tabs and subtabs','Adaptive','Glide','Lift']) assert(file(api).includes(term),api+' missing '+term)
  const reviewGuide=kit?'Documentation/Reference.md':'AGENTS.md'
  assert(file(reviewGuide).includes('### Review the design and spacing in Studio'),reviewGuide+' missing visual review')
  for(const target of [reviewGuide,'AI-GUIDE.md',kit?'Documentation/Checks.md':'Tests/README.md']){
    assert(file(target).includes('Check alignment for every visible element.'),target+' missing alignment guidance')
    assert(file(target).includes('Match tab edges to divider lines'),target+' missing divider check')
    assert(file(target).includes('Ignore external backdrops by default.'),target+' missing backdrop guidance')
    assert(file(target).includes('Build only the layouts shown in the reference'),target+' missing layout scope')
  }
  // A catalog choice cannot certify a visual match. Check the workflow shipped
  // with both the DevKit and generated libraries. Studio supplies the evidence.
  const motionGuide=kit?'Documentation/Motion.md':'Tests/Motion.md'
  for(const target of ['AGENTS.md','AI-GUIDE.md']){
    assert(file(target).includes(']('+motionGuide+'#optimize-hide-and-show-animations)'),target+' missing visibility guidance')
    assert(file(target).includes(']('+checklist+'#hide-and-show-timing)'),target+' missing visibility benchmark')
    assert(file(target).includes(']('+motionGuide+'#optimize-layout-and-theme-switching)'),target+' missing switching guidance')
    assert(file(target).includes(']('+checklist+'#layout-and-theme-switching)'),target+' missing switching checks')
  }
  assert(file(motionGuide).includes('## Optimize layout and theme switching'))
  assert(file(motionGuide).includes('### Check rapid switches and first return'))
  assert(checks.includes('### Layout and theme switching') && checks.includes('](Motion.md#check-rapid-switches-and-first-return)'))
  if(!kit) assert(file('Tests/Results.md').includes('### Layout and theme switching'))
  assert(file(motionGuide).includes('## Optimize hide and show animations'))
  assert(file(checklist).includes('### Hide and show timing'))
  if(!kit) assert.equal(file('Tests/StudioVisibility.luau'),read(path.join(root,'Tools/StudioVisibility.luau')))
  for(const target of new Set(['AGENTS.md','AI-GUIDE.md',reviewGuide,checklist,motionGuide])){
    const guide=file(target)
    assert(guide.includes('fully redesign each element to match the reference'),target+' missing per-element redesign rule')
    assert(guide.includes('build a completely new design'),target+' missing custom design requirement')
    assert(!/restyle the closest control|use the closest single design|style the closest Leny element/i.test(guide),target+' still recommends accepting a near match')
  }
  assert(file(reviewGuide).includes('### Redesign each element to match the reference'))
  assert(file(reviewGuide).includes('Fix visible mismatches, repeat the interaction and capture it again.'))
  assert(file(reviewGuide).includes('### Inspect UI backgrounds and open controls'))
  assert(file(kit?'Templates/StudioCheck.luau':'Tests/StudioCheck.luau').includes('actions.verifyWindowDrag'))
  const researchReport=file(kit?'Templates/Results.md':'Tests/Results.md')
  for (const field of ['### Element comparison','Renderer reused, adapted or built from scratch','Fix and retest','Record the public call, standalone example result','Tab endpoints, divider joins and selected seam','Label baselines, icons, sections, gutters and control centers','### UI backgrounds and open controls','### Original design research','Dribbble searches','Primary visual reference','Studio comparison','## Design and spacing review']) {
    assert(researchReport.includes(field),'Missing project report field '+field)
  }
  assert(checks.includes('## In-depth review for every new library') && checks.includes('Run a project benchmark'))
  if(!kit) {
    const runner=file('Tests/StudioCheck.luau')
    assert(runner.includes('reviewRequired=true') && runner.includes('instancesAfterCycles'))
    assert(file('Tests/Results.md').includes('## Bug and error review'))
  }
  assert(checks.includes('## Verify window dragging in every layout') && checks.includes('report.windowDrag.byLayout'))
  assert(checks.includes("### Mobile dragging and resizing") && checks.includes("Enum.UserInputType.Touch"))
  for(const path of kit?['AGENTS.md','AI-GUIDE.md','Templates/AGENTS.md']:['AGENTS.md']){
    assert(file(path).includes('#mobile-dragging-and-resizing'),path+' needs the touch checklist')
  }
  const movement=file(kit?'Tools/StudioWindowDrag.luau':'Tests/StudioCheck.luau')
  for(const text of ['Library.layoutPresets','Library.layouts','projectLayouts','byPreset','byLayout','byCustom','phonePortrait','phoneLandscape','tabletPortrait','tabletLandscape','WindowResize','report.toolbarGaps','report.iconGaps','report.pageTransitions','report.dockLock','report.subtabFontSize','report.mobile.restored','report.mobile.titleBounds']){
    assert(movement.includes(text),'Missing window drag sweep for '+text)
  }
  const controls=kit?file('Tools/StudioMobileControls.luau'):movement
  for(const key of ['createCheckbox','createToggle','createSlider','createRangeSlider','createDropdown','createPicker','createInput','createButton','s:verify','Enum.UserInputType.Touch','SaveManager:load']){
    assert(controls.includes(key),'Missing mobile control test '+key)
  }
  if(kit) {
    assert(file('Tools/StudioBenchmark.luau').includes('output.mobileControls=require(script.Parent.StudioMobileControls)(module)'))
    assert(file('Tools/StudioBenchmark.luau').includes('output.windowDrag=require(script.Parent.StudioWindowDrag)(module,projectLayouts)'))
  } else {
    assert(movement.includes('report.windowDrag=checkWindowDrag(module,projectLayouts,includeMobile)'))
    assert(movement.includes('report.mobileControls=checkMobileControls(module)') && !movement.includes('require(script.Parent.StudioMobileControls)'))
    assert(!movement.includes('require(script.Parent.StudioWindowDrag)'),'Generated StudioCheck must work on its own')
    assert(file('Tests/Results.md').includes('## Window dragging by layout'))
    assert(file('Tests/Results.md').includes('## Mobile movement and sizing'))
  }
  for(const heading of ['Review Settings','Update examples and documentation','Save and load meaningful state','Optimize and verify behavior']) {
    assert(checks.includes('### '+heading),checklist+' missing '+heading)
  }
  assert(file('Examples/README.md').includes(checklist+'#when-a-feature-changes'))
  if(!kit) {
    assert(checks.includes('Project.json') && checks.includes('node build.mjs --examples'))
    const results=file('Tests/Results.md')
    for(const field of ['Settings review','Runnable example and index','Documentation updated','Saved and temporary fields','Optimization results','Before and after median / p95']) {
      assert(results.includes(field),'Missing release evidence field '+field)
    }
  }
}
function checkInstallExample(file,name) {
  const example=read(file).split(/```luau\r?\n/)[1]?.split('```')[0]
  assert(example?.includes('require(game:GetService("ReplicatedStorage"):WaitForChild("'+name+'"))'),file+' must import '+name)
  assert.equal(example.match(/:mount\(\)/g)?.length,1,file+' must mount once')
  assert(example.indexOf(':createSection(')>-1 && example.indexOf(':createSection(')<example.indexOf(':mount()'),file+' must declare a section before mounting')
}
try {
  checkFeatureGuidance(root,true)
  const catalog=readCatalog(read(path.join(root,'Framework/Modules/Variants.luau')))
  assert.equal(Object.values(catalog).reduce((a,b)=>a+b.length,0),356)
  const folder=path.join(root,'Framework')
  const samples=fs.readdirSync(path.join(root,'Examples','Components')).filter(f=>f.endsWith('.client.luau'))
  const index=read(path.join(root,'Examples/README.md'))
  const api=read(path.join(root,'Documentation/Components.md'))
  const helpers = /\blocal\s+function\b|\blocal\s+\w+\s*=\s*function\b/
  const declarations = code => Object.fromEntries(
    [...code.matchAll(/\blocal (\w+)Types = \{([\d, ]+)\}/g)].map(([,key,ids])=>[key,ids.split(',').map(Number)])
  )
  // The three layout demonstrations intentionally provide their own dimensions.
  const sizedSamples=new Set(['Console.client.luau','Onyx.client.luau','TabsOnly.client.luau'])
  function checkWindowDefaults(file,source) {
    const options=source.replace(/--[^\n]*/g,'').match(/\blocal\s+(?:Library|Window)\s*=\s*(?:Leny|UI)\.new\(\{([\s\S]*?)\}\s*\)/)
    assert(options,file+' needs a window constructor')
    assert.equal(/\b(?:sizeX|sizeY)\s*=/.test(options[1]),sizedSamples.has(file),
      file+' must inherit Classic dimensions unless it demonstrates a custom layout')
    assert(!/\b(?:windowShadowBlur|windowShadowSpread|windowShadowOffset|ShadowTransparency)\s*=/.test(options[1]),
      file+' must inherit the library shadow')
  }
  const sampleDesigns = {}
  const comparisons=fs.readdirSync(path.join(root,'Examples','Comparisons')).filter(f=>f.endsWith('.client.luau'))
  assert(index.includes(samples.length+' disabled LocalScripts'),'Update the component count in Examples/README.md')
  assert(index.includes(comparisons.length+' [comparison scripts]'),'Update the comparison count in Examples/README.md')
  assert(comparisons.every(f=>samples.includes(f)), 'Each comparison needs a direct example')
  function checkDirect(file,src) {
    assert(!helpers.test(src) && !/_Preview|-- Design and animation examples\.|\b\w+Types = \{|\bSnippets\b|\bReplay all\b/.test(src),file+' contains comparison code')
    assert.equal(src.match(/^Library:mount\(\)/gm)?.length,1,file+' must mount once')
  }
  assert(!fs.existsSync(path.join(root,'Examples/Preview.luau')))
  for(const file of samples) {
    assert(index.includes('](Components/'+file+')'),file+' missing from examples index')
    assert(api.includes('](../Examples/Components/'+file+')'),file+' missing from component API')
    const src=read(path.join(root,'Examples','Components',file))
    assert(!helpers.test(src) && src.includes('local Library = Leny.new('),file+' must use direct library calls')
    assert(src.startsWith('-- ') && src.match(/^Library:mount\(\)/gm)?.length===1,file+' lacks instructions or mount')
    assert(!src.includes('_Preview') && !src.includes('require(Preview)'),file+' needs another example')
    checkWindowDefaults(file,src)
    checkDirect(file,src)
    sampleDesigns[file]={}
  }
  for(const file of comparisons) {
    const direct=read(path.join(root,'Examples','Components',file))
    assert(!/\btypes\s*=|\b\w+Types\b|Tests\/Comparisons|Examples\/Comparisons/.test(direct),
      file+' must inherit the project defaults without comparison dependencies')
    const src=read(path.join(root,'Examples','Comparisons',file))
    assert(!helpers.test(src) && src.includes('-- Design and animation examples.') && src.includes('Library:mount()'))
    checkWindowDefaults(file,src)
    const types=sampleDesigns[file]=declarations(src)
    for(const [key,ids] of Object.entries(types)) {
      assert.deepEqual(ids,catalog[key].map((_,i)=>i+1),file+' is missing designs for '+key)
      assert(src.includes('0, 1, 2, 3, 4, 5, 6}'),file+' must show all motions')
      assert(src.includes('ipairs('+key+'Types)'),file+' must declare '+key+' controls in this script')
    }
  }
  for (const family of Object.keys(catalog)) {
    const example=read(path.join(root,'Examples','Comparisons',family+'.client.luau'))
    const direct=read(path.join(root,'Examples','Components',family+'.client.luau'))
    assert(direct.includes(':create'+(family==='ColorPicker'?'Picker':family)+'('),family+' needs a working declaration')
    assert(example.includes('types = {'+family+' = 1}'),family+' must open on type 1')
    assert(sampleDesigns[family+'.client.luau'][family] && example.includes('"All types"'),family+' missing comparison pages')
    assert(example.includes('Tab:createSubTab({text = "Usage"})'),family+' needs its standalone usage example')
  }
  for (const file of ['MainExample','Gallery']) {
    const src=read(path.join(root,'Examples',file+'.client.luau'))
    assert(src.includes('group = "Test motion"') && src.includes('for number = 0, 6 do'))
  }
  const mainSource=read(path.join(root,'Examples','MainExample.client.luau'))
  assert(mainSource.includes('appearanceSettings = true') && mainSource.includes('Window:createProfiles('))
  checkWindowDefaults('MainExample',mainSource)
  for(const token of ['sectionDocking = true','demo.arrange','demo.curves','layout.playback','layout.mix','layout.output','layout.timing','layout.float','layout.moves','layout.locks','lab.chartActions','history:append(','history:setSeries(','graph:sample(']){
    assert(mainSource.includes(token),'Missing main example feature '+token)
  }
  // Verify the shipped Studio sources too. A valid build can still omit
  // optional pages if it was produced with a generated project's defaults.
  const cdata=source=>'<![CDATA['+source.replaceAll('\r\n','\n').replaceAll(']]>',']]]]><![CDATA[>')+']]>'
  for (const name of ['Leny.rbxmx','Examples/LenyMainExample.rbxmx','Examples/LenyExamples.rbxmx']) {
    const model=read(path.join(root,name)).replaceAll('\r\n','\n')
    for(const file of ['Library.luau','Components/Settings.luau','Themes/Default.luau','Themes/Presets.luau','Modules/Fonts.luau','Components/Resize.luau','Modules/SurfaceEffects.luau','Components/Dock.luau','Modules/PageTabs.luau','Modules/Header.luau',
      'Components/Section.luau','Components/Dropdown.luau','Components/PageMotion.luau','Modules/Appearance.luau','Modules/Motion.luau','Views/Marks.luau','Views/Toggle.luau'])
      assert(model.includes(cdata(read(path.join(folder,file)))),name+' differs from '+file+' — run Tools/rebuild.mjs')
    if(name.includes('MainExample')) assert(model.includes(cdata(mainSource)),'Rebuild the main example from its current source')
    if(name.endsWith('/LenyExamples.rbxmx')) {
      assert.equal(model.match(/<Item class="LocalScript"/g)?.length,samples.length,'Unexpected bundled example count')
      assert.equal(model.match(/<bool name="Disabled">true<\/bool>/g)?.length,samples.length,'Disable each bundled example')
      for(const file of samples) assert(model.includes(cdata(read(path.join(root,'Examples','Components',file)))),
        file+' differs from the bundled example — run Tools/rebuild.mjs')
    }
  }
  assert.equal(catalog.Slider[0],'Stacked circle')
  assert.equal(catalog.Dropdown[0],'Chevron')
  assert.equal(Object.keys(catalog).length,18)
  const appearance=read(path.join(folder,'Modules/Appearance.luau'))
  assert(!appearance.includes('appearance.grid') && appearance.includes('function Appearance.preset('))
  assert(appearance.includes('if not next(Variants.projectDefaults) then') && appearance.includes('appearance.presets'))
  const presetSource=read(path.join(folder,'Modules/LayoutPresets.luau'))
  const choices=[...presetSource.matchAll(/^add\("([^"]+)","([^"]+)","([^"]+)"/gm)]
  assert(choices.length===20 && choices[0][1]==='Classic')
  assert.equal(new Set(choices.map(m=>m[1])).size,choices.length)
  assert.equal(new Set(choices.map(m=>m[2])).size,choices.length)
  // The first table is the Settings menu in display order. The second is API-only.
  const menu=JSON.parse('['+appearance.match(/local menuPresets=\{([^}]+)\}/)[1]+']')
  const presetTables=api.split('| Preset | Navigation and content | Style |').slice(1).map(part=>
    part.split(/\r?\n\r?\n/)[0].trim().split(/\r?\n/).slice(1).map(row=>row.split('|')[1].trim()))
  assert.deepEqual(presetTables[0],menu,'Settings preset table must match the visible buttons')
  assert.deepEqual(presetTables.flat().sort(),choices.map(m=>m[1]).sort(),'Check API-only presets')
  for(const [,name,layout,style] of choices) {
    assert(appearance.includes('"'+layout+'"') && appearance.includes('{"'+style+'"'),name)
  }
  assert(appearance.includes('appearance.layout') && appearance.includes('appearance.style'))
  assert(read(path.join(folder,'Components/Window.luau')).includes('icon(UI,b,"folder"'))
  const popupFile='Views/PickerPopup.luau'
  const popup=read(path.join(folder,popupFile)).replaceAll('\r\n','\n')
  for(let id=1;id<=13;id++){
    const reduced=reduceSource(popupFile,popup,{},catalog,id)
    assert(reduced.includes('View.default='+id) && reduced.includes('View.names=table.freeze({['+id+']='))
    assert(!reduced.includes('-- popup') && !reduced.includes('-- end popup'))
    const branches=[...reduced.matchAll(/if id==(\d+) then/g)].map(m=>Number(m[1])).filter(n=>n>1)
    assert.deepEqual(branches,id===1?[]:id>=12?[id]:[id,id])
  }
  const fixtures=['Views/Finishes.luau','Views/Marks.luau','Views/Skins.luau','Views/ColorPicker.luau','Views/Slider.luau',
      'Components/Progress.luau','Components/Divider.luau','Modules/Variants.luau']
  for (const [family,labels] of Object.entries(catalog)) for (let i=1;i<=labels.length;i++) {
    const chosen=selectTypes(family+'='+i,catalog)
    for(const file of fixtures) {
      const smaller=reduceSource(file,read(path.join(folder,file)).replaceAll('\r\n','\n'),chosen,catalog)
      assert(smaller && !smaller.includes('undefined'))
      if(file==='Views/Finishes.luau') {
        const kept=Array.from(smaller.matchAll(/\bif n==(\d+) then/g),m=>Number(m[1]))
        const extensions={Checkbox:2,Switch:2,Slider:2,RangeSlider:2,Dropdown:2,Input:2,Button:2,ColorPicker:2,Section:4}
        const finish=i-(labels.length-10-(extensions[family]??0))
        assert.deepEqual(kept,family!=='Divider' && family!=='Keybind' && finish>0 && finish<=10?[finish]:[])
      }
    }
  }
  // Verify both onboarding paths against the shipped module and the documented selection.
  const readme=path.join(root,'README.md')
  const quickStart=path.join(root,'Documentation/QuickStart.md')
  assert(read(readme).includes('**'+samples.length+'** LocalScripts'),'Update the example count in README.md')
  checkInstallExample(readme,'Leny')
  assert(read(quickStart).includes(samples.length+' direct LocalScripts'),'Update the example count in QuickStart.md')
  checkInstallExample(quickStart,'Leny')
  const command=read(readme).match(/^node Tools\/create\.mjs (\w+) --only "([\w=;,]+)" --out \.[ \t]*$/m)
  assert(command,'Missing custom library command in README')
  for(const file of [quickStart,path.join(root,'AI-GUIDE.md')]) {
    assert(read(file).includes(command[0]),file+' has a different starter selection')
  }
  const [,exampleName,exampleSelection]=command
  run([generate,exampleName,'--only',exampleSelection,'--out','.'])
  const exampleProject=path.join(scratch,exampleName)
  const defaults=selectTypes(exampleSelection,catalog)
  assert.deepEqual(JSON.parse(read(path.join(exampleProject,'Selection.json'))),defaults)
  checkFeatureGuidance(exampleProject)
  for (const file of ['src/Modules/Renderer.luau','src/Modules/ColorMotion.luau','src/Views/ColorMotion.luau','Tests/StudioRenderers.luau','Examples/Renderer.client.luau']) {
    assert(fs.existsSync(path.join(exampleProject,file)),'Missing renderer or color motion file '+file)
  }
  assert(read(path.join(exampleProject,'Components.md')).includes('sampleColor'))
  assert(read(path.join(exampleProject,'Tests/VisualFidelity.md')).includes('actualViewport'))
  assert(read(path.join(exampleProject,'Tests/StudioControlInput.luau')).includes('case("ColorMotion"'))
  const projectDoc=path.join(exampleProject,'README.md')
  assert(read(path.join(exampleProject,'Tests/StudioCheck.luau')).includes('m:load("Check")'))
  assert(read(path.join(exampleProject,'Tests/README.md')).includes('p95'))
  assert(read(path.join(exampleProject,'Tests/StudioCheck.luau')).includes('feature.verify'))
  assert(read(path.join(exampleProject,'AGENTS.md')).includes('Tests/README.md#when-a-feature-changes'))
  assert(read(path.join(exampleProject,'Tests/Results.md')).includes('## Feature changes'))
  for(const doc of ['AGENTS.md','AI-GUIDE.md']) {
    const instructions=read(path.join(root,doc))
    assert(instructions.includes('Documentation/Checks.md#when-a-feature-changes'))
    assert(instructions.includes('Documentation/RobloxUI.md#before-designing-or-editing-a-ui'))
  }
  assert(read(path.join(exampleProject,'AGENTS.md')).includes('Tests/Results.md'))
  assert(read(path.join(exampleProject,'AGENTS.md')).includes('1:1'))
  const guide=read(path.join(exampleProject,'Tests/RobloxUI.md'))
  assert.equal(guide,read(path.join(root,'Documentation/RobloxUI.md')))
  assert(guide.includes('https://create.roblox.com/docs/ui/') && guide.includes('https://create.roblox.com/docs/reference/engine/'))
  for(const entry of ['AGENTS.md','Tests/README.md']) assert(read(path.join(exampleProject,entry)).includes('RobloxUI.md#before-designing-or-editing-a-ui'))
  assert(read(path.join(exampleProject,'Tests/Results.md')).includes('Creator Hub URL'))
  checkInstallExample(projectDoc,exampleName)
  links(projectDoc)
  const starter=read(path.join(exampleProject,'src/MainExample.client.luau'))
  assert(!starter.includes('Browse variants') && !starter.includes('_Preview'))
  for(const [family,ids] of Object.entries(defaults)) {
    if (!ids.length) continue
    assert(read(projectDoc).includes('| '+family+' | '+ids[0]+' | '+ids.join(', ')+' |'))
    assert(starter.includes(':create'+family+'('),'Missing documented '+family+' example')
  }
  run([path.join(exampleProject,'build.mjs'),'--examples'])
  // Exercise the release process in the disposable project, including regressions.
  const fileAt=f=>path.join(exampleProject,f)
  const buildProject=[fileAt('build.mjs')]
  const archive=fileAt(exampleName+'-Source.zip')
  assert(fs.existsSync(archive),'The generator must include the complete project ZIP')
  run([...buildProject,'--check','--package'])
  const modelText=read(fileAt(exampleName+'.rbxmx'))
  const manifest=JSON.parse(read(fileAt('Sources.json')))
  const zip=fs.readFileSync(archive)
  for(const file of ['AGENTS.md','README.md','Components.md','Examples/README.md','Tests/StudioCheck.luau','Tests/StudioVisibility.luau','Tests/Motion.md','Tests/README.md','Tests/Results.md','Tests/RobloxUI.md']){
    assert(zip.includes(Buffer.from(exampleName+'/'+file)),file+' missing from the generated release')
    if(file.endsWith('.md')) links(fileAt(file))
  }
  assert(!modelText.includes('local report={rounds=rounds,timings={}'),'Test runner leaked into the library')
  links(fileAt('Sources.md'))
  for(const [file,entry] of Object.entries(manifest.files)){
    assert(file.endsWith('.luau'))
    assert(zip.includes(Buffer.from(exampleName+'/'+file)),file+' missing from archive')
    if(file.startsWith('src/') && entry.kind==='ModuleScript'){
      assert(modelText.includes('<![CDATA['+read(fileAt(file)).replaceAll(']]>',']]]]><![CDATA[>')+']]>'),file+' missing from model')
    }
  }
  const component='src/Components/Checkbox.luau'
  assert.equal(manifest.components.Checkbox,component)
  assert(manifest.files['src/Components/Section.luau'].requires.includes(component))
  function fail(file,change,diagnostic,args=[]) {
    const target=fileAt(file)
    const before=fs.existsSync(target)?read(target):null
    try{
      const result=change(before)
      if(result===null) fs.unlinkSync(target)
      else fs.writeFileSync(target,result)
      assert(run([...buildProject,...args],false).includes(diagnostic),'Expected '+diagnostic)
      assert.equal(read(fileAt(exampleName+'.rbxmx')),modelText)
      assert(fs.readFileSync(archive).equals(zip),'Failed build changed the archive')
    } finally {
      if(before===null) fs.unlinkSync(target)
      else fs.writeFileSync(target,before)
    }
  }
  fail(component,()=>null,'Missing required Luau source')
  fail(component,()=> '-- placeholder','Empty Luau source')
  fail(component,s=>'local lost=require(script.Parent.Missing)\\n'+s,'unresolved require')
  fail('src/Components/Section.luau',s=>s.replace('require(script.Parent.Checkbox)','require(script.Parent.Toggle)'),'is disconnected')
  fail('src/Components/NewControl.luau',()=> 'return {}','Register new files')
  fail('src/Demo.client.luau',s=>s+'\\n-- Unsaved model edit','Missing or stale',['--check'])
  run([...buildProject,'--check'])
  const project=path.join(scratch,'TestLib')
  const cli=(...args)=>[generate,'TestLib',...args,'--out',scratch]
  let original
  for(const mode of [[],['--leny'],['--dashboard'],['--showcase'],['--gallery'],['--only','Checkbox=12,1;Slider=1;Section=2;ColorPicker=4']]){
    headingIndex.clear()
    const mobileFlag=mode[0]==='--dashboard'?['--mobile']:mode[0]==='--showcase'?['--desktop-only']:[]
    const scope=mobileFlag[0]==='--mobile'?'included':mobileFlag.length?'excluded':'pending'
    const choices={
      '--dashboard':['--settings','--no-profiles','--components','--themes'], '--showcase':['--no-settings','--profiles'],
      '--only':['--settings','--profiles','--components','--no-themes'], '--leny':['--no-settings','--no-profiles'],
      '--gallery':['--no-settings','--no-profiles']
    }[mode[0]]||[]
    run(cli(...mode,...mobileFlag,...choices))
    for(const name of ['MainExample','Demo']) {
      if(name==='Demo'&&mode[0]==='--leny') continue
      const script=read(path.join(project,'src',name+'.client.luau'))
      assert(script.includes('settingsTab = '+choices.includes('--settings')),name+' settings')
      assert.equal((script.match(/:createProfiles\(/g)||[]).length,choices.includes('--profiles')?1:0)
      assert.equal(script.includes('text="Component review"'),choices.includes('--components'))
      if(!choices.includes('--settings')) assert(!script.includes(':openSettings('),'Link to absent settings')
    }
    if(choices.includes('--components')) assert(read(path.join(project,'src/Modules/DesignProfile.luau')).includes('^designReview%.'))
    assert.equal(read(path.join(project,'src/Components/Settings.luau')).includes('presets:createThemePicker'),choices.includes('--themes'))
    assert(read(path.join(project,'Tests/Motion.md')).includes('Fill gaps in the reference'))
    const runnerText=read(path.join(project,'Tests/StudioCheck.luau'))
    assert(runnerText.includes('local mobileScope="'+scope+'"'))
    assert(runnerText.includes('if includeMobile then mobile(item) end'))
    assert(runnerText.includes('if includeMobile then report.mobileControls='))
    const scopeText={included:'Included.',excluded:'Desktop only.',pending:'Pending.'}[scope]
    for(const file of ['README.md','AGENTS.md','Tests/Results.md','Tests/README.md']) {
      assert(read(path.join(project,file)).includes('**Mobile scope** '+scopeText),file+' needs '+scope)
    }
    checkFeatureGuidance(project)
    for(const file of ['AI-GUIDE.md',...['README','QuickStart','Components','Appearance','Profiles','Architecture','Checks'].map(n=>'Documentation/'+n+'.md')]) {
      assert(fs.existsSync(path.join(project,file)),file)
      links(path.join(project,file))
    }
    if(choices.includes('--themes')) {
      const palette=read(path.join(project,'src/Themes/Presets.luau')).split('Presets.names =')[0]
      const names=[...palette.matchAll(/values=\{([^}]+)\}/g)].flatMap(m=>JSON.parse('['+m[1]+']'))
      assert.deepEqual(names.slice(0,3),['Default','Light','Midnight'])
      assert.equal(names.length,10)
      assert.equal(new Set(names).size,10)
      const documented=read(path.join(project,'Components.md')).split('## Theme catalog')[1].split('## What a profile restores')[0]
      assert(documented.includes('| Core | '+names.slice(0,5).join(', ')+' |'))
      assert(documented.includes('| More | '+names.slice(5).join(', ')+' |'))
    }
    checkInstallExample(path.join(project,'README.md'),'TestLib')
    const model=read(path.join(project,'TestLib.rbxmx'))
    if (!original) original=model
    const focused=mode[0]==='--only'
    const comparison=mode[0]==='--gallery'||mode[0]==='--leny'
    assert.equal(model===original,!focused&&!comparison&&!choices.includes('--settings')&&!choices.includes('--components'))
    if(!focused&&!comparison){
      assert.deepEqual(JSON.parse(read(path.join(project,'Selection.json'))),Object.fromEntries(Object.keys(catalog).map(k=>[k,[1]])))
      assert(!model.includes('Outline tick'))
      for(const family of Object.keys(catalog)){
        const sample=read(path.join(project,'Examples',family+'.client.luau'))
        assert(!sample.includes('-- Design and animation examples.'),family+' shows the gallery in a single-design project')
      }
    }
    assert(model.includes('TestLibProfileStorage') && !model.includes('LenyProfileStorage'))
    assert(!model.includes('class="Script"') && !model.includes('class="LocalScript"'))
    for(const file of ['README.md','Variants.md','Flow.md','Components.md','AGENTS.md']) links(path.join(project,file))
    const files=fs.readdirSync(project).filter(f=>f.endsWith('.rbxmx'))
    assert.equal(files.length,mode[0]==='--leny'?3:4)
    const source=files.map(f=>read(path.join(project,f)))
    run([path.join(project,'build.mjs')])
    assert.deepEqual(source,files.map(f=>read(path.join(project,f))))
    // Check both the generated folder and the XML property that controls automatic startup.
    run([path.join(project,'build.mjs'),'--examples'])
    const bundle=read(path.join(project,'TestLibExamples.rbxmx'))
    assert(!bundle.includes('_Preview') && !model.includes('_Preview'))
    assert(!fs.existsSync(path.join(project,'Examples/Preview.luau')))
    const chosen=comparison ? null : JSON.parse(read(path.join(project,'Selection.json')).replace(/^\uFEFF/,''))
    const shipped=samples.filter(file=>(comparison || file!=='Onyx.client.luau') && (!focused || file!=='Switch.client.luau'))
    assert.equal((bundle.match(/class="LocalScript"/g)||[]).length,shipped.length)
    assert.equal((bundle.match(/<bool name="Disabled">true<\/bool>/g)||[]).length,shipped.length)
    assert(!bundle.includes('<bool name="Disabled">false</bool>'))
    const sampleIndex=path.join(project,'Examples/README.md')
    links(sampleIndex)
    const projectAPI=read(path.join(project,'Components.md'))
    for (const file of shipped) {
      assert(projectAPI.includes('](Examples/'+file+')'),file+' missing from the project API')
      const content=read(path.join(project,'Examples',file))
      assert(!helpers.test(content) && content.includes('Library:mount()'))
      assert(read(sampleIndex).includes(']('+file+')'),file+' missing from project index')
      assert(content.includes('script.Parent:FindFirstChild("TestLib")') && !/\bLeny\./.test(content),file+' uses the wrong module')
      assert(bundle.includes('<![CDATA['+content.replaceAll(']]>',']]]]><![CDATA[>')+']]>'),file+' mismatch in folder')
      const expected=Object.fromEntries(Object.entries(sampleDesigns[file])
        .map(([key,ids])=>[key,comparison?ids:chosen[key]])
        .filter(([,ids])=>ids.length>1))
      checkDirect(file,content)
      const comparisonPath=path.join(project,'Tests','Comparisons',file)
      assert.equal(fs.existsSync(comparisonPath),Object.keys(expected).length>0,file+' optional comparison')
      if(Object.keys(expected).length) {
        const gallery=read(comparisonPath)
        assert.deepEqual(declarations(gallery),expected,file+' comparison must retain the requested designs in order')
        assert(!bundle.includes(gallery),file+' leaked test pages into the component folder')
      }
      if(focused) {
        assert(!content.includes('Full kit default.'),file+' forces an unavailable default')
        assert(!/^\s*if UI\.types\.\w+\[\d+\]/m.test(content),file+' offers an excluded alternative')
      }
    }
    run(cli(),false)
    const main=read(path.join(project,'src/MainExample.client.luau'))
    assert.equal(main.includes('Browse variants'),comparison)
    if(comparison) assert(main.includes('Checkbox = 1') && main.includes('Section = 1') && main.includes('UI.animations'))
    if(focused){
      assert(model.includes('projectDefaults = table.freeze({Checkbox = 12, Slider = 1, Section = 2, ColorPicker = 4})'))
      assert.deepEqual(JSON.parse(read(path.join(project,'Selection.json'))).Checkbox,[12,1])
      const primary=read(path.join(project,'Examples/Checkbox.client.luau'))
      assert(primary.includes(':createCheckbox(') && !primary.includes('CheckboxTypes'))
      assert(read(path.join(project,'Tests/Comparisons/Checkbox.client.luau')).includes('local CheckboxTypes = {12, 1}'))
      assert(!read(path.join(project,'Examples/Dropdown.client.luau')).includes('DropdownTypes'))
      assert(main.includes('createCheckbox') && main.includes('createColorPicker') && !main.includes('createDropdown'))
      assert(read(path.join(project,'README.md')).includes('| Checkbox | 12 | 12, 1 |'))
      const manual=read(path.join(project,'Variants.md'))
      assert(manual.includes('| Checkbox | 12 · Pixel tick | 1 · Inset tick |'))
      assert(!manual.includes('Outline tick') && !manual.includes('Browse variants'))
      assert(!read(path.join(project,'Components.md')).includes('text="Preview",type=4'))
      assert(model.includes('[12]="Pixel tick"') && !model.includes('Outline tick'))
      assert(!model.includes('local dot=ui:box(root,"Dot"'))
      assert(model.includes('local rgb={current.R') && !model.includes('local colors={"F7556C"'))
      const demo=path.join(project,'src/Demo.client.luau')
      fs.appendFileSync(demo,'\nsection:createCheckbox({text="bad",type=2})\n')
      run([path.join(project,'build.mjs')],false)
    }
    fs.rmSync(project,{recursive:true})
  }
  for (const args of [cli('--components','--no-components'),cli('--themes','--no-themes'),cli('--no-settings','--themes'),cli('--settings','--no-settings'),cli('--profiles','--no-profiles'),cli('--mobile','--desktop-only'),cli('--mobile','--mobile'),cli('--picker-popup','14'),cli('--picker-popup','1.5'),cli('--gallery','--picker-popup','2'),cli('--only','Checkbox=0'),cli('--only','Button='+(catalog.Button.length+1)),cli('--only','Bad=1'),cli('--gallery','--only','Section=1'),[generate,'CON'],[generate,'../outside']]) run(args,false)
  for(const f of ['README.md','AGENTS.md','AI-GUIDE.md','CHANGELOG.md','Examples/README.md',...fs.readdirSync(path.join(root,'Documentation')).filter(f=>f.endsWith('.md')).map(f=>'Documentation/'+f)]) links(path.join(root,f))
  for (const f of ['compare.mjs','compare.test.mjs','motion.mjs','typography.mjs','motion.test.mjs','StudioFidelity.luau','ReferenceSpec.json','VisualFidelity.md','StudioControlInput.luau','StudioRenderers.luau','StudioEditing.luau']) {
    assert(fs.existsSync(path.join(exampleProject,'Tests',f)),f+' missing from generated tests')
  }
  run([path.join(root,'Tools/compare.test.mjs')])
  run([path.join(root,'Tools/motion.test.mjs')])
  run([path.join(root,'Tools/report.mjs')])
  console.log('Passed '+count+' build and report checks, 356 single selections, '+samples.length+' component examples, both setup workflows and documentation links.')
} finally {
  fs.rmSync(scratch,{recursive:true,force:true})
}
