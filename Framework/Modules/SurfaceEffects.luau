-- One registry per window. Each target shares its theme binding's cleanup
-- connection. No extra UIShadow is allocated for an inactive tab or an off mode.
local Surface={}
Surface.__index=Surface
local groups={"controls","tabs","subtabs","sections","window","popups","panels",
	"checkboxes","switches","sliders","dropdowns","buttons","inputs","colorPickers"}
local defaults={controls="Default",checkboxes="Inherit",switches="Inherit",sliders="Inherit",dropdowns="Inherit",
	buttons="Inherit",inputs="Inherit",colorPickers="Inherit",tabs="Off",subtabs="Default",sections="Default",window="Default",popups="Default",panels="Default",
	glowColor="Accent",glowOpacity=38,glowBlur=9,glowSpread=1,shadowBlur=8,shadowOffset=2}
local limits={glowOpacity={0,100},glowBlur={0,32},glowSpread={0,6},shadowBlur={0,32},shadowOffset={-8,12}}
-- Auto follows the current style and shared effects. A numeric value only
-- overrides the window, leaving controls, popups and their bindings untouched.
local windowLimits={windowGlowOpacity={0,100},windowGlowBlur={0,32},windowGlowSpread={0,6},
	windowShadowBlur={0,32},windowShadowOffset={-8,12},windowShadowSpread={0,6}}
for key,range in pairs(windowLimits) do defaults[key]="Auto" limits[key]=range end
local modes={"Off","Shadow","Glow","Both"}
local inherited={"Default","Off","Shadow","Glow","Both"}
local overrides={"Inherit","Off","Shadow","Glow","Both"}
local function choices(key)
	if defaults[key]=="Inherit" then return overrides end
	return defaults[key]=="Default" and inherited or modes
end
-- A public patch must pass validation in full. Imports discard invalid fields.
function Surface.read(raw,strict)
	local patch={}
	if type(raw)~="table" then
		assert(not strict or raw==nil,"Expected a surfaceEffects table")
		return patch
	end
	for key,v in pairs(raw) do
		local bounds=limits[key]
		if key=="glowColor" then
			if typeof(v)=="Color3" then v=v:ToHex() end
			if v=="Accent" then patch[key]=v
			elseif type(v)=="string" and v:match("^#?%x%x%x%x%x%x$") then patch[key]=v:sub(-6):upper() end
		elseif windowLimits[key] and v=="Auto" then patch[key]=v
		elseif bounds then
			if type(v)=="number" and v%1==0 and v>=bounds[1] and v<=bounds[2] then patch[key]=v end
		elseif table.find(groups,key) and table.find(choices(key),v) then patch[key]=v end
		if strict and patch[key]==nil then error("Invalid surface effect "..tostring(key),2) end
	end
	return patch
end

-- Classic uses a soft window glow. Dark also lifts cards, thumbs and active subtabs.
-- Explicit effects retain the full opacity selected by the caller.
local function softEffect(self,key,mode)
	return mode=="Default" and ((key=="window" and self.classic) or
		(self.dark and (key=="sliders" or key=="subtabs" or key=="sections")))
end
local function windowValue(self,key)
	local o=self.values
	if o[key]~="Auto" then return o[key] end
	local base=o.window=="Default"
	local soft=base and self.classic
	if key=="windowShadowBlur" then return soft and 26 or base and 12 or o.shadowBlur end
	if key=="windowShadowOffset" then return soft and 6 or base and 1 or o.shadowOffset end
	if key=="windowShadowSpread" then return soft and 4 or 0 end
	if key=="windowGlowOpacity" then return soft and o.glowOpacity*.4 or o.glowOpacity end
	if key=="windowGlowBlur" then return soft and math.min(32,o.glowBlur*2) or o.glowBlur end
	return o.glowSpread
end

local function syncWindow(self)
	if not self.editors then return end
	for key in pairs(windowLimits) do
		local slider=self.editors[key]
		local value=math.round(windowValue(self,key))
		if slider and slider.value~=value then slider:set(value,true) end
	end
end

local function layer(object,name,color,transparency,blur,y,spread,order)
	local shadow=Instance.new("UIShadow")
	shadow.Name=name
	shadow.Color=color
	shadow.Transparency=transparency
	shadow.BlurRadius=UDim.new(0,blur)
	shadow.Offset=UDim2.fromOffset(0,y)
	shadow.Spread=UDim2.fromOffset(spread,spread)
	shadow.ShowBehindParent=false
	shadow.ZIndex=order
	shadow.Parent=object
	return shadow
end

function Surface:paint(key,object,target)
	local o=self.values
	local theme=self.theme
	local mode=o[key]=="Inherit" and o.controls or o[key]
	local base=mode=="Default" and target.blur
	local raised=self.dark and mode=="Default" and key=="sections"
	if raised then base=12 end
	local shade=target.active and (base or mode=="Shadow" or mode=="Both")
	local soft=softEffect(self,key,mode)
	local glow=target.active and (soft or mode=="Glow" or mode=="Both")
	if shade then
		local blur=key=="window" and windowValue(self,"windowShadowBlur") or base or o.shadowBlur
		local y=key=="window" and windowValue(self,"windowShadowOffset") or base and 1 or o.shadowOffset
		local spread=key=="window" and windowValue(self,"windowShadowSpread") or 0
		local s=target.shadow
		if not s then
			s=layer(object,"UIShadow",theme.Shadow,theme.ShadowTransparency,blur,y,spread,1)
			theme:bind(s,{Color="Shadow",Transparency="ShadowTransparency",Enabled="Shadows"})
			target.shadow=s
		else
			s.BlurRadius=UDim.new(0,blur)
			s.Offset=UDim2.fromOffset(0,y)
			s.Spread=UDim2.fromOffset(spread,spread)
		end
	elseif target.shadow then
		target.shadow:Destroy()
		target.shadow=nil
	end
	if glow then
		local color=self.customColor or theme.PrimaryColor
		local alpha=1-(key=="window" and windowValue(self,"windowGlowOpacity") or o.glowOpacity)/100
		local blur=key=="window" and windowValue(self,"windowGlowBlur") or o.glowBlur
		local spread=key=="window" and windowValue(self,"windowGlowSpread") or o.glowSpread
		if soft and key~="window" then
			local factor=key=="sections" and .055 or key=="subtabs" and .17 or .56
			alpha=1-o.glowOpacity*factor/100
			blur=math.clamp(math.round(o.glowBlur*(key=="sections" and 1.65 or 1)),0,32)
			spread=0
		end
		local g=target.glow
		if not g then
			g=layer(object,"Glow",color,alpha,blur,0,spread,2)
			target.glow=g
		else
			g.Transparency=alpha
			g.BlurRadius=UDim.new(0,blur)
			g.Spread=UDim2.fromOffset(spread,spread)
		end
		if soft then
			theme:bind(g,{Enabled="Shadows"})
		elseif target.soft then
			theme:unbind(g,"Enabled")
			g.Enabled=true
		end
		target.soft=soft
		if self.customColor then
			if target.accent then theme:unbind(g,"Color") target.accent=nil end
			g.Color=color
		elseif not target.accent then
			theme:bind(g,{Color="PrimaryColor"})
			target.accent=true
		end
	elseif target.glow then
		target.glow:Destroy()
		target.glow,target.accent,target.soft=nil,nil,nil
	end
end

function Surface:attach(object,key,blur,enabled)
	local bucket=self.targets[key]
	local target=bucket[object]
	local active=enabled~=false
	if not target then
		local entry=self.theme:track(object)
		if entry.bucket and entry.bucket~=bucket then
			local old=entry.bucket[object]
			if old.glow then old.glow:Destroy() end
			if old.shadow then old.shadow:Destroy() end
			entry.bucket[object]=nil
		end
		entry.bucket=bucket
		target={}
		bucket[object]=target
	elseif target.active==active and target.blur==blur then return end
	target.active,target.blur=active,blur
	local mode=self.values[key]
	if mode=="Inherit" then mode=self.values.controls end
	if target.shadow or target.glow or (active and mode~="Off" and (mode~="Default" or blur or softEffect(self,key,mode))) then
		self:paint(key,object,target)
	end
end

function Surface:setClassic(value)
	if self.classic==value then return end
	self.classic=value
	syncWindow(self)
	-- Reuse the existing root and shadow while switching style.
	if self.values.window=="Default" then
		for root,target in pairs(self.targets.window) do
			if target.active and root.Parent then self:paint("window",root,target) end
		end
	end
end

function Surface.new(theme,raw)
	local state=table.clone(defaults)
	for key,v in pairs(Surface.read(raw,true)) do state[key]=v end
	local self=setmetatable({theme=theme,values=state,initial=table.clone(state),targets={}},Surface)
	for _,key in ipairs(groups) do self.targets[key]={} end
	self.dark=theme.Preset=="Dark"
	-- Repaint only default effects that differ when entering or leaving Dark.
	-- Explicit Off, Shadow, Glow and Both preferences take priority.
	theme:onChanged(function(key,value)
		if key~="Preset" or self.dark==(value=="Dark") then return end
		self.dark=value=="Dark"
		for _,group in ipairs({"sections","sliders","subtabs"}) do
			local mode=self.values[group]
			if mode=="Inherit" then mode=self.values.controls end
			if mode=="Default" then
				for object,target in pairs(self.targets[group]) do
					if object.Parent and target.active then self:paint(group,object,target) end
				end
			end
		end
	end)
	if state.glowColor~="Accent" then self.customColor=Color3.fromHex(state.glowColor) end
	return self
end

function Surface.snapshot(w)
	local result={}
	for key,value in pairs(w.UI.surfaces.values) do
		if value~=defaults[key] or w.UI.surfaces.initial[key]~=defaults[key] then result[key]=value end
	end
	return next(result) and result or nil
end
function Surface.get(w) return table.clone(w.UI.surfaces.values) end

local function apply(w,patch,restore)
	local self=w.UI.surfaces
	local o=self.values
	local changed={}
	for key,value in pairs(patch) do
		if o[key]~=value then changed[key]=true o[key]=value end
	end
	if not next(changed) then return end
	if changed.glowColor then
		self.customColor=o.glowColor~="Accent" and Color3.fromHex(o.glowColor) or nil
	end
	-- Numeric drags update exactly one property on each affected layer.
	-- Precompute UDim values once per input instead of once per control.
	local delta=next(changed)
	local layerName,property,value
	if delta and not next(changed,delta) and limits[delta] and not windowLimits[delta] then
		layerName=delta:sub(1,4)=="glow" and "glow" or "shadow"
		if delta=="glowOpacity" then property,value="Transparency",1-o.glowOpacity/100
		elseif delta=="glowSpread" then property,value="Spread",UDim2.fromOffset(o.glowSpread,o.glowSpread)
		elseif delta=="shadowOffset" then property,value="Offset",UDim2.fromOffset(0,o.shadowOffset)
		else property,value="BlurRadius",UDim.new(0,o[delta]) end
	end
	for key in pairs(windowLimits) do
		if changed[key] then changed.window=true break end
	end
	local glow=changed.glowColor or changed.glowOpacity or changed.glowBlur or changed.glowSpread
	local shade=changed.shadowOffset or changed.shadowBlur
	for _,key in ipairs(groups) do
		local inherits=o[key]=="Inherit"
		local mode=inherits and o.controls or o[key]
		local soft=softEffect(self,key,mode)
		if changed[key] or (inherits and changed.controls) or (glow and (soft or mode=="Glow" or mode=="Both")) or (shade and (mode=="Shadow" or mode=="Both")) then
			for object,target in pairs(self.targets[key]) do
				if property and key~="window" and not soft then
					local effect=target[layerName]
					if effect then effect[property]=value end
				elseif object.Parent then self:paint(key,object,target) end
			end
		end
	end
	for key,control in pairs(self.editors or {}) do
		if key=="glowColor" and (changed.glowColor or changed.glowOpacity) then
			control:set(self.customColor or self.theme.PrimaryColor,1-o.glowOpacity/100,true)
		elseif changed[key] and not windowLimits[key] then
			if control.value~=o[key] then control:set(o[key],true) end
		end
	end
	if changed.window or glow or shade then syncWindow(self) end
	if not restore then w.SaveManager:changed() end
end

function Surface.set(w,patch)
	apply(w,patch==nil and w.UI.surfaces.initial or Surface.read(patch,true))
end
function Surface.restore(w,raw)
	local values=table.clone(w.UI.surfaces.initial)
	for key,v in pairs(raw or {}) do values[key]=v end
	apply(w,values,true)
end

function Surface.page(w,tab)
	tab:createSubTab({text="Effects",group="Appearance",searchTerms="window background glow shadows light blur spread offset",build=function(page)
		local self=w.UI.surfaces
		local o=self.values
		local editors={}
		self.editors=editors
		local elements=page:createSection({text="Control effects",id="effects.overrides"})
		local background=page:createSection({text="Window background",id="effects.background",position="Right"})
		local demo=page:createSection({text="Preview",id="effects.sample",position="Right"})
		demo:createCheckbox({text="Checkbox",id="effects.check",state=true,save=false})
		demo:createSwitch({text="Switch",id="effects.switch",state=true,save=false})
		demo:createSlider({text="Level",id="effects.level",default=64,suffix="%",save=false})
		demo:createDropdown({text="Quality",id="effects.menu",list={"Low","Medium","High"},default="High",save=false})
		local targets=page:createSection({text="Surface effects",id="effects.targets"})
		local captions={"All controls","Selected tab","Selected subtab","Sections","Window","Popups","Floating panels",
			"Checkboxes","Switches","Sliders","Dropdowns","Buttons","Text inputs","Color pickers"}
		for i,key in ipairs(groups) do
			local group=key=="window" and background or (key=="controls" or defaults[key]=="Inherit") and elements or targets
			editors[key]=group:createDropdown({text=captions[i],id="effects."..key,save=false,
				list=table.clone(choices(key)),default=o[key],callback=function(value) Surface.set(w,{[key]=value}) end})
		end
		targets:createButton({text="Reset effects",id="effects.reset",callback=function() Surface.set(w,nil) end})
		local glow=page:createSection({text="Glow",id="effects.light",position="Right"})
		local function adjust(section,key,label,unit)
			local range=limits[key]
			editors[key]=section:createSlider({text=label,id="effects."..key,min=range[1],max=range[2],default=windowLimits[key] and math.round(windowValue(self,key)) or o[key],suffix=unit or " px",
				save=false,callback=function(value) Surface.set(w,{[key]=value}) end})
		end
		adjust(background,"windowGlowOpacity","Glow opacity","%")
		adjust(background,"windowGlowBlur","Glow blur")
		adjust(background,"windowGlowSpread","Glow spread")
		adjust(background,"windowShadowBlur","Shadow blur")
		adjust(background,"windowShadowOffset","Shadow offset")
		adjust(background,"windowShadowSpread","Shadow spread")
		background:createButton({text="Reset window effects",id="effects.resetWindow",callback=function()
			local patch={window=self.initial.window}
			for key in pairs(windowLimits) do patch[key]=self.initial[key] end
			Surface.set(w,patch)
		end})
		background:createParagraph({text="Select Both for glow and shadow. Reset restores the window defaults and keeps your control effects."})
		editors.glowColor=glow:createPicker({text="Color",id="effects.glowColor",save=false,default=self.customColor or w.Theme.PrimaryColor,
			callback=function(color,control) Surface.set(w,{glowColor=color,glowOpacity=math.round((1-control:getTransparency())*100)}) end})
		editors.glowColor:set(editors.glowColor.value,1-o.glowOpacity/100,true)
		glow:createButton({text="Use accent color",id="effects.accent",callback=function() Surface.set(w,{glowColor="Accent"}) end})
		w.Theme:onChanged(function(key,value)
			if key=="PrimaryColor" and not self.customColor then editors.glowColor:set(value,1-o.glowOpacity/100,true) end
		end,glow.root)
		adjust(glow,"glowOpacity","Opacity","%")
		adjust(glow,"glowBlur","Blur")
		adjust(glow,"glowSpread","Spread")
		local shadow=page:createSection({text="Shadow",id="effects.dark",position="Right"})
		adjust(shadow,"shadowBlur","Blur")
		adjust(shadow,"shadowOffset","Vertical offset")
		shadow:createParagraph({text="Enable shadows in General. Inherit follows All controls."})

	end})
end

return Surface
