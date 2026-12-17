-- Run on a Studio Play client. The only storage used here is a private string.
-- Pass a ModuleScript and optionally a builder returning navigate, change, verify.
-- The project generator embeds this client check to keep installation to one script.
local checkWindowDrag = require(script.Parent.StudioWindowDrag)
local checkMobileControls = require(script.Parent.StudioMobileControls)
local mobileScope="__MOBILE_CHOICE__"
return function(module,build,rounds,projectLayouts,includeMobile)
	if includeMobile==nil then includeMobile=mobileScope=="included" end
	assert(type(includeMobile)=="boolean","Pass a boolean for mobile tests")
	local Library=require(module)
	local Http=game:GetService("HttpService")
	local Run=game:GetService("RunService")
	assert(Run:IsClient(),"Use a Play client")
	if build=="Mobile" then
		assert(includeMobile,"Confirm mobile support before running the touch test")
		return checkMobileControls(module,true)
	end
	rounds=math.clamp(math.floor(rounds or 10),3,100)
	local data,window
	local store={read=function() return data end,write=function(v) data=v return true end}
	local report={rounds=rounds,timings={},storage="Disposable JSON",
		workload=build and "Project" or "Baseline",warmup=1,reviewRequired=true}
	local function fixture(w)
		local tabs={}
		for i=1,2 do
			local tab=w:createTab({text="Page "..i})
			tabs[i]=tab
			local page=tab:createSubTab({text="General"})
			for j=1,2 do
				local section=page:createSection({text="Group "..j,id="group"..i..j,position=j==1 and "Left" or "Right"})
				for k=1,6 do section:createLabel({text="Sample "..k,id="sample"..i..j..k}) end
			end
		end
		local color
		for _,key in ipairs(w.Theme:getKeys()) do
			if typeof(w.Theme[key])=="Color3" then color=key break end
		end
		local initial=w.Theme[assert(color,"Provide a custom fixture for a library without theme colors")]
		return {
			navigate=function(i)
				local index=2-(i-1)%2
				if w.selectTab then w:selectTab(index) else w:show(tabs[index]) end
			end,
			change=function() w.Theme:setTheme(color,initial==Color3.new() and Color3.new(1,1,1) or Color3.new()) end,
			verify=function() assert(w.Theme[color]:ToHex()==initial:ToHex(),"Theme restoration failed") end
		}
	end
	local function measure(key,fn,setup,verify)
		local times={}
		for i=0,rounds do
			if setup then setup(i) end
			Run.Heartbeat:Wait()
			local start=os.clock()
			fn(i)
			if i>0 then times[i]=(os.clock()-start)*1000 end
			if verify then verify(i) end
		end
		local sorted=table.clone(times)
		table.sort(sorted)
		report.timings[key]={medianMs=sorted[math.ceil(rounds*.5)],p95Ms=sorted[math.ceil(rounds*.95)],samplesMs=times}
	end
	local function create()
		local start=os.clock()
		local options={name="ReleaseCheck",profileStore=store}
		-- Project builders must exercise the generated window defaults.
		if not build then options.settingsTab=false end
		window=Library.new(options)
		local actions=(build or fixture)(window)
		window:mount()
		local ms=(os.clock()-start)*1000
		Run.Heartbeat:Wait()
		return actions,ms
	end
	local function destroy()
		local screen=window.screenGui
		window:destroy()
		window=nil
		assert(not screen.Parent,"ScreenGui survived destruction")
	end
	local ok,err=pcall(function()
		local actions,ms=create()
		report.mountMs=ms
		report.viewport=tostring(window.screenGui.AbsoluteSize)
		report.instances=#window.screenGui:GetDescendants()
		local m=window.SaveManager
		measure("navigate",actions.navigate,nil,actions.verifyNavigation)
		-- Time only the operation. Check the outcome after warm-up and every sample.
		for _,feature in ipairs(actions.features or {}) do
			assert(type(feature.name)=="string" and feature.name:find("%S"),"Name each feature benchmark")
			local key="feature/"..feature.name
			assert(not report.timings[key],"Duplicate benchmark "..key)
			assert(type(feature.run)=="function" and type(feature.verify)=="function","Provide run and verify for "..key)
			local before=#window.screenGui:GetDescendants()
			measure(key,feature.run,feature.setup,feature.verify)
			report.timings[key].instancesBefore=before
			report.timings[key].instancesAfter=#window.screenGui:GetDescendants()
		end
		if actions.prepare then actions.prepare() end
		actions.verify()
		m:save("Check")
		measure("save",function() m:save("Check",true) end)
		measure("load",function() m:load("Check") end,function()
			actions.change()
			assert(not pcall(actions.verify),"The fixture must change a value before load")
		end,actions.verify)
		actions.verify()
		report.instancesAfterCycles=#window.screenGui:GetDescendants()
		local payload=m:export("Check")
		report.profileBytes=#payload
		m:remove("Check")
		m:import(payload)
		assert(not pcall(m.import,m,"{"),"Invalid JSON accepted")
		actions.change()
		m:load("Check")
		actions.verify()
		m:setAutoload("Check")
		destroy()
		local again,remount=create()
		report.remountMs=remount
		again.verify()
		assert(window.SaveManager.active=="Check","Autoload failed")
		window.SaveManager:remove("Check")
		assert(#window.SaveManager:list()==0 and not window.SaveManager.autoload,"Delete failed")
		destroy()
		-- The phone and tablet sweep tests geometry outside the timing samples.
		-- Record native touch input separately in Results.md.
		report.mobileScope=if includeMobile then "included" elseif mobileScope=="pending" then "pending" else "excluded"
		if actions.verifyWindowDrag then
			report.windowDrag=actions.verifyWindowDrag(module,includeMobile)
			local drag=report.windowDrag
			assert(type(drag)=="table" and (next(drag.byLayout or {}) or next(drag.byPreset or {}) or next(drag.byCustom or {})),
				"Return drag measurements for each shipped layout")
		else
			report.windowDrag=checkWindowDrag(module,projectLayouts,includeMobile)
		end
		if includeMobile then report.mobileControls=checkMobileControls(module) end
		report.passed=true
	end)
	if window then window:destroy() end
	assert(ok,tostring(err))
	print(Http:JSONEncode(report))
	return report
end
