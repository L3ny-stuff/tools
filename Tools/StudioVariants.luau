-- Run on the client. Tests build an isolated session, then reconstruct from JSON.
return function(module)
	local UI=require(module)
	local Http=game:GetService("HttpService")
	local Popup=require(module.Components.Popup)
	local windows={}
	local function run()
		local raw,clicks=nil,0
		local function start(config)
			config.settingsTab=false
			config.saveDesign=true
			config.profileStore={read=function() return raw end,write=function(json) raw=json return true end}
			local w=UI.new(config)
			table.insert(windows,w)
			local p=w:createTab({text="Test"}):createSubTab({text="General"})
			return w,p
		end
		local w,p=start({layout={base="Sidebar",gap=13,ratio=0.45},tokens={CheckboxSize=18,LabelGap=9},
			types={Checkbox=2,Switch=3},animation=2})
		local a=p:createSection({text="Left",id="card",type=1})
		local b=p:createSection({text="Right",position="Right",type=6})
		local function reject(call)
			local ok=pcall(call)
			assert(not ok,"expected rejection")
		end
		for _,bad in ipairs({0,-1,#UI.types.Checkbox+1,1.5,"1",false}) do
			reject(function() a:createCheckbox({id="bad",text="Invalid",type=bad}) end)
			assert(w.Flags.bad==nil,"invalid type leaked a control")
		end
		reject(function() a:createButton({id="bad",type=#UI.types.Button+1,text="Error",callback=function() end}) end)
		reject(function() a:createButtons({{text="A",type=1,callback=function() end},{text="B",type=90,callback=function() end}}) end)
		reject(function() a:createDropdown({id="bad",text="Error",type=#UI.types.Dropdown+1,list={"A"}}) end)
		reject(function() a:createPicker({id="bad",text="Error",type=#UI.types.ColorPicker+1}) end)
		reject(function() a:createCheckbox({id="bad",text="Error",animation=7}) end)
		reject(function() UI.new({layout={ratio=7}}) end)
		reject(function() UI.new({tokens={TrackHeight=-1}}) end)
		assert(not w.Flags.bad)
		local function add(c,f,i,blank)
			local o={id=f..i,text=f.." "..i,type=not blank and i or nil,animation=not blank and (i%7) or nil}
			if f=="Button" then o.callback=function() clicks+=1 end end
			if f=="Dropdown" then o.list={"One","Two","Three"} o.multi=i%2==0 end
			if f=="ColorPicker" then o.default=Color3.fromHex("D0CCFF") end
			if f=="RangeSlider" then o.default={0,100} end
			if f=="ItemGrid" or f=="Segments" then o.items={"One","Two","Three"} end
			if f=="IconStrip" then o.items={"grid","eye"} end
			if f=="BarChart" then o.items={{id="A",value=12},{id="B",value=24}} end
			return c["create"..f](c,o)
		end
		local total,inputs,panels=0,0,0
		local families={"Checkbox","Switch","Button","Slider","RangeSlider","Dropdown","ColorPicker","Input","Divider","Progress","Segments","IconStrip","Curve","ItemGrid","BarChart","BindTable","Keybind"}
		local function build(left,right,blank)
			for _,f in ipairs(families) do
				for i=1,#UI.types[f] do
					local ctrl=add(i%2==0 and left or right,f,i,blank)
					assert(ctrl.type==i,f..i.." type lost")
					if f~="Divider" then assert(ctrl.animation==i%7,f..i.." motion lost") end
					if blank then continue end
					total+=1
					if f=="Button" then ctrl:press()
					elseif f=="Slider" then ctrl:set(i*7)
					elseif f=="RangeSlider" then ctrl:set({i,i+32})
					elseif f=="Dropdown" then ctrl:set(i%2==0 and {"One","Three"} or "Two")
					elseif f=="ColorPicker" then ctrl:set(Color3.fromRGB(i*11,48,191),i/#UI.types.ColorPicker)
					elseif f=="Checkbox" or f=="Switch" then ctrl:set(true) ctrl:set(false) ctrl:set(true)
					elseif f=="Input" then ctrl:set("Take "..i)
					elseif f=="Progress" then ctrl:set(89)
					elseif f=="ItemGrid" or f=="Segments" then ctrl:set("Three")
					elseif f=="IconStrip" then ctrl:set("eye")
					elseif f=="Curve" then ctrl:setPoint(2,.22)
					elseif f=="BarChart" then ctrl:set("B")
					elseif f=="BindTable" then ctrl:filter("") end
					if ctrl.save then inputs+=1 end
				end
			end
		end
		build(a,b,false)
		local alias=a:createToggle({id="alias",type=1,text="Alias",state=true})
		assert(alias.style=="Checkbox" and alias.root.HitArea.Well.Check.Tick.Visible)
		assert(a:createCheckbox({id="default.check",text="Default"}).type==2)
		assert(b:createSwitch({id="default.switch",text="Default"}).type==3)
		local private=a:createInput({id="transient",text="Filter",save=false,default="temporary",type=3})
		w:mount()
		task.wait()
		w.Theme:setTheme("PrimaryColor",Color3.fromHex("81C8FF"))
		assert(alias.root.HitArea.Well.Check.BackgroundColor3:ToHex():lower()=="81c8ff")
		for _,family in ipairs({"ColorPicker","Dropdown"}) do
			for i=1,#UI.types[family] do
				local item=w.Flags[family..i]
				item:open()
				local panel=w.overlays[1].Panel
				if family=="ColorPicker" then
					assert(panel:FindFirstChild("Apply Color") and panel:FindFirstChild("Transparency"))
					assert(panel:FindFirstChild(({"SaturationValue","Hue","Preset12","GChannel","Original","Hue","HChannel","Tone1","Palette1","Hue"})[(i-1)%10+1]))
				else
					assert(panel.List:FindFirstChild("Two"))
				end
				Popup.close(w,1,true)
				panels+=1
			end
		end
		local manager=w.SaveManager
		manager:save("First")
		manager:setAutoload("First")
		local exported=manager:export("First")
		local design=w:exportDesign()
		local expected=manager:getSavedData("Snapshot")
		assert(expected.values.transient==nil and expected.values.Progress1==nil and expected.values.Button1==nil)
		private:set("new temporary")
		local before=clicks
		alias:set(false)
		manager:load("First")
		assert(alias.value and clicks==before and private.value=="new temporary")
		w:destroy()
		local w2,p2=start({designProfile=exported})
		assert(w2.tokens.LabelGap==9 and w2.layoutPolicy.gap==13)
		local left=p2:createSection({text="Other",id="card"})
		assert(left.type==1)
		build(left,p2:createSection({text="Next",position="Right"}),true)
		local again=left:createToggle({id="alias",text="Renamed"})
		w2:mount()
		assert(again.type==1 and again.value==true)
		local function compare()
			local got=w2.SaveManager:getSavedData("Snapshot")
			for id,val in pairs(expected.values) do
				assert(Http:JSONEncode(got.values[id])==Http:JSONEncode(val),"value lost "..id)
			end
			for i=1,#UI.types.ColorPicker do assert(math.abs(w2.Flags["ColorPicker"..i]:getTransparency()-i/#UI.types.ColorPicker)<1e-5,"alpha lost") end
			assert(clicks==before,"button ran on restore")
		end
		compare()
		w2.SaveManager:remove("First")
		w2.SaveManager:import(exported)
		w2.SaveManager:load("First")
		compare()
		local w3,p3=start({designProfile=design})
		assert(p3:createSection({text="X",id="card"}):createCheckbox({text="X",id="Checkbox9"}).type==9)
		return {variants=total,panels=panels,editable=inputs,profileBytes=#exported,designBytes=#design,restored=true}
	end
	local ok,result=xpcall(run,debug.traceback)
	for _,w in ipairs(windows) do if w.screenGui.Parent then w:destroy() end end
	assert(ok,result)
	return result
end
