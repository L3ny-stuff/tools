local Validate = require(script.Parent.Parent.Modules.Validate)
-- One keyboard listener per window. Key names and enabled states are saved by ID.
local Keybind = {}
local Variants=require(script.Parent.Parent.Modules.Variants)
local Effects=require(script.Parent.Parent.Modules.Effects)
local function inputName(input)
	if input.UserInputType==Enum.UserInputType.Keyboard then return input.KeyCode.Name end
	if input.UserInputType==Enum.UserInputType.MouseButton2 or input.UserInputType==Enum.UserInputType.MouseButton3 then return input.UserInputType.Name end
end
local Popup = require(script.Parent.Popup)
Keybind.modes = {"Press","Hold","Toggle","Release"}
local Input = game:GetService("UserInputService")
local reserved = {Unknown=true, Escape=true, RightShift=true, Backspace=true, Delete=true}

function Keybind.valid(name)
	if name=="MouseButton2" or name=="MouseButton3" then return true end
	if name == "" then return true end
	if type(name) ~= "string" or #name > 40 or reserved[name] or not name:match("^[%w]+$") then return false end
	local ok,key = pcall(function() return Enum.KeyCode[name] end)
	return ok and key ~= nil
end

function Keybind.copy(values)
	local result = {}
	if type(values) ~= "table" then return result end
	for id,row in pairs(values) do
		if type(id)=="string" and #id<=256 and type(row)=="table" and Keybind.valid(row.key) and type(row.enabled)=="boolean" then
			local mode = table.find(Keybind.modes,row.mode) and row.mode or "Press"
			result[id] = {key = row.key, listed=row.listed~=false, enabled = row.enabled, mode = mode, active = mode=="Toggle" and row.active==true and row.enabled and row.key~=""}
		end
	end
	return result
end

function Keybind.snapshot(window)
	local result = Keybind.copy(window.savedBinds)
	for _, bind in ipairs(window.bindings) do
		result[bind.id] = {key = bind.key, listed=bind.listed~=false, enabled = bind.enabled, mode = bind.mode, active = bind.mode=="Toggle" and bind.active or false}
	end
	return result
end

local Panel = require(script.Parent.KeybindPanel)
local refresh = Panel.refresh
Keybind.position = Panel.position

function Keybind.attach(window, options)
	window.bindings, window.savedBinds = {}, {}
	Panel.attach(window, options)
	function window:stopCapture()
		if not self.capturing then return end
		self.capturing = nil
		refresh(self)
	end
	refresh(window)
end

local function release(bind)
	if bind.down and bind.mode == "Hold" and bind.active then
		bind.active = false
		if bind.callback then bind.callback(false, bind) end
	end
	bind.down = false
end

-- End held actions once, without refreshing controls during teardown.
function Keybind.dispose(window)
	window.capturing=nil
	for _,bind in ipairs(window.bindings) do
		local held=bind.down and bind.mode=="Hold" and bind.active
		bind.down,bind.active,bind.released=false,false,nil
		-- User callbacks may yield. Keep cleanup independent of them.
		if held and bind.callback then task.spawn(bind.callback,false,bind) end
	end
	table.clear(window.bindings)
end

function Keybind.releaseAll(window)
	for _,bind in ipairs(window.bindings) do release(bind) end
	refresh(window)
end

local function duplicate(window, owner, key)
	if key == "" then return false end
	for _,other in ipairs(window.bindings) do
		if other~=owner and other.enabled and other.key==key then return true end
	end
	return false
end

function Keybind.register(window, options)
	Validate.options(options,"Keybind")
	if options.group then Validate.text(options.group,"Keybind.group") end
	local id = assert(options.id or options.flag, "Keybind requires an id")
	-- Keybinds and controls share the same ID index.
	Validate.expect(not window.Flags[id],"Keybind","duplicate id "..id)
	local key = options.default or options.key or ""
	if typeof(key)=="EnumItem" then key=key.Name end
	Validate.expect(Keybind.valid(key),"Keybind ["..id.."]","reserved or invalid shortcut "..tostring(key))
	local bind = {group=options.group,views={},id=id,text=options.text or id,default=key,initial=options.enabled~=false}
	if options.callback then
		function bind.callback(state,handle) Validate.call("Keybind ["..id.."]",options.callback,state,handle) end
	end
	bind.defaultMode = options.mode or "Press"
	Validate.expect(table.find(Keybind.modes,bind.defaultMode)~=nil,"Keybind ["..id.."]","choose Press, Hold, Release or Toggle")
	bind.mode,bind.active=bind.defaultMode,false
	bind.kind="Keybind"
	bind.listed=options.listed~=false
	bind.defaultListed=bind.listed
	bind.type=Variants.get(window,options,"Keybind") or 1
	bind.animation=Effects.resolve(window,options,bind.type)
	function bind:setListed(on)
		assert(type(on)=="boolean","Expected boolean")
		if self.listed==on then return end
		self.listed=on
		window.SaveManager:changed()
		refresh(window)
	end
	local saved = window.savedBinds[id]
	bind.key, bind.enabled = key, bind.initial
	if saved then bind.listed=saved.listed~=false bind.key,bind.enabled,bind.mode,bind.active=saved.key,saved.enabled,saved.mode,saved.active end
	if duplicate(window,bind,bind.key) then bind.enabled,bind.active=false,false end
	bind.hud = window.UI:text(window.keysRows,"Shortcut","",10,0,168,24,"SecondaryTextColor",false,12,nil,"Controls",true)
	function bind:set(value,enabled)
		if typeof(value)=="EnumItem" then value=value.Name end
		if enabled==nil then enabled=self.enabled end
		if not Keybind.valid(value) or (enabled and duplicate(window,self,value)) then
			window:notify("Choose another key. This one is reserved or in use.")
			return false
		end
		release(self)
		if not enabled and self.active and self.callback then self.callback(false,self) end
		if not enabled then self.active=false end
		self.key,self.enabled=value,enabled
		window.SaveManager:changed()
		refresh(window)
		return true
	end
	function bind:setMode(mode)
		assert(table.find(Keybind.modes,mode), "Unknown keybind mode")
		if self.mode==mode then return end
		release(self)
		if self.active and self.callback then self.callback(false,self) end
		self.mode,self.active = mode,false
		window.SaveManager:changed()
		refresh(window)
	end
	-- The binding owns its flag. Its settings row only reflects that binding.
	assert(not window.Flags[id], "Duplicate control id " .. id)
	window.Flags[id] = bind
	table.insert(window.bindings,bind)
	if window.pageBuild then
		table.insert(window.pageBuild.undo, function()
			window.Flags[id] = nil
			table.remove(window.bindings)
			bind.hud:Destroy()
			refresh(window)
		end)
	end
	if window.addSettingsBinding then window:addSettingsBinding(bind) end
	refresh(window)
	return bind
end

function Keybind.restore(window, values, show, minimized)
	window:stopCapture()
	if show~=nil then window.showKeybinds=show end
	if minimized~=nil then window.keysMinimized=minimized end
	if values then
		window.savedBinds = Keybind.copy(values)
		local used={}
		for _,bind in ipairs(window.bindings) do
			local row = window.savedBinds[bind.id]
			bind.key,bind.enabled,bind.mode,bind.active,bind.down=bind.default,bind.initial,bind.defaultMode,false,false
			bind.listed=bind.defaultListed
			if row then bind.listed=row.listed~=false bind.key,bind.enabled,bind.mode,bind.active=row.key,row.enabled,row.mode,row.active end
			if bind.key~="" and bind.enabled then
				if used[bind.key] then bind.enabled,bind.active=false,false else used[bind.key]=true end
			end
		end
	end
	refresh(window)
end

function Keybind.input(window,input,handled)
	local key,owner=inputName(input),window.capturing
	if not key then return false end
	if owner then
		window:stopCapture()
		if Input:GetFocusedTextBox() then return true end
		if key=="Escape" then return true end
		if key=="Delete" or key=="Backspace" then owner:set("",false) else owner:set(key,true) end
		return true
	end
	if window.hidden or handled or Input:GetFocusedTextBox() or window.screenGui.Enabled == false or window.colorDraft then return false end
	for _,bind in ipairs(window.bindings) do
		if bind.key==key and bind.enabled then
			if bind.down then return true end
			bind.down,bind.released=true,nil
			if bind.mode=="Hold" then bind.active=true
			elseif bind.mode=="Toggle" then bind.active=not bind.active end
			if bind.mode~="Release" and bind.callback then
				if bind.mode=="Press" then bind.callback(nil,bind) else bind.callback(bind.active,bind) end
			end
			refresh(window)
			return true
		end
	end
	return false
end

function Keybind.ended(window,input)
	local key=inputName(input)
	if not key then return end
	for _,bind in ipairs(window.bindings) do
		if bind.down and bind.key==key then
			release(bind)
			local pulse={}
			bind.released=pulse
			task.delay(0.45,function()
				if bind.released==pulse and window.keysPanel.Parent then bind.released=nil refresh(window) end
			end)
			if bind.mode=="Release" and bind.callback and not window.dismissConfirmation and not Input:GetFocusedTextBox() then
				bind.callback(nil,bind)
			end
			refresh(window)
			return
		end
	end
end

function Keybind.create(window, section, options)
	Validate.options(options,"createKeybind")
	local UI = window.UI
	if not options.binding then options=Variants.restore(section,options,"Keybind") end
	local bind = options.binding or Keybind.register(window,options)
	local handle = section:row({text=bind.text, id=options.rowId or "Keybind/"..bind.id, save=false},22,"Keybind")
	handle.type,handle.animation=bind.type,bind.animation
	if not options.rowId then bind.root=handle.root end
	if bind.type>1 then return require(script.Parent.Parent.Views.Keybind).mount(window,handle.root,bind,section.depth,refresh) end
	local label = UI:caption(handle.root,"Label",bind.text,0,0,UI:span(120),22)
	-- Let Roblox measure each binding. Padding belongs to the key, not the row.
	local Key = UI:text(handle.root,"Key","",UI:span(41),2,0,18,"PrimaryTextColor",true,11,"TextButton","Values")
	Key.AnchorPoint,Key.AutomaticSize = Vector2.new(1,0),Enum.AutomaticSize.X
	Key.TextScaled,Key.TextTruncate=false,Enum.TextTruncate.None
	UI:make("UIPadding",Key,{PaddingLeft=UDim.new(0,6),PaddingRight=UDim.new(0,6)})
	UI:make("UISizeConstraint",Key,{MinSize=Vector2.new(8,18),MaxSize=Vector2.new(76,18)})
	local Mode = UI:text(handle.root,"Mode","",0,2,46,18,"SecondaryTextColor",true,11,"TextButton","Values",true)
	Mode.AnchorPoint,Mode.BackgroundTransparency=Vector2.new(1,0),0
	UI:make("UICorner",Mode,{CornerRadius=UDim.new(0,4)})
	UI.Theme:bind(Mode,{BackgroundColor3="Control"})
	UI:hover(Mode,Mode)
	local function fitKey()
		-- Studio may deliver a queued size change after the window was destroyed.
		if not label.Parent or not Key.Parent then return end
		local w=math.clamp(math.ceil(Key.AbsoluteSize.X/window.scale.Scale),20,82)
		Mode.Position=UDim2.new(1,-47-w,0,2)
		label.Parent.Size=UDim2.new(1,-99-w,0,22)
	end
	Key:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitKey)
	fitKey()
	Mode.Activated:Connect(function()
		window:stopCapture()
		local panel=Popup.open(window,Mode,124,124,1)
		for i,choice in ipairs(Keybind.modes) do
			local item=UI:text(panel,"Mode"..choice,choice,8,8+(i-1)*27,108,25,choice==bind.mode and "PrimaryColor" or "SecondaryTextColor",true,12,"TextButton","Menu items")
			UI:hover(item,item)
			item.Activated:Connect(function()
				Popup.close(window)
				bind:setMode(choice)
			end)
		end
	end)
	UI:make("UICorner",Key,{CornerRadius=UDim.new(0,4)})
	Key.BackgroundTransparency=0
	local Switch = UI:box(handle.root,"Switch",UI:span(34),1,34,20,nil,12,"TextButton")
	UI.surfaces:attach(Switch,"switches")
	local Knob = UI:box(Switch,"Circle",2,2,16,16,"Handle",10)
	UI.surfaces:attach(Knob,"switches",3)
	Switch.BackgroundTransparency=0
	UI:hover(Key,Key)
	UI:hover(Switch,Switch)
	local function draw()
		if not handle.root.Parent then return end
		Mode.Text=bind.mode
		local active=bind.enabled and bind.key~=""
		Key.Text=window.capturing==bind and "Press key" or (bind.key=="" and "None" or bind.key)
		UI.Theme:bind(Key,{BackgroundColor3=window.capturing==bind and "TabOnColor" or "Control"})
		UI.Theme:bind(Switch,{BackgroundColor3=active and "PrimaryColor" or "Control"},0.15)
		UI.Theme:bind(Knob,{BackgroundColor3=active and "Handle" or "Muted"},0.15)
		UI.Motion:play(Knob,0.15,{Position=UDim2.fromOffset(active and 16 or 2,2)})
	end
	local function capture()
		if window.capturing==bind then window:stopCapture() return end
		window.capturing=bind
		refresh(window)
	end
	Key.Activated:Connect(capture)
	Switch.Activated:Connect(function()
		window:stopCapture()
		if bind.key=="" then capture() else bind:set(bind.key,not bind.enabled) end
	end)
	table.insert(bind.views, draw)
	local function detach()
		local index = table.find(bind.views, draw)
		if index then table.remove(bind.views, index) end
	end
	handle.root.Destroying:Connect(detach)
	if window.pageBuild then table.insert(window.pageBuild.undo, detach) end
	draw()
	return bind
end

return Keybind
