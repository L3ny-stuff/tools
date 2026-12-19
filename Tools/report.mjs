// Check the current run and retain earlier measurements for versioned comparisons.
import fs from 'node:fs'
import assert from 'node:assert/strict'
import {compareMotion} from './motion.mjs'
import {readCatalog} from './select.mjs'
const read=rel=>fs.readFileSync(new URL('../'+rel,import.meta.url),'utf8')
const names=dir=>fs.readdirSync(new URL('../Examples/'+dir+'/',import.meta.url))
  .filter(f=>f.endsWith('.client.luau')).map(f=>f.split('.')[0]).sort()
const data=JSON.parse(read('Documentation/Results/StudioSourceChecks.json'))
const {visual}=data
const rendering=JSON.parse(read('Documentation/Results/StudioRendering.json'))
const release=JSON.parse(read('Documentation/Results/StudioFidelity.json'))
const {version,benchmark:b,suites:s,examples,comparisons,interfaces,audit,generated}=release
const baseline=JSON.parse(read('Documentation/Results/StudioPerformance.json'))
assert(release.baseline===rendering.version && rendering.baseline===baseline.version)
assert(release.imageTests===31 && rendering.resolution.length===3)
for(const check of rendering.resolution) assert(check.regions[0].pixels>0 && check.regions[0].meanMaxChannelError>=0)
assert(rendering.resolution[2].grid==='shared' && rendering.resolution[2].gridPixels[0]===479)
for(const run of [b.renderers,generated.renderer]){
  assert(run.callbacks>=2 && run.painted>=3 && run.profileBytes>0 && run.sample1000Ms>=0)
}
assert(b.performance.recycled && b.performance.sectionRecycled && b.mainExample.workspaceRestored)
assert(Object.values(s).every(run=>!run.failure))
const equal=assert.deepEqual
const timing=JSON.parse(read('Documentation/Results/StudioVisibility.json'))
equal(baseline.baseline,timing.version)
equal(baseline.paired.map(run=>run.name),['Baseline','Next','Next','Baseline'])
for(const run of baseline.paired){
  for(const key of ['lookup','accent','apply','save','nav']){
    assert(run[key].med>0 && run[key].p95>=run[key].med)
  }
}
for(const run of [baseline.performance,b.performance]){
  for(const key of ['FullLookup','FullAccent','FullNavigation']){
    equal(run[key].n,21)
    assert(run[key].p95>=run[key].median && run[key].median>0)
  }
  assert(run.liveBindings.search && run.liveBindings.colorChanges===12 && run.liveBindings.restored===5)
  assert(run.recycled && run.sectionRecycled && run.FullLookup.entries>0)
  assert(run.thirdTour<=run.secondTour+10 && run.firstReturnUs>0)
  equal(run.visibility.reversals,timing.performance.visibility.reversals)
}
assert(baseline.sweep.workspaceRestored)
assert(baseline.classic.variants.restorePassed && baseline.classic.variants.count===timing.classic.variants.count)
assert(Object.values(baseline.suites).every(test=>!test.failure))
equal(baseline.input.failures.length,0)
equal(baseline.input.count,baseline.input.passed.length)
equal(timing.baseline,data.version)
const styles=JSON.parse(read('Framework/Components/Visibility.luau').match(/Visibility\.styles = (\{[^}]+\})/)[1].replace('{','[').replace('}',']'))
for(const [name,pair] of Object.entries(timing.runs)){
  const expected=name==='motion'?['Zoom','Slide right','Fade']:styles
  for(const style of expected)for(const run of [pair.before,pair.after]){
    equal(run[style].cpu.n,6)
    assert(run[style].frame.n>0 && run[style].frame.p95>=run[style].frame.med)
  }
  equal(pair.after.viewport,pair.before.viewport)
  assert(pair.after.nodes<pair.before.nodes)
}
equal(timing.performance.visibility.reversals,styles.length)
equal(timing.performance.visibilityMotion.reversals,3)
assert(timing.performance.recycled && timing.performance.sectionRecycled && timing.sweep.workspaceRestored)
assert(timing.interruptions.destroyed && timing.scroll.checks>0 && timing.classic.variants.restorePassed)
assert(Object.values(timing.suites).every(s=>!s.failure))
equal(timing.input.failures.length,0)
equal(timing.input.count,timing.input.passed.length)

assert(read('Framework/Library.luau').includes('version = "'+version+'"'))
for(const path of ['README.md','Documentation/StudioResults.md','Documentation/FeatureAudit.md','Documentation/Variants.md','CHANGELOG.md','Templates/README.md']){
  assert(read(path).includes(version),'Stale version in '+path)
}
const catalog=readCatalog(read('Framework/Modules/Variants.luau'))
const size=Object.values(catalog).reduce((n,items)=>n+items.length,0)
const layouts=JSON.parse('['+read('Framework/Modules/Appearance.luau').match(/local layouts=\{([^}]+)\}/)[1]+']')
const presets=Array.from(read('Framework/Modules/LayoutPresets.luau').matchAll(/^add\("([^"]+)"/gm),m=>m[1])
const holders=JSON.parse('['+read('Framework/Modules/PageTabs.luau').match(/Tabs.names=table\.freeze\(\{([^}]+)\}/)[1]+']')
const menus=JSON.parse('['+read('Framework/Views/PickerPopup.luau').match(/View.names=table\.freeze\(\{([^}]+)\}/)[1]+']')
const orders=JSON.parse('['+read('Framework/Modules/PickerLayout.luau').match(/local names=\{([^}]+)\}/)[1]+']')
equal(b.variants.count,size)
assert(b.variants.restorePassed && b.interactive.restorePassed && b.coverage.restorePassed)
equal(b.coverage.count.sectionAlignment,layouts.length)
equal(b.coverage.count.subtabLayouts,layouts.length*2)
equal(b.coverage.count.pickerCombinations,orders.length*catalog.ColorPicker.length)
equal(b.pickerPopups.menus,menus.length*orders.length*catalog.ColorPicker.length)
equal(b.pickerPopups.profiles,menus.length)
assert(b.pickerPopups.design && b.pickerPopups.invalid>=6)
equal(b.holders.styles,holders.length)
equal(b.holders.restores,holders.length)
assert(b.holders.groups.profile && b.holders.groups.autoload && b.holders.groups.legacy)
assert(b.holders.indicators.cleaned && b.holders.indicators.maxGapError<=1.1 && b.holders.indicators.maxEdgeError<=1.6)
equal(b.holders.indicators.marks,holders.slice(13,24).length*3*4*3)
assert(b.inlineTabs.profile && b.inlineTabs.markAnchor && b.inlineTabs.arrows)
equal(b.inlineTabs.drops,layouts.length*3)
equal(b.headerStyles.layouts,layouts.length)
equal(b.subtabDrag.layouts,layouts.length)
assert(b.settingsReview.profile && b.settingsReview.cleanup.holdReleases===1)
for(const k of ['timers','repeated','registries']) assert(b.settingsReview.cleanup[k],k)
equal(b.settingsReview.tabList,'1A1D21')
equal(b.settingsReview.iconRail,'20252B')
assert(b.effects.stable && b.effects.classic && b.effects.legacy && b.effects.defaults.returned)
equal(b.effects.defaults.width,840);equal(b.effects.defaults.height,660)
equal(b.effects.defaults.blur,26);equal(b.effects.defaults.opacity,64)
assert(b.effects.palettes.minContrast>=4.5 && b.effects.palettes.restores===b.effects.palettes.count)
assert(b.effects.palettes.light>0 && b.effects.palettes.dark>0)
equal(b.presets.choices,presets.length);equal(b.presets.sizes,presets.length*3)
equal(b.presets.restores,presets.length);assert(b.presets.locked && b.presets.classicRestored)
equal(b.windowDrag.layouts,layouts.length);equal(b.windowDrag.presets,presets.length)
assert(b.windowDrag.restored && b.windowDrag.mobile.restored && b.windowDrag.mobile.cases>=layouts.length*8)
assert(s.Visual.cases>=layouts.length*9 && s.Visual.aligned===s.Visual.cases && s.Visual.maxEdgeError<=1)
assert(s.Persistence.fresh && s.Persistence.deferred && s.Persistence.rejectedWrite && s.Persistence.importLimitKiB===512)
assert(s.Variants.restored && s.LayoutPersistence.aligned && s.Tabs.profile)
equal(s.Tabs.roundTrips,layouts.length*2)
assert(s.Construction.direct.initialInstances>s.Construction.deferred.initialInstances)
equal(s.Construction.direct.finalInstances,s.Construction.deferred.finalInstances)
equal(b.editing.layouts,layouts.length)
assert(b.editing.checks>=174 && b.editing.bytes>0)
for(const key of ['graphEdit','sample','append','sectionMove'])assert(Number.isFinite(b.editing.us[key]) && b.editing.us[key]>=0)
const review=Object.values(release.comparisonReview)
assert(review.length===10 && review.every(x=>x.entries>0 && x.pages>=9))
assert(release.comparisonReview.ColorPicker.popupMenus===menus.length*8)
assert(release.comparisonReview.Keybind.entries===catalog.Keybind.length*8)
const inputs=b.controlInput
assert(release.typographyTests===7 && release.motionTests===8)
const f=b.fidelity
assert(f.alignments>=110 && f.labels>=86 && f.maxEdgeError<=1.1 && f.popups===10 && f.restored)
equal(f.scales.map(x=>x.requested),[65,85,100,115,150])
assert(f.fonts.Pixel.width>0 && f.watermarks===3 && b.titleSettings.reload && b.titleSettings.reset)
assert(compareMotion(f.expected,f).pass,'Tab trace no longer matches the target')
assert(b.variants.keybindVisibility && b.variants.watermark && generated.fidelity.restored)
assert(generated.focused.fidelity.restored && !Object.keys(generated.focused.input.failures).length)
equal(generated.focused.defaults,{section:31,key:4,picker:21,menu:12})
for(const test of ['Keybind2','Keybind3','Keybind4','Picker12','Picker13','Dropdown23','Dropdown24','ColorAlpha','PanelTabs31','PanelTabs32','PanelTabs33','PanelTabs34'])
  assert(inputs.passed.includes(test),test)
equal(Object.keys(inputs.failures),[])
equal(new Set(inputs.passed).size,inputs.count)
const methods=Array.from(read('Framework/Components/Section.luau').matchAll(/function Section:create(\w+)\(/g),m=>m[1])
const special={Control:'Renderer',Picker:'ColorPicker',Label:'Display',Divider:'Display',Paragraph:'Display',Progress:'Display'}
for(const m of methods)assert(inputs.passed.includes(special[m]??m),'Add an input case for '+m)
for(const m of ['ColorMotion','SectionDock','SectionTabs','Touch','TouchDock','TouchGraph','MultiSelect'])assert(inputs.passed.includes(m),m)
assert(inputs.events>=inputs.count)
for(const [group,expected] of [[examples,names('Components')],[comparisons,names('Comparisons')],[interfaces,['DesignShowcase','Gallery','MainExample']]]){
  equal(Object.keys(group).sort(),expected)
  for(const entry of Object.values(group))assert(entry.reopened && entry.pages>=1 && entry.bytes>0 && entry.edited>=0)
}
equal(Object.keys(audit).sort(),names('Components'))
assert(interfaces.MainExample.workspaceRestored,'Rerun the main example profile and motion-page checks')
const perf=b.performance
equal(perf.pages,interfaces.MainExample.pages)
equal(interfaces.MainExample.values,interfaces.MainExample.edited)
assert(read('Tools/StudioBenchmark.luau').includes('output.mainExample.workspaceRestored'))
const doc=read('Documentation/FeatureAudit.md')
for(const [name,a] of Object.entries(audit)){
  equal(a.profiles,1)
  assert(doc.includes('| ['+name+'](../Examples/Components/'+name+'.client.luau) | '+a.values+' | '+a.mutated+' | '+a.temporary+' |'),name+' audit')
}
for(const [key,label] of Object.entries({values:'stored entries',mutated:'deliberate value changes',temporary:'temporary controls'})){
  const total=Object.values(audit).reduce((sum,v)=>sum+v[key],0)
  assert(doc.includes(total+' '+label),'Wrong total for '+key)
}
assert(visual.identical.pass && visual.identical.regions[0].changed===0)
assert(!visual.different.pass && visual.different.regions.some(r=>!r.pass && r.changed>0))
assert(generated.input.count===inputs.count)
equal(generated.input.events,inputs.events)
equal(generated.input.passed.slice().sort(),inputs.passed.slice().sort())
equal(Object.keys(generated.input.failures),[])
equal(generated.edit.layouts,layouts.length)
equal(generated.edit.checks,b.editing.checks)
assert(!visual.edited.pass && !visual.edited.resized && visual.edited.ignored===0)
const region=(report,name)=>report.regions.find(r=>r.name===name)
assert(!region(visual.edited,'Graph').pass && region(visual.edited,'Chart').changed===0)
equal(visual.edited.reference,visual.undo.reference)
equal(visual.edited.actual,visual.undo.actual)
assert(visual.undo.pass && visual.undo.ignored===0 && visual.undo.regions.every(r=>r.changed===0))
const summary=read('Documentation/StudioResults.md')
const checks=read('Documentation/Checks.md')
for(const suite of ['Search','PageFilter','Tabs']){
  assert(s[suite] && checks.includes('](../Tools/Studio'+suite+'.luau)'),suite+' needs a result and instructions')
}
const totals=(label,groups)=>{
  const records=groups.flatMap(group=>Object.values(group))
  const fields=['pages','values','edited'].map(key=>records.reduce((sum,entry)=>sum+entry[key],0))
  const row=[label,records.length,...fields.map(n=>n.toLocaleString('en-US'))]
  assert(summary.includes('| '+row.join(' | ')+' |'),'Update Studio results for '+label)
}
totals('Component examples',[examples])
totals('Comparison scripts',[comparisons])
totals('Main example, gallery and showcase',[interfaces])
totals('Total',[examples,comparisons,interfaces])
for(const [name,samples] of [['Full preset on two short pages',b.layoutPreset],['Layout only on the interactive window',b.interactive.layoutOnly]]){
  const means=samples.split(',').map(Number)
  assert(means.every(n=>n>0 && Number.isFinite(n)))
  assert(summary.includes('| '+name+' | '+means.map(n=>n.toLocaleString('en-US')).join(' | ')+' |'),'Update '+name)
}
const StudioEditing=b.editing,StudioVisual=s.Visual
for(const number of [inputs.count,inputs.events,StudioEditing.checks,b.variants.count,StudioVisual.cases]){
  assert(summary.includes(String(number)),number+' missing from results')
}
console.log('Verified '+version+' with '+size+' variants, '+inputs.count+' input cases, '+StudioEditing.checks+' editing checks and '+Object.keys(examples).length+' example profiles.')
