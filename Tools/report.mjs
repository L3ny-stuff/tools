// Validate a saved Studio batch without Studio, a network connection or dependencies.
import fs from 'node:fs'
import assert from 'node:assert/strict'
import {readCatalog} from './select.mjs'

const read=rel=>fs.readFileSync(new URL('../'+rel,import.meta.url),'utf8')
const data=JSON.parse(read('Documentation/Results/StudioMeasurements.json'))
const {tests,workloads,runs,samples}=data
const catalog=readCatalog(read('Framework/Modules/Variants.luau'))
const releaseSize=Object.values(catalog).reduce((n,items)=>n+items.length,0)
// Freeze the catalog dimensions of the archived study.
const size=162
const appearance=read('Framework/Modules/Appearance.luau')
const layouts=JSON.parse('['+appearance.match(/local layouts=\{([^}]+)\}/)[1]+']')
const historicalLayouts=layouts.slice(0,14)
const styles=appearance.split('local recipes={')[1].split('\n}')[0].match(/^\s*\{"/gm).length
const orders=JSON.parse('['+read('Framework/Modules/PickerLayout.luau').match(/local names=\{([^}]+)\}/)[1]+']')
assert(read('Documentation/StudioResults.md').includes(data.version))
assert.equal(runs.length,2*historicalLayouts.length)
assert.equal(workloads.length,runs.length)
assert.equal(tests.StudioVariants.variants+20,size)
assert.equal(tests.StudioInteractive.combinations,historicalLayouts.length*24)
assert.equal(tests.StudioVisual.cases,(historicalLayouts.length+1)*9)
assert.equal(tests.StudioVisual.aligned,tests.StudioVisual.cases)
assert(tests.StudioVisual.maxEdgeError<=1.01 && tests.StudioLayoutPersistence.aligned)
assert.equal(tests.StudioCoverage.count.sectionAlignment,historicalLayouts.length)
assert.equal(tests.StudioCoverage.count.subtabLayouts,historicalLayouts.length*2)
const drop=tests.StudioSubtabDrag
assert.equal(drop.layouts,historicalLayouts.length)
assert.equal(drop.roundTrips,2*historicalLayouts.length+1)
assert.equal(drop.rejected,4*historicalLayouts.length)
assert(drop.standalone && drop.original && drop.autoReload && drop.legacy && drop.pinned)
for (const value of [drop.pageUs,drop.dockUs]) assert(Number.isFinite(value) && value>=0)
assert.equal(tests.StudioLayoutPersistence.layouts,historicalLayouts.length)
assert.equal(tests.StudioLayoutPersistence.shown+tests.StudioLayoutPersistence.hidden,historicalLayouts.length)
assert(tests.StudioLayoutPersistence.legacy)
assert.equal(tests.StudioCoverage.count.pickerCombinations,orders.length*10)
// The original timing study exercised the 58 examples shipped at the time.
assert.equal(tests.SampleResults.samples,58)
assert.equal(tests.SampleResults.profiles,tests.SampleResults.samples)
assert(tests.SampleResults.values>0 && tests.SampleResults.temporary>0)
assert(tests.ExampleInteractions.console && tests.ExampleInteractions.rebuild && tests.ExampleInteractions.pages===7 && tests.ExampleInteractions.replay>0)
assert(tests.StudioCoverage.restorePassed && tests.StudioVariants.restored && tests.DemoRun.holderRestored)
assert.deepEqual(tests.Generation.standard.defaults,Object.fromEntries(Object.keys(catalog).map(k=>[k,1])))
assert(tests.Generation.standard.loaded && tests.Generation.reference.loaded)
assert(tests.Generation.multiple.loaded && tests.Generation.multiple.default===12 && tests.Generation.multiple.entries===16)
assert(tests.BenchmarkIntegration.coverage && tests.BenchmarkIntegration.restore && tests.BenchmarkIntegration.subtabs)
assert.equal(tests.BenchmarkIntegration.variants,size)
assert.equal(tests.StudioSourceCheck.disabled,tests.SampleResults.samples)
assert(tests.StudioSourceCheck.enabled && tests.StudioSourceCheck.bad.length===0)
for(const key of ['tabInsets','tabRadius','holder','dockSize','headerOrder','configVisibility','settingsPages','feedback','fullRestore']){
  assert(tests.StudioCoverage.count[key]>0 && Number.isFinite(tests.StudioCoverage.us[key]),key)
}
const seen=new Set()
const metrics={}
for(const [i,r] of runs.entries()){
  const [layout,tabs,pages,rows,scale,records,deferred]=workloads[i]
  assert(historicalLayouts.includes(layout) && typeof deferred==='boolean' && scale>0)
  assert.equal(tabs*pages*rows,960)
  assert.equal(r.features.layout,layout)
  assert.equal(r.features.records,records)
  assert.equal(typeof r.firstOpen==='number',deferred)
  seen.add(layout+'-'+deferred)
  for(const k of ['lastControl','lastPage','lastRail','selectedPage','selectedRail']) assert(r[k],layout+' '+k)
  assert.equal(r.variants.count,size)
  for(const group of ['features','variants','interactive']) assert(r[group].restorePassed,layout+' '+group)
  for(const key of ['style','geometry','spacing','header','holder','pickerOrder','motion','background','curve','gridFilter','selectors','barUpdate','flyout','restore']){
    const values=r.interactive[key].split(',').map(Number)
    assert.equal(values.length,samples)
    assert(values.every(v=>Number.isFinite(v)&&v>=0),key)
    ;(metrics[key]??=[]).push(...values)
  }
}
assert.equal(seen.size,runs.length)
console.log('Validated '+runs.length+' workloads, '+size+' designs and '+24*historicalLayouts.length+' style/layout combinations.')
console.log('Historical run restored '+tests.SampleResults.profiles+' sample profiles and '+drop.roundTrips+' cross-window placements.')
console.log('Pooled medians in microseconds per operation')
for(const [name,values] of Object.entries(metrics)){
  values.sort((a,b)=>a-b)
  console.log(name,(values[Math.floor((values.length-1)/2)]+values[Math.floor(values.length/2)])/2)
}

// Keep the source release checks distinct from the original timing study.
const sourceChecks=JSON.parse(read('Documentation/Results/StudioSourceChecks.json'))
assert(read('Framework/Library.luau').includes('version = "'+sourceChecks.version+'"'))
const batch=sourceChecks.tests
const presetNames=Array.from(read('Framework/Modules/LayoutPresets.luau').matchAll(/^add\("([^"]+)"/gm),m=>m[1])
assert(presetNames.length>0 && presetNames[0]==='Classic' && new Set(presetNames).size===presetNames.length)
assert.equal(batch.Presets.choices,presetNames.length)
assert.equal(batch.Presets.restores,presetNames.length)
assert.equal(batch.Presets.sizes,3*presetNames.length)
assert(batch.Presets.locked && batch.Presets.onyx)
assert.equal(batch.Presets.fullHeight,5)
assert.equal(batch.Variants.variants+catalog.Section.length,releaseSize)
assert.equal(batch.Variants.panels,catalog.ColorPicker.length+catalog.Dropdown.length)
assert.equal(batch.Coverage.count.pickerCombinations,orders.length*catalog.ColorPicker.length)
assert(batch.SurfaceEffects.classic && batch.SurfaceEffects.stable && batch.SurfaceEffects.legacy && batch.SurfaceEffects.restores===3)
assert.equal(batch.SurfaceEffects.modes,4*batch.SurfaceEffects.groups)
assert.equal(batch.SurfaceEffects.groups,14)
assert.equal(batch.FocusedBuild.defaults,Object.keys(catalog).length)
const integrated=batch.AllIntegration
const drag=batch.WindowDrag
assert.equal(drag.presets,presetNames.length)
assert(drag.restored && drag.protected>=5 && drag.docked>0 && integrated.windowDrag)
// Compare by name. Matching counts alone can conceal a missing or renamed layout.
const customNames=Object.keys(drag.projectCases)
assert(customNames.length && drag.generated.passed && drag.generated.restored)
for(const [group,names,records] of [
  ['layouts',layouts,drag.byLayout],
  ['presets',presetNames,drag.byPreset],
  ['custom',customNames,drag.byCustom]
]){
  assert.equal(drag[group],names.length,group+' handler checks')
  assert.equal(drag.generated[group],names.length,group+' generated checks')
  assert.deepEqual(Object.keys(records).sort(),[...names].sort(),group+' handler coverage')
  assert.deepEqual(Object.keys(drag.mouse[group]).sort(),[...names].sort(),group+' mouse coverage')
  for (const name of names) {
    const {normal,compact}=records[name]
    assert(normal.target && compact.target==='MoveWindow',group+' '+name+' drag targets')
    assert.deepEqual([normal.dx,normal.dy,compact.dx,compact.dy],[24,12,-24,-12],group+' '+name+' drag distance')
    const [dx,dy]=drag.mouse[group][name]
    assert((dx===36 || dx===-36) && dy===dx*20/36,group+' '+name+' pointer movement')
  }
}
console.log('Verified window dragging across '+drag.layouts+' layout modes, '+drag.presets+' presets and '+drag.custom+' project cases.')
// Handler coverage and simulator input are independent. A desktop resize cannot
// stand in for touch routing, even if it has identical viewport dimensions.
const mobile=JSON.parse(read('Documentation/Results/StudioMobileChecks.json'))
const views=['phonePortrait','phoneLandscape','tabletPortrait','tabletLandscape']
const expectedMobile=views.length*(layouts.length+presetNames.length+customNames.length)
assert.equal(mobile.source,'Roblox Studio Device Simulator')
assert.equal(mobile.version,sourceChecks.version)
assert.equal(mobile.nativeCases,expectedMobile)
for(const run of [mobile.benchmark,mobile.generated]){
  assert.equal(run.cases,expectedMobile)
  assert(run.scaled && run.restored && run.titleBounds)
  assert.deepEqual(Object.keys(run.viewports).sort(),[...views].sort())
}
assert.deepEqual(Object.keys(mobile.touch).sort(),[...views].sort())
for(const view of views){
  const sample=mobile.touch[view]
  const [width,height]=sample.safeArea
  assert(sample.device && width>0 && height>0 && (width>height)===view.endsWith('Landscape'),view)
  for(const [group,names,records] of [
    ['layouts',layouts,mobile.handlers.byLayout],
    ['presets',presetNames,mobile.handlers.byPreset],
    ['custom',customNames,mobile.handlers.byCustom]
  ]){
    assert.deepEqual(Object.keys(records).sort(),[...names].sort(),group+' mobile handler coverage')
    assert.deepEqual(Object.keys(sample[group]).sort(),[...names].sort(),view+' '+group+' touch coverage')
    for(const name of names){
      const marker=view+' '+group+' '+name
      const h=records[name][view]
      assert(h.target && h.grip===-4,marker+' header and grip')
      assert.deepEqual([h.dx,h.dy,h.resizeX,h.resizeY],[4,2,-32,-16],marker+' handler result')
      const [move,resize]=sample[group][name]
      assert(['TitleBar','DockTitle'].includes(move[0]),marker+' title')
      assert.deepEqual(move.slice(1),['Touch',true,5,5,0,0],marker+' move')
      assert.deepEqual(resize,['WindowResize','Touch',true,5,5,-32,-16],marker+' resize')
    }
  }
  for(const name of ['Classic','Onyx']){
    const [grip,resize]=sample.hidden[name]
    assert.deepEqual(grip,['MoveWindow','Touch',true,5,5,0,0],view+' '+name+' grip')
    assert.deepEqual(resize,['WindowResize','Touch',true,5,5,-32,-16],view+' '+name+' compact resize')
  }
}
const controls=mobile.controls
assert.deepEqual(Object.keys(controls.touch).sort(),[...views].sort())
for(const view of views){
  for(const source of ['benchmark','generated','touch']){
    const row=controls[source][view]
    assert(row.stable && row.check && row.toggle && row.scroll>0,source+' '+view+' stationary window and controls')
    assert.equal(row.presses,1)
    assert.equal(row.choice,'Night')
    assert.equal(row.input,'Mobile')
    assert(row.color && row.color!=='4087f5')
    if(source==='touch'){
      for(const key of ['check','toggle','slider','range','choice','color','input','button','scroll']){
        assert(row.touches[key],view+' missing touch on '+key)
      }
      assert(Math.abs(row.slider-72)<=2 && Math.abs(row.low-34)<=2 && Math.abs(row.high-68)<=2,view+' slider values')
    }else{
      assert.deepEqual([row.slider,row.low,row.high,row.color],[72,35,70,'f07837'])
    }
  }
}
console.log('Verified eight mobile controls, scrolling, stable window bounds and profile restore in four views.')
assert.deepEqual(mobile.rotation.before,mobile.rotation.restored)
assert.deepEqual(mobile.rotation.before,[11,130,357,454])
assert.deepEqual(mobile.top.hidden,['Window','Touch',true,18,9,0,0])
assert.deepEqual(mobile.top.visible,['TitleBar','Touch',true,18,9,0,0])
console.log('Verified '+expectedMobile+' simulator touch drag and resize cases, hidden grips, title bounds and rotation.')
assert.equal(Object.keys(drag.mouse.additional).length,11)
for (const move of Object.values(drag.mouse.additional)) assert.deepEqual(move.shift,[28,12])
assert.equal(Object.keys(drag.mouse.protected).length,7)
for (const item of Object.values(drag.mouse.protected)) assert.deepEqual(item.delta,[0,0])
assert.deepEqual(drag.mouse.smooth,[52,28])
assert.equal(drag.mouse.restoreError,0)
assert(batch.Customization.classic && batch.Customization.profile && batch.Customization.padding===4)
assert.equal(batch.Customization.layouts,layouts.length)
assert.equal(batch.Customization.headerDrops,layouts.length*2)
assert.equal(batch.Customization.profiles,presetNames.length)
assert.equal(integrated.profiles,presetNames.length)
assert.equal(batch.Customization.shortcuts,18)
assert(integrated.settings && batch.SettingsReview.columns && batch.SettingsReview.profile)
assert.equal(batch.SettingsReview.windowValues,6)
assert.equal(batch.SettingsReview.sidebarValues,6)
const construction=batch.Construction
assert.equal(construction.sliders,24)
assert.equal(construction.pairs,6)
assert(construction.direct.initialInstances>construction.deferred.initialInstances)
assert.equal(construction.direct.finalInstances,construction.deferred.finalInstances)
for (const mode of [construction.direct,construction.deferred]) {
  for(const metric of ['mount','open','revisit']){
    assert.equal(mode[metric].length,construction.pairs)
    assert(mode[metric].every(v=>Number.isFinite(v) && v>=0))
  }
}
assert(batch.SettingsReview.compact && batch.SettingsReview.docked===4)
assert(batch.SettingsReview.footer && batch.SettingsReview.legacy && batch.SettingsReview.invalid>=9)
assert(integrated.restore && integrated.coverage && integrated.variants===releaseSize)
assert.equal(integrated.subtabs,batch.SubtabDrag.roundTrips)
assert.equal(integrated.effects,batch.SurfaceEffects.modes)
assert.equal(integrated.presets,batch.Presets.restores)
assert.equal(integrated.holders,batch.PageHolders.restores)
const installed=batch.Installed
assert.equal(installed.client.version,sourceChecks.version)
assert(installed.entries>0 && !installed.diff.length && installed.client.main && installed.client.visible)
assert(!installed.client.enabled && !installed.client.tests)
assert.equal(installed.client.examples,Object.keys(batch.Examples).length)
assert(batch.FocusedBuild.profile && batch.FocusedBuild.popups===2)
assert.equal(batch.MainGallery.motionControls,(releaseSize-catalog.Section.length-catalog.Divider.length)*7)
for(const [family,items] of Object.entries(catalog)) {
  const motion=batch.MotionExamples[family]
  assert.equal(motion.entries,items.length*8,family)
  assert.equal(motion.pages,family==='ColorPicker'?10:9)
}
// The opacity drag comparison belongs to the archived 1.5.0 client run.
const archive=data.opacityDragBaseline
assert.equal(archive.version,'1.5.0')
for(const run of [archive.OpacityDrag.before,archive.OpacityDrag.after]) assert(run.us.length===9 && run.before===run.after)
const menus=JSON.parse('['+read('Framework/Views/PickerPopup.luau').match(/View.names=table\.freeze\(\{([^}]+)\}/)[1]+']')
assert.equal(batch.PickerPopups.layouts,menus.length)
assert.equal(batch.PickerPopups.profiles,menus.length)
assert.equal(batch.PickerPopups.small,3*menus.length)
assert.equal(batch.PickerPopups.menus,menus.length*catalog.ColorPicker.length*orders.length)
assert(batch.PickerPopups.design && batch.PickerPopups.invalid>=6)
assert.equal(batch.MotionExamples.ColorPicker.popupMenus,menus.length*8)
assert.equal(batch.ExampleInstallations.identical,Object.keys(batch.Examples).length)
for (const sample of Object.keys(batch.Examples)) {
  const pair=batch.ExampleInstallations.startup[sample]
  assert(pair.standaloneUs>0 && pair.folderUs>0 && pair.standaloneInstances>0 && pair.folderInstances===pair.standaloneInstances)
  const file='Examples/Comparisons/'+sample+'.client.luau'
  if(!fs.existsSync(new URL('../'+file,import.meta.url))) continue
  const source=read(file)
  const lists=[...source.matchAll(/local (\w+)Types = \{[\d, ]+\}/g)]
  if (!lists.length) continue
  const count=lists.reduce((sum,[,key])=>sum+catalog[key].length,0)
  assert.equal(batch.MotionExamples[sample].entries,count*(sample==='Animations'?7:8),sample+' comparison coverage')
}
assert.equal(batch.ExampleInstallations.focused.Checkbox,16)
assert.equal(batch.ExampleInstallations.focused.Dropdown,1)
assert.equal(integrated.menus,menus.length)
assert.equal(integrated.inline,layouts.length*3)
assert(integrated.grouped && batch.HeaderStyles.grouped && batch.HeaderStyles.profile)
assert.equal(batch.HeaderStyles.layouts,layouts.length)
assert.equal(batch.HeaderStyles.lines,4)
assert(batch.HeaderStyles.headings>=6 && batch.HeaderStyles.corners>=5)
assert.equal(batch.FocusedBuild.popupType,7)
assert(batch.InlineTabs.profile && batch.InlineTabs.short<batch.InlineTabs.larger && batch.InlineTabs.larger<batch.InlineTabs.long)
assert.equal(batch.InlineTabs.alignments,24)
assert.equal(batch.InlineTabs.compact,3)
assert.equal(batch.InlineTabs.layouts,layouts.length)
assert.equal(batch.InlineTabs.drops,layouts.length*3)
const holders=JSON.parse('['+read('Framework/Modules/PageTabs.luau').match(/Tabs.names=table\.freeze\(\{([^}]+)\}/)[1]+']')
// Keep the historical batch intact. Validate the current catalog against a fresh full Studio run.
for(const key of ['styles','restores','docks']) assert.equal(batch.PageHolders[key],batch.InlineTabs.styles)
assert(batch.PageHolders.dropdown)
const current=JSON.parse(read('Documentation/Results/StudioDashboard.json'))
for(const key of ['styles','restores','docks']) assert.equal(current.holders[key],holders.length)
assert.equal(current.holders.alignments,(holders.length-13)*3)
assert(current.holders.dropdown && current.inlineTabs.markAnchor && current.inlineTabs.arrows)
for(const record of [batch.IndicatorReview,current.holders]){
  const groups=record.groups
  assert(groups.profile && groups.autoload && groups.legacy && groups.selector)
  assert(groups.layouts>=11 && groups.changes>=6 && groups.options===4)
  const marks=record.indicators
  assert(marks.cleaned && marks.switches===20 && marks.dots>=84 && marks.icons===12)
  assert.equal(marks.marks,(holders.length-13)*3*4*3)
  assert(marks.maxGapError<=1.1 && marks.maxEdgeError<=1.6,'Subtab indicators drifted from the rendered label')
}
assert.equal(current.coverage.count.holder,6)
assert(current.interactive.restorePassed)
console.log('Verified responsive subtab groups and saved indicator gap settings, including fresh autoload.')
console.log('Verified leading dots and compact indicators on plain labels, icons and groups across four scales.')
assert.equal(current.inlineTabs.styles,holders.length)
assert.equal(current.inlineTabs.drops,layouts.length*3)
assert.equal(current.variants.count,releaseSize)
assert(current.variants.restorePassed && current.coverage.restorePassed && current.presets.classicRestored)
assert.equal(current.presets.choices,layouts.length)
assert.deepEqual(current.presets.menu,{presets:10,layouts:10,styles:10})
assert.equal(current.presets.restores,current.presets.choices)
assert.equal(current.presets.sizes,current.presets.choices*3)
assert(current.presets.buttonGaps.x>=8 && current.presets.buttonGaps.y>=8)
assert(current.headerStyles.settingsWide>current.headerStyles.settingsCompact)
assert(current.settingsReview.profile && current.subtabDrag.autoReload)
const interaction=current.settingsReview.feedback
assert.equal(typeof interaction.animated,'boolean')
assert.deepEqual(batch.InteractionReview.feedback,interaction,'Isolated and integrated Settings checks differ')
console.log("Verified group transitions, scale presets, exact entry, rejected values and profile reload.")
for(const [key,value] of Object.entries({resizes:7,interruptions:true,motionOff:true,invalid:5,preset:125,exact:113,reload:true}))
  assert.equal(interaction[key],value,'Settings interaction '+key)
for(const key of ['cancel','singlePrompt','profile','isolated']) {
  assert.equal(current.settingsReview.destroyUI[key],true,'Destroy UI '+key)
}
assert(read('Framework/Components/Settings.luau').includes('Settings/Keybinds/Destroy UI'))
assert(read('Examples/Components/Settings.client.luau').includes('Library:destroy()'))
const closeTest=batch.DestroyUI
for(const mode of ['standard','expanded','custom']) {
  const {cancel,confirm}=closeTest.views[mode]
  assert(cancel.visible && cancel.flags && !cancel.dialog && cancel.other && cancel.saved,mode+' cancellation')
  assert(!confirm.visible && !confirm.keys && !confirm.flags && !confirm.dialog && confirm.other && confirm.saved,mode+' destruction')
}
assert.equal(closeTest.persistence.writes,0)
assert(closeTest.stress.external>=3 && closeTest.stress.explicit>=3 && closeTest.stress.liveWatermark)
assert.equal(closeTest.stress.openDropdown,closeTest.stress.external+closeTest.stress.explicit)
assert(closeTest.stress.tabListRestored && closeTest.stress.iconRailRestored)
assert(closeTest.mainExample.cancel.visible && closeTest.mainExample.confirm.removed && closeTest.mainExample.confirm.other)
for(const key of ['hideRestored','queuedSaveCancelled','reopened','profileReloaded']) assert(closeTest.persistence[key],key)
assert.equal(current.settingsReview.tabList,'1A1D21')
assert.equal(current.settingsReview.iconRail,'20252B')
assert.deepEqual(current.effects.defaults,{
  width:840,height:660,blur:26,spread:4,offset:6,opacity:64,returned:true,custom:true,
  widthOnly:{width:720,height:660,blur:26},heightOnly:{width:840,height:540,blur:26}
})
assert.deepEqual(batch.SurfaceEffects.defaults,current.effects.defaults,'Standalone and benchmark defaults must agree')
console.log('Verified Classic dimensions, single-axis overrides, preset reapplication, profile reload and automatic shadow reset.')
assert.equal(current.settingsReview.cleanup.holdReleases,1)
for(const key of ['timers','repeated','registries']) assert(current.settingsReview.cleanup[key],key)
console.log('Verified the subtab color, Destroy UI confirmation, timer cancellation and isolated cleanup.')
const moves=current.windowDrag
assert.equal(moves.layouts,layouts.length)
assert(moves.smoothDragging && moves.subtabFontSize===16)
assert(current.effects.sectionShadow.isolated && current.effects.sectionShadow.samples===20 && current.effects.sectionShadow.meanUs>0)
assert.equal(moves.presets,current.presets.choices)
assert(moves.restored && moves.dockLock && moves.pageTransitions>=9)
assert.deepEqual(moves.iconGaps,[0,4,20])
for(const gap of Object.values(moves.toolbarGaps)) assert(gap>=7 && gap<=17)
const paletteSource=read('Framework/Themes/Presets.luau').split('Presets.names =')[0]
const paletteNames=[...paletteSource.matchAll(/values\s*=\s*\{([^}]+)\}/g)].flatMap(m=>JSON.parse('['+m[1]+']'))
assert.deepEqual(paletteNames.slice(0,3),['Default','Light','Midnight'])
assert.equal(new Set(paletteNames).size,moves.themes.count)
const paletteChecks=current.effects.palettes
assert.equal(paletteChecks.count,paletteNames.length)
assert.equal(paletteChecks.light+paletteChecks.dark,paletteChecks.count)
assert.equal(paletteChecks.restores,paletteChecks.count)
assert(paletteChecks.light>0 && paletteChecks.dark>0 && paletteChecks.minContrast>=4.5 && paletteChecks.meanUs>0)
assert(!paletteNames.includes("Dark") && moves.themes.legacyRestored && moves.themes.fontRestored)
assert(moves.themes.restored && moves.themes.randomSamples===10 && moves.themes.randomMeanUs>0)
assert(moves.mobile.cases>=layouts.length*8 && moves.mobile.restored && moves.mobile.titleBounds)
assert.equal(Object.keys(current.mobileControls.views).length,4)
console.log('Verified the current Studio dashboard batch, including palettes, label alignment, overflow and profile reloads.')
assert.equal(batch.Visual.cases,(layouts.length+1)*9)
assert.equal(batch.Visual.sections,catalog.Section.length*batch.Visual.cases)
assert(Object.values(batch.Examples).some(e=>e.mutated>0))
console.log('Current catalog verified across '+releaseSize+' designs, '+holders.length+' page styles and '+batch.SurfaceEffects.modes+' surface tests.')
const comparison=batch.Comparison
assert.equal(comparison.version,sourceChecks.version)
assert(comparison.baselineVersion && comparison.baselineVersion!==comparison.version)
for (const samples of [comparison.previous,comparison.current]) {
  assert(samples.length===12 && samples.every(v=>Number.isFinite(v) && v>=0))
}
const fixture=batch.FeatureRunner
assert(fixture.passed && fixture.default && fixture.negative)
assert(fixture.metrics.samplesMs.length===5 && fixture.metrics.instancesBefore===fixture.metrics.instancesAfter)
assert.equal(batch.Interactive.combinations,styles*layouts.length)
assert.equal(batch.LayoutPersistence.layouts,layouts.length)
assert.equal(batch.Tabs.layouts,layouts.length)
assert.equal(batch.SectionFilter.layouts,layouts.length)
assert.equal(batch.SectionFilter.checks,layouts.length*3)
const sampleNames=fs.readdirSync(new URL('../Examples/Components/',import.meta.url)).filter(f=>f.endsWith('.client.luau'))
assert.deepEqual(Object.keys(batch.Examples).sort(),sampleNames.map(f=>f.split('.')[0]).sort())
for(const s of Object.values(batch.Examples)) assert(s.profiles===1 && s.values>=0 && s.temporary>=0)
// A fresh-window check must exist for every shipped direct example and comparison.
const sweep=batch.SampleSweep
const namesIn=folder=>fs.readdirSync(new URL('../Examples/'+folder+'/',import.meta.url))
  .filter(name=>name.endsWith('.client.luau')).map(name=>name.split('.')[0]).sort()
const sameNames=(runs,names)=>assert.deepEqual(Object.keys(runs).sort(),names)
sameNames(sweep.direct,namesIn('Components'))
sameNames(sweep.comparisons,namesIn('Comparisons'))
sameNames(batch.MotionExamples,namesIn('Comparisons'))
sameNames(sweep.interfaces,['DesignShowcase','Gallery','MainExample'])
let restored=0, unopened=0
for(const group of [sweep.direct,sweep.comparisons,sweep.interfaces]){
  for(const [name,run] of Object.entries(group)){
    assert(run.reopened && run.pages>0 && run.bytes>0 && run.bytes<=512*1024,name+' reopen')
    assert.equal(run.edited,run.values,name+' editable values')
    assert(run.temporary>=0 && run.pending>=0 && run.pending<=run.values,name+' flag counts')
    restored+=run.values
    unopened+=run.pending
  }
}
for(const name of ['Gallery','MainExample']){
  const run=sweep.interfaces[name]
  assert(run.designs>0 && run.pending>0,name+' deferred designs')
}
assert(sweep.direct.Appearance.designs>0 && sweep.direct.Console.pending>0)
assert(sweep.comparisons.Animations.pending>0)
for(const key of ['fresh','deferred','rejectedWrite']) assert(sweep.persistence[key],key)
assert.equal(sweep.persistence.autoSaveTriggers,19)
assert.equal(sweep.persistence.coalescedWrites,1)
assert.equal(sweep.persistence.importLimitKiB,512)
assert.equal(sweep.actions.buttonsAndAddons,3)
assert.equal(sweep.actions.snapshotMouse.length,2)
for(const action of sweep.actions.snapshotMouse){
  assert.equal(action.readout,action.level)
  assert.equal(action.profiles,1)
}
const review=read('Documentation/StudioResults.md')
for(const count of [restored,unopened]) assert(review.includes(count.toLocaleString('en-US')),'Stale Studio totals')
for(const name of ['StudioRegression','StudioDesignRegression','StudioConstruction','StudioInteractive',
  'StudioLayoutPersistence','StudioPageFilter','StudioSearch','StudioTabs','StudioVariants','StudioPersistence']){
  assert.equal(sweep.regressions[name],true,name+' client check')
}
const motionTotal=field=>Object.values(batch.MotionExamples).reduce((n,r)=>n+(r[field]||0),0)
const gallery=batch.MotionExamples.Animations
assert.equal(gallery.pages,8)
assert.equal(gallery.menus,7*(catalog.Dropdown.length+catalog.ColorPicker.length))
assert(gallery.replays>=7 && motionTotal('snippets')>0 && motionTotal('replays')>0)
console.log('Fresh windows verified '+restored+' edited values including '+unopened+' deferred values across '+
  Object.keys(sweep.direct).length+' direct examples, '+Object.keys(sweep.comparisons).length+
  ' comparisons and '+Object.keys(sweep.interfaces).length+' complete interfaces.')
console.log('Checked '+motionTotal('entries')+' design and motion entries, '+motionTotal('snippets')+
  ' snippets, '+motionTotal('replays')+' replays and '+(motionTotal('menus')+motionTotal('popupMenus'))+' popup openings.')
// Compare work and state, without machine-dependent speed thresholds.
const performance=batch.Performance
const {baseline,release}=performance
const verifyMenus=result=>{
  for(const key of ['d8','d80','d240','theme','paged240','picker']){
    const run=result[key]
    assert(run.n===11 && run.min>0 && run.min<=run.median && run.median<=run.max, key+' timing')
  }
  assert.equal(result.scrollChecks,8)
  assert.equal(result.pickerReopens,menus.length)
  assert(result.d240.nodes<=result.d8.nodes+2 && result.d80.nodes<=result.d8.nodes+2,'Long list grew with choice count')
  assert(result.paged240.nodes<baseline.paged240.nodes)
}
verifyMenus(current.performance)
verifyMenus(release)
assert.equal(release.pages,baseline.pages)
assert.equal(release.FullSnapshot.values,baseline.FullSnapshot.values)
assert.equal(release.FullSnapshot.flags+release.archived,baseline.FullSnapshot.flags)
assert.equal(release.FullSnapshot.designBytes,baseline.FullSnapshot.bytes)
assert(release.FullSnapshot.bytes < release.FullSnapshot.designBytes)
assert(release.FullSnapshot.nodes < baseline.FullSnapshot.nodes && release.recycled)
assert(release.thirdTour <= release.secondTour+10)
assert(release.FullLoad.layouts < baseline.FullLoad.layouts)
assert(sweep.persistence.exportModes && sweep.regressions.StudioVisual)
for(const name of ['MainExample','Gallery']) assert(sweep.interfaces[name].lightweight)
assert.deepEqual(performance.manual.selected,['Choice 001','Choice 123','Choice 240'])
assert.equal(performance.manual.color,'99fabc')
assert.equal(performance.manual.initial,'nil')
assert.equal(performance.manual.withDesign,'LenyDesign/1')
assert.equal(performance.manual.final,'nil')
const reviewText=review
for(const record of [baseline,release]){
  for(const n of [record.FullSnapshot.nodes, record.FullSnapshot.bytes]){
    assert(reviewText.includes(n.toLocaleString('en-US')),'Stale gallery report')
  }
}
console.log('Verified pooled menus, '+menus.length+' picker reopens, full exports, gallery retirement and three complete tours.')
const directProject=batch.DirectProject
assert.deepEqual(Object.keys(directProject.examples).sort(),Object.keys(batch.Examples).filter(name=>name!=='Onyx').sort())
for(const [name,run] of Object.entries(directProject.examples)){
  assert(run.profiles===1 && run.mutated>=0 && run.values>=run.mutated && run.temporary>=0,name+' direct project profile')
}
console.log('Verified profile records for '+Object.keys(directProject.examples).length+' generated examples.')
// Keep the published audit aligned with raw example results after any control change.
const audit=read('Documentation/FeatureAudit.md')
const audited=new Set()
for(const [,name,values,mutated,temporary] of audit.matchAll(/^\| \[(\w+)\]\([^)]+\) \| (\d+) \| (\d+) \| (\d+) \|/gm)) {
  const recorded=batch.Examples[name]
  assert(recorded && !audited.has(name),'Unexpected or duplicate audit row for '+name)
  assert.deepEqual([+values,+mutated,+temporary],[recorded.values,recorded.mutated,recorded.temporary],name+' feature audit')
  audited.add(name)
}
assert.equal(audited.size,sampleNames.length,'Missing example in the feature audit')
for(const [key,label] of Object.entries({values:'stored entries',mutated:'deliberate value changes',temporary:'temporary controls'})){
  const total=Object.values(batch.Examples).reduce((sum,s)=>sum+s[key],0)
  assert(audit.includes(total.toLocaleString('en-US')+' '+label),'Update the feature audit total for '+key)
}
console.log('Verified the feature audit against all '+audited.size+' recorded example profiles.')
assert.equal(batch.Tabs.roundTrips,layouts.length*2)
assert(batch.Tabs.profile && batch.Tabs.grips>=batch.Tabs.roundTrips && batch.Tabs.rejected===layouts.length*4)
for(const mode of ['Sidebar','Console']){
  const s=batch.Search[mode]
  assert(s.rows===32 && s.instancesInList<=13 && s.callbacks===0 && s.builders===1 && s.scopes===4)
  assert.equal(s.viewportChecks,9)
  assert.equal(s.elementChecks,7)
  assert.equal(s.pageFilter,true)
  assert(s.multiSelect && s.closeMotion && s.motionReversal)
}
assert.equal(batch.SubtabDrag.layouts,layouts.length)
assert.equal(batch.Visual.aligned,batch.Visual.cases)
assert(batch.Visual.maxEdgeError<=1 && batch.Variants.restored && batch.Coverage.restorePassed)
assert.equal(sourceChecks.benchmarks.length,2)
for (const {args,result} of sourceChecks.benchmarks) {
  assert(layouts.includes(args[7]))
  assert(result.selectedRail && result.selectedPage && result.lastRail && result.lastPage && result.lastControl)
  assert.equal(result.variants.count,releaseSize)
  for(const name of ['pageStyle','effects','glowOpacity','buttonColumns','columnFilter','sectionTitles','windowEffects','controlPadding','compactHeader','layoutOnly','sidebarIdentity']){
    const list=result.interactive[name].split(',').map(Number)
    assert(list.length===args[3] && list.every(v=>Number.isFinite(v)&&v>=0))
  }
  for(const key of ['features','interactive','variants']) assert(result[key].restorePassed)
  for(const field of [result.variants.pickerPopup,result.interactive.inlineHeader,result.interactive.pageAlignment,result.interactive.pickerPopupType]) {
    const values=field.split(',').map(Number)
    assert.equal(values.length,args[3])
    assert(values.every(n=>Number.isFinite(n) && n>=0))
  }
  assert.equal(result.slider.split(',').length,args[3])
  assert.equal(result.globalSearch.split(',').length,args[3])
  assert.equal(result.searchScope.split(',').length,args[3])
  assert.equal(result.searchElement.split(',').length,args[3])
  assert.equal(result.pageFilter.split(',').length,args[3])
  assert.equal(result.pageSliders,args[2]/4)
  assert.equal(result.pageCombined,args[2]/2)
  for(const key of ['searchMulti','pageMulti','layoutPreset']){
    const samples=result[key].split(',').map(Number)
    assert.equal(samples.length,args[3])
    assert(samples.every(n=>Number.isFinite(n) && n>=0))
  }
  assert.equal(result.directTab.split(',').length,args[3])
  assert(result.searchResults===args[0]*args[1]*args[2]/4 && result.searchInstances<100 && result.directSearch===2)
}
console.log('Verified release '+sourceChecks.version+' checks on '+Object.keys(batch.Examples).length+' example profiles and '+sourceChecks.benchmarks.length+' additional Studio workloads.')
