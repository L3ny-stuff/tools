-- Test the actual settings, not just the options parser. Use a disposable store.
return function(module)
	local L=require(module)
	local result={modes=0,invalid=0,groups=0,restores=0}
	local raw
	local windows={}
	local function new()
		local w=L.new({name="SurfaceCheck"..#windows,watermark=true,appearanceSettings=true,animation=0,
			profileStore={read=function() return raw end,write=function(value) raw=value return true end}})
		table.insert(windows,w)
		local c=w:createTab({text="Demo"}):createSubTab({text="Elements"}):createSection({text="Controls"})
		c:createCheckbox({text="Enabled",id="c",state=true})
		c:createSlider({text="Amount",id="s",default=45})
		c:createSwitch({text="Lights",id="t"})
		c:createInput({text="Caption",id="i"})
		c:createPicker({text="Tint",id="p"})
		c:createDropdown({text="Quality",id="d",list={"Low","High"}})
		c:createButton({text="Apply",id="b",callback=function() end})
		w:mount()
		return w
	end
	local function run()
		local w=new()
		local root=w.root
		local halo=assert(root:FindFirstChild("Glow"),"Classic background")
		local shadow=root.UIShadow
		assert(not w.nav[1].button:FindFirstChild("Glow") and math.abs(halo.Transparency-.848)<.001)
		local function classicDefaults()
			local layout=w:getLayout()
			assert(layout.width==840 and layout.height==660,"Classic default size")
			assert(shadow.BlurRadius.Offset==26 and shadow.Spread.X.Offset==4 and shadow.Offset.Y.Offset==6)
			assert(math.abs(shadow.Transparency-.36)<.001 and shadow.Enabled,"Classic shadow opacity")
		end
		assert(halo.BlurRadius.Offset==18)
		classicDefaults()
		result.defaults={width=w:getLayout().width,height=w:getLayout().height,blur=shadow.BlurRadius.Offset,
			spread=shadow.Spread.X.Offset,offset=shadow.Offset.Y.Offset,opacity=math.round(100*(1-shadow.Transparency))}
		w.Theme:setTheme("Shadows",false)
		assert(not halo.Enabled and not shadow.Enabled)
		w.Theme:setTheme("Shadows",true)
		w:setSurfaceEffects({glowOpacity=50,glowBlur=10})
		assert(root.Glow==halo and halo.BlurRadius.Offset==20 and math.abs(halo.Transparency-.8)<.001)
		w:setLayoutPreset("Onyx")
		assert(not root:FindFirstChild("Glow") and shadow.Spread.X.Offset==0)
		local old=w.Flags.c.owner.root.Card
		w:setLayoutPreset("Classic")
		assert(not w.UI.surfaces.targets.sections[old],"stale card")
		assert(root.Glow and math.abs(root.Glow.Transparency-.8)<.001 and root.UIShadow==shadow)
		classicDefaults()
		result.defaults.returned=true
		w:setSurfaceEffects({window="Off"})
		w.SaveManager:save("No halo")
		w:setSurfaceEffects(nil)
		assert(root:FindFirstChild("Glow"))
		w.SaveManager:load("No halo")
		assert(not root:FindFirstChild("Glow"))
		w:setSurfaceEffects(nil)
		assert(w:openSettings("Effects"))
		assert(root.Glow and not w.nav[w.activeIndex].button:FindFirstChild("Glow"))
		result.classic=true
		local controls=w.Flags
		local targets=w.UI.surfaces.targets
		local section=w.Flags.c.owner.root
		local layer=section.UIShadow
		local originalBlur=layer.BlurRadius
		local windowBlur=root.UIShadow.BlurRadius
		-- Exercise every palette on mounted controls. Contrast here is calculated
		-- from the authored colors, before background blending or user edits.
		local function luminance(c)
			local function linear(v)
				return v<=.04045 and v/12.92 or ((v+.055)/1.055)^2.4
			end
			return .2126*linear(c.R)+.7152*linear(c.G)+.0722*linear(c.B)
		end
		local function contrast(a,b)
			local x,y=luminance(a),luminance(b)
			return (math.max(x,y)+.05)/(math.min(x,y)+.05)
		end
		local palettes={count=0,light=0,dark=0,restores=0,minContrast=21}
		local seen={}
		local timer=0
		for _,name in ipairs(require(module.Themes.Presets).names) do
			local start=os.clock()
			w:setPreset(name)
			timer+=os.clock()-start
			local t=w.Theme
			local identity=t.Window:ToHex()..t.Section:ToHex()..t.PrimaryColor:ToHex()
			assert(not seen[identity] and t.Preset==name,name.." palette")
			seen[identity]=true
			palettes.count+=1
			if t.Page.G>.55 then palettes.light+=1 else palettes.dark+=1 end
			for _,field in ipairs({"PrimaryTextColor","SecondaryTextColor","PrimaryColor","Muted"}) do
				for _,surface in ipairs({"Window","Rail","Sidebar","Page","Section","Control","TabOnColor","Selected"}) do
					if field=="Muted" and (surface=="TabOnColor" or surface=="Selected") then continue end
					local ratio=contrast(t[field],t[surface])
					assert(ratio>=4.5,name.." "..field.." on "..surface.." "..ratio)
					palettes.minContrast=math.min(palettes.minContrast,ratio)
				end
			end
			assert(t.Handle~=t.PrimaryColor,name.." switch handle")
			local classic=name=="Default"
			assert(section.UIShadow==layer and layer.BlurRadius.Offset==(classic and 6 or 3),name.." card blur")
			assert(layer.Offset.Y.Offset==(classic and 2 or 1) and layer.Spread.X.Offset==0)
			assert(controls["effects.sectionShadowBlur"].value==layer.BlurRadius.Offset)
			assert(controls["effects.sectionShadowSpread"].value==layer.Spread.X.Offset)
			assert(root.UIShadow.BlurRadius==windowBlur and root.Glow~=nil)
			local saved=w.SaveManager:save("Palette",palettes.count>1)
			w:setPreset(classic and "Light" or "Default")
			w.SaveManager:load("Palette")
			assert(t.Preset==name,name.." reload")
			for key,color in pairs(saved.theme) do
				if typeof(t[key])=="Color3" then
					assert(t[key]:ToHex():upper()==color:sub(2):upper(),name.." "..key.." restore")
				end
			end
			palettes.restores+=1
		end
		w.SaveManager:remove("Palette")
		palettes.meanUs=math.round(1e6*timer/palettes.count)
		palettes.minContrast=math.floor(palettes.minContrast*100)/100
		result.palettes=palettes
		w:setPreset("Default")
		local started=os.clock()
		for i=1,20 do controls["effects.sectionShadowOpacity"]:set(i) end
		result.sectionShadow={samples=20,meanUs=math.round((os.clock()-started)*50000)}
		controls["effects.sectionShadowBlur"]:set(15)
		controls["effects.sectionShadowSpread"]:set(3)
		controls["effects.sectionShadowOffset"]:set(-2)
		w:setPreset("Light")
		assert(layer.BlurRadius.Offset==15 and layer.Spread.X.Offset==3 and layer.Offset.Y.Offset==-2)
		w:setPreset("Default")
		assert(section.UIShadow==layer and math.abs(layer.Transparency-.8)<.001)
		assert(layer.BlurRadius.Offset==15 and layer.Spread.X.Offset==3 and layer.Offset.Y.Offset==-2)
		assert(root.UIShadow.BlurRadius==windowBlur and root.UIShadow.Spread.X.Offset==4)
		w.Theme:setTheme("ShadowTransparency",.45)
		assert(math.abs(layer.Transparency-.8)<.001 and math.abs(root.UIShadow.Transparency-.45)<.001)
		w.Theme:setTheme("Shadows",false)
		assert(not layer.Enabled)
		w.Theme:setTheme("Shadows",true)
		controls["effects.resetSection"]:press()
		assert(layer.BlurRadius==originalBlur and math.abs(layer.Transparency-.45)<.001)
		assert(controls["effects.sectionShadowOpacity"].value==55)
		w.Theme:setTheme("ShadowTransparency",.36)
		assert(controls["effects.sectionShadowOpacity"].value==64)
		assert(not pcall(function() w:setSurfaceEffects({sectionShadowOpacity=101}) end))
		result.sectionShadow.isolated=true
		for key,bucket in pairs(targets) do
			local editor=assert(controls["effects."..key],key)
			for _,mode in ipairs({"Both","Glow","Shadow","Off"}) do
				editor:set(mode)
				assert(w:getSurfaceEffects()[key]==mode,key.." editor")
				local seen=0
				for obj,r in pairs(bucket) do
					if r.active then
						seen+=1
						assert((r.glow~=nil)==(mode=="Glow" or mode=="Both"),key.." glow")
						assert((r.shadow~=nil)==(mode=="Shadow" or mode=="Both"),key.." shadow")
						local count=0
						for _,v in ipairs(obj:GetChildren()) do if v:IsA("UIShadow") then count+=1 end end
						assert(count==(mode=="Both" and 2 or mode=="Off" and 0 or 1),key.." duplicates")
					else assert(not r.shadow and not r.glow,key.." inactive") end
				end
				assert(seen>0,key.." missing target")
				result.modes+=1
			end
			result.groups+=1
		end
		controls["effects.reset"]:press()
		controls["effects.controls"]:set("Both")
		local first=next(targets.checkboxes)
		local ref=targets.checkboxes[first]
		local shadow,glow=ref.shadow,ref.glow
		assert(glow and shadow)
		controls["effects.glowColor"]:set(Color3.fromHex("FF8040"),.28)
		assert(w:getSurfaceEffects().glowOpacity==72 and glow.Color:ToHex():upper()=="FF8040")
		controls["effects.glowOpacity"]:set(50)
		assert(math.abs(controls["effects.glowColor"]:getTransparency()-.5)<.001)
		w:setSurfaceEffects({shadowOffset=-3,shadowBlur=7,glowSpread=3,glowBlur=12})
		assert(glow.Spread.X.Offset==3 and glow.BlurRadius.Offset==12 and shadow.Offset.Y.Offset==-3 and shadow.BlurRadius.Offset==7)
		w.Theme:setTheme("PrimaryColor",Color3.fromHex("13CDEF"))
		assert(glow.Color:ToHex():upper()=="FF8040")
		controls["effects.accent"]:press()
		assert(glow.Color==w.Theme.PrimaryColor)
		w.Theme:setTheme("Shadows",false)
		assert(not shadow.Enabled and glow.Enabled)
		w.Theme:setTheme("Shadows",true)
		local count=#w.screenGui:GetDescendants()
		for i=1,30 do w:setSurfaceEffects({glowOpacity=i}) end
		assert(ref.shadow==shadow and ref.glow==glow and count==#w.screenGui:GetDescendants())
		result.stable=true
		for _,item in ipairs({{glowOpacity=101},{controls="Inherit"},{glowColor="red"},{unknown=1},{glowBlur=-1},{shadowOffset=1.2}}) do
			item.switches="Off"
			assert(not pcall(function() w:setSurfaceEffects(item) end))
			assert(w:getSurfaceEffects().switches=="Inherit")
			result.invalid+=1
		end
		local copy=w:getSurfaceEffects()
		copy.controls="Off"
		w:resetLayout()
		assert(w:getSurfaceEffects().controls=="Both")
		w:setSurfaceEffects({tabs="Glow",glowColor="#FFCCAA",sliders="Shadow",dropdowns="Off"})
		w:setSurfaceEffects({sections="Shadow",sectionShadowOpacity=31,sectionShadowBlur=9,sectionShadowSpread=2,sectionShadowOffset=-1})
		w.SaveManager:save("Depth")
		w.SaveManager:setAutoload("Depth")
		local snapshot=w.SaveManager:export("Depth")
		local function check(window)
			local o=window:getSurfaceEffects()
			assert(o.tabs=="Glow" and o.glowColor=="FFCCAA" and o.sliders=="Shadow" and o.dropdowns=="Off" and o.glowOpacity==30 and o.controls=="Both")
			assert(o.sectionShadowOpacity==31 and o.sectionShadowBlur==9 and o.sectionShadowOffset==-1 and o.sectionShadowSpread==2)
			local s=window.Flags.c.owner.root.UIShadow
			assert(s and math.abs(s.Transparency-.69)<.001 and s.BlurRadius.Offset==9 and s.Spread.X.Offset==2 and s.Offset.Y.Offset==-1)
			result.restores+=1
		end
		local b=new()
		check(b)
		w:setSurfaceEffects(nil)
		w.SaveManager:load("Depth")
		check(w)
		w.SaveManager:remove("Depth")
		w.SaveManager:import(snapshot)
		w.SaveManager:load("Depth")
		check(w)
		w:applyLayout({surfaceEffects={}})
		assert(w:getSurfaceEffects().controls=="Default")
		local reader=require(module.Modules.SurfaceEffects)
		local patch=reader.read({glowBlur=-1,glowColor="blue",controls="Glow"})
		assert(not patch.glowBlur and not patch.glowColor and patch.controls=="Glow")
		result.legacy=true

		-- The constructor, saved profile and reset should agree on custom values.
		local custom=L.new({name="CustomWindow",sizeX=775,sizeY=590,theme={ShadowTransparency=.51},
			surfaceEffects={windowShadowBlur=14,windowShadowSpread=1,windowShadowOffset=-2},
			profileStore={read=function() return nil end,write=function() return true end}})
		table.insert(windows,custom)
		custom:mount()
		local function customDefaults()
			local info,layer=custom:getLayout(),custom.root.UIShadow
			assert(info.width==775 and info.height==590 and math.abs(layer.Transparency-.51)<.001)
			assert(layer.BlurRadius.Offset==14 and layer.Spread.X.Offset==1 and layer.Offset.Y.Offset==-2)
		end
		customDefaults()
		custom.SaveManager:save("Explicit")
		custom:applyLayout({width=720,height=540})
		custom:setSurfaceEffects({windowShadowBlur=30})
		custom.SaveManager:load("Explicit")
		customDefaults()
		custom:resetLayout()
		custom:setSurfaceEffects(nil)
		customDefaults()
		result.defaults.custom=true

		-- One custom dimension must leave the other axis at the library default.
		-- Read the preferred size so a small viewport can still fit the window.
		for _,case in ipairs({
			{key="widthOnly",sizeX=720,width=720,height=660},
			{key="heightOnly",sizeY=540,width=840,height=540},
		}) do
			local sample=L.new({name="Classic_"..case.key,sizeX=case.sizeX,sizeY=case.sizeY,animation=0,
				profileStore={read=function() return nil end,write=function() return true end}})
			table.insert(windows,sample)
			sample:mount()
			local layout=sample:getLayout()
			assert(layout.width==case.width and layout.height==case.height,case.key.." constructor")
			sample:applyLayout({width=600,height=460})
			sample:setSurfaceEffects({windowShadowBlur=14})
			sample:resetLayout()
			local restored=sample:getLayout()
			assert(restored.width==case.width and restored.height==case.height,case.key.." reset")
			local layer=sample.root.UIShadow
			assert(layer.BlurRadius.Offset==14 and layer.Spread.X.Offset==4 and layer.Offset.Y.Offset==6,
				case.key.." reset must leave the custom blur and automatic geometry intact")
			sample:setSurfaceEffects({windowShadowBlur="Auto"})
			assert(sample:getSurfaceEffects().windowShadowBlur=="Auto" and layer.BlurRadius.Offset==26,
				case.key.." automatic shadow")
			result.defaults[case.key]={width=restored.width,height=restored.height,blur=layer.BlurRadius.Offset}
		end
	end
	local ok,err=pcall(run)
	for _,w in ipairs(windows) do w:destroy() end
	assert(ok,err)
	return result
end
