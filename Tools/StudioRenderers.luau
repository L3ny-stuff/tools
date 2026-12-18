-- Desktop and touch tests use temporary windows with a private profile store.
return function(module)
	local L=require(module)
	local Popup=require(module.Components.Popup)
	local red,blue=Color3.fromHex("FF0000"),Color3.fromHex("0000FF")
	local json,window,painted,frames,callbacks,disposed=nil,nil,0,0,0,0
	local adapter={read=function() return json end,write=function(v) json=v return true end}
	local function badge(ctx)
		local label=ctx.ui:text(ctx.root,"Badge","",0,0,ctx.ui:span(),22,"Muted")
		return {
			paint=function(_,value) painted+=1 label.Text=tostring(value) end,
			destroy=function() disposed+=1 end,
		}
	end
	local function make()
		local used=0
		local function draw(ui,row,options)
			used+=1
			return ui:box(row.root,"Alternate",0,0,ui:span(),row.height,"Control",5,"TextButton")
		end
		window=L.new({name="LenyMotionTest",settingsTab=false,profileStore=adapter,renderers={Button={button=draw}}})
		local s=window:createTab({text="Check"}):createSection({text="Views"})
		local c=s:createControl({text="Badge",id="active",default=false,render=badge,callback=function() callbacks+=1 end})
		local p=s:createPicker({id="tint",text="Gradient",default=red,motion={mode="Linear",keyframes={red,{color=blue,transparency=1}}},
			onFrame=function() frames+=1 end})
		local q=s:createColorPicker({text="Transient",id="session",motion=true,save=false})
		local first=s:createButton({text="Action",callback=function() callbacks+=1 end})
		s:createButton({text="Standard",renderer=false,callback=function() end})
		assert(used==1 and first.root:FindFirstChild("Alternate"),"Window renderer override")
		local d=s:createDropdown({text="Choice",list={"A","B"},renderer={open=function(ctx) ctx.control:set(ctx.values[2]) end}})
		local later=window:createTab({text="Deferred"}):createSubTab({text="More",build=function(page)
			page:createSection({text="Later"}):createPicker({text="Other",id="lazy",motion=true})
		end})
		window:mount()
		d:open()
		assert(d.value=="B","Popup override")
		return c,p,q,first,s
	end
	local function run()
		local c,p,q,b,s=make()
		assert(not p:getMotion().enabled and not window.colorClock,"Idle player")
		local half,alpha=p:sampleColor(.5)
		assert(math.abs(half.R-.5)<.001 and math.abs(half.B-.5)<.001 and alpha==.5,"Linear sample")
		local copy=p:getMotion()
		copy.keyframes[1].color=blue
		assert(p:sampleColor(0)==red,"Aliased frames")
		assert(not pcall(p.setMotion,p,{speed=0}) and not pcall(p.setMotion,p,{mode="Unknown"}),"Malformed motion")
		assert(not pcall(p.setMotion,p,{keyframes={red}}),"Too few keys")
		assert(not pcall(s.createPicker,s,{id="bad",text="Invalid",motion=true,key="PrimaryColor"}) and not window.Flags.bad,"Theme animation")
		assert(not pcall(s.createControl,s,{text="Broken",id="bad",default=0,render=function() error("expected") end}) and not window.Flags.bad,"Leaked renderer")
		c:set(true,true)
		assert(c.value and callbacks==0 and c.root.Badge.Text=="true","Silent paint")
		b:press()
		assert(callbacks==1,"Button callback")
		p:setMotion({enabled=true,mode="Oscillation",speed=1.2,keyframes={red,blue,red}})
		assert(p:sampleColor(.25).B>.99,"Oscillation sample")
		local first=window.colorClock
		q:setMotion({enabled=true,mode="Rainbow"})
		assert(window.colorClock==first and q:sampleColor(.5).G>.99,"Shared color clock")
		window:selectTab(2)
		window.Flags.lazy:setMotion({enabled=true,speed=2})
		window:selectTab(1)
		task.wait(.16)
		if not game.GuiService.ReducedMotionEnabled and not window.UI.Motion.disabled then assert(frames>0,"No color playback") end
		window:setColorPlayback(false)
		local paused=frames
		task.wait(.12)
		assert(frames==paused and p:getColor()==red,"Pause and stable base")
		p:setKeyframe(2,blue,.37)
		local manager=window.SaveManager
		local snapshot=manager:save("motion")
		assert(snapshot.layout.colorMotion.lazy and not snapshot.layout.colorMotion.session,"Motion persistence")
		local exported=manager:export("motion")
		local started=os.clock()
		for i=1,1000 do p:sampleColor((i%101)/100) end
		local ms=(os.clock()-started)*1000
		window:destroy()
		assert(disposed==1 and not first.Connected,"Cleanup")
		c,p,q=make()
		manager=window.SaveManager
		manager:load("motion")
		assert(c.value and callbacks==2 and not window.colorPlayback,"Fresh restore")
		assert(p:getMotion().speed==1.2 and p:getMotion().keyframes[2].transparency==.37 and p:getMotion().enabled,"Frame restore")
		assert(not q:getMotion().enabled,"Temporary value persisted")
		assert(manager:getSavedData("before").layout.colorMotion.lazy.speed==2,"Pending keys lost")
		window:selectTab(2)
		assert(window.Flags.lazy:getMotion().speed==2,"Lazy restore")
		window.Flags.lazy:resetMotion()
		p:resetMotion()
		assert(not window.colorClock,"Idle clock retained")
		manager:remove("motion")
		manager:import(exported)
		manager:load("motion")
		window:selectTab(1)
		window:setColorPlayback(true)
		for i=1,5 do
			local panel=p:openMotion()
			assert(panel:FindFirstChild("Keyframes") and #window.overlays==1,"Missing motion editor")
			Popup.close(window,1,true)
		end
		assert(not window.Flags["ColorMotion/1/Color"],"Temporary picker registered")
		return {painted=painted,callbacks=callbacks,frames=frames,sample1000Ms=ms,profileBytes=#exported}
	end
	local ok,result=xpcall(run,debug.traceback)
	if window then window:destroy() end
	assert(ok,result)
	return result
end
