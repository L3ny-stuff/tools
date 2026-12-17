-- Compare identical windows with ordinary and deferred declarations.
-- Run on the Studio client. Timings are synchronous microseconds.
return function(module)
	local L=require(module)
	local function series()
		return {mount={},open={},revisit={}}
	end
	local results={direct=series(),deferred=series(),sliders=24,pairs=6}
	local active
	local function sample(deferred,record)
		task.wait()
		local out=deferred and results.deferred or results.direct
		local start=os.clock()
		local w=L.new({name="ConstructionCheck",settingsTab=false,pageAnimation="Instant",animation=0,
			profileStore={read=function() return nil end,write=function() return true end}})
		active=w
		local tab=w:createTab({text="Components"})
		local page=tab:createSubTab({text="General"})
		page:createSection({text="Main"}):createToggle({id="main",text="Enable"})
		local calls=0
		local function populate(p)
			calls+=1
			local section=p:createSection({text="Levels"})
			for i=1,results.sliders do
				section:createSlider({id="level."..i,text="Level "..i,default=40})
			end
		end
		local extra=tab:createSubTab({text="Levels",build=deferred and populate or nil})
		if not deferred then populate(extra) end
		w:mount()
		local mount=math.round((os.clock()-start)*1e6)
		assert(w.Flags.main and (w.Flags["level.1"]==nil)==deferred)
		out.initialInstances=#w.screenGui:GetDescendants()
		task.wait()
		start=os.clock()
		w.tabRows[2].select()
		local open=math.round((os.clock()-start)*1e6)
		assert(w.Flags["level.24"].value==40)
		w.Flags["level.24"]:set(71)
		w.tabRows[1].select()
		task.wait()
		start=os.clock()
		w.tabRows[2].select()
		local revisit=math.round((os.clock()-start)*1e6)
		assert(calls==1 and w.Flags["level.24"].value==71)
		out.finalInstances=#w.screenGui:GetDescendants()
		if record then
			table.insert(out.mount,mount)
			table.insert(out.open,open)
			table.insert(out.revisit,revisit)
		end
		w:destroy()
		active=nil
	end
	local ok,err=xpcall(function()
		for i=0,results.pairs do
			sample(i%2==0,i>0)
			sample(i%2~=0,i>0)
		end
	end,debug.traceback)
	if active then active:destroy() end
	assert(ok,err)
	assert(results.direct.initialInstances>results.deferred.initialInstances)
	return results
end
