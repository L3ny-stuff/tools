-- Client only. Compare two library ModuleScripts in the same Play session.
-- Alternate order to reduce bias from fluctuating frame or GC load.
return function(previous,current)
	local Run=game:GetService("RunService")
	local windows={}
	local function populate(module,index)
		local Library=require(module)
		local w=Library.new({name="SearchCompare"..index,settingsTab=false,pageAnimation="Instant",
			profileStore={read=function() end,write=function() return true end}})
		windows[index]=w
		local drop
		for n=1,2 do
			local tab=w:createTab({text="Tab "..n,icon="grid"})
			for j=1,30 do
				local page=tab:createSubTab({text="Page "..j})
				local section
				for k=1,16 do
					if k%12==1 then section=page:createSection({text="Section "..math.ceil(k/12)}) end
					local id=n.."/"..j.."/"..k
					if k%4==1 then
						section:createToggle({id=id,text="Switch "..k})
					elseif k%4==2 then
						section:createSlider({id=id,text="Level "..k,default=40})
					elseif k%4==3 then
						if not drop then
							drop=section:createThemePicker({id=id,text="Choice "..k})
						else
							section:createDropdown({id=id,text="Choice "..k,list={"One","Two","Three","Four"},default="One"})
						end
					else
						section:createLabel({id=id,text="Note "..k})
					end
				end
			end
			Run.Heartbeat:Wait()
		end
		w:mount()
		Run.Heartbeat:Wait()
	end
	local function run()
		populate(previous,1)
		populate(current,2)
		local report={previous={},current={},baselineVersion=require(previous).version,version=require(current).version}
		for sample=0,12 do
			for turn=1,2 do
				local index=1+(sample+turn)%2
				local w=windows[index]
				Run.Heartbeat:Wait()
				local start=os.clock()
				for iteration=1,6 do
					local hits=w:findControls(iteration%2==1 and "slider" or "note")
					assert(#hits==240,"Search count changed")
				end
				local us=math.round((os.clock()-start)*1e6/6)
				if sample>0 then table.insert(index==1 and report.previous or report.current,us) end
			end
		end
		return report
	end
	local ok,result=pcall(run)
	for _,w in ipairs(windows) do w:destroy() end
	assert(ok,result)
	return result
end
