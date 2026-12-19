-- The list can be hidden, or reduced to its draggable header. Neither changes a binding.
local Validate = require(script.Parent.Parent.Modules.Validate)
local Panel = {}
local width, header = 188, 34
local offset = UDim2.fromOffset

function Panel.position(window)
	local size = window.viewport.AbsoluteSize
	local x = math.max(0, size.X - width)
	local y = math.max(0, size.Y - window.keysHeight)
	window.keysPanel.Position = offset(math.round(window.keysX * x), math.round(window.keysY * y))
end

function Panel.refresh(window, animate)
	local panel = window.keysPanel
	if not panel then return end
	panel.Visible = window.showKeybinds and not window.hidden
	local count = 0
	for _, bind in ipairs(window.bindings) do
		local active = bind.key ~= "" and bind.enabled and bind.listed~=false
		bind.hud.Visible = active
		bind.hud.Position = UDim2.fromOffset(10,count*24)
		local status = bind.down and (bind.mode=="Hold" and "Holding" or "Pressed") or bind.released and "Released" or bind.mode
		if bind.mode=="Toggle" and not bind.down then status = bind.active and "On" or "Off" end
		bind.hud.Text = bind.text .. "  ·  " .. bind.key .. "  ·  " .. status
		window.Theme:bind(bind.hud,{TextColor3=(bind.active or bind.down or bind.released) and "PrimaryColor" or "SecondaryTextColor"},0.1)
		if active then count += 1 end
		for _, draw in ipairs(bind.views) do draw() end
	end
	window.noKeys.Visible = count == 0

	local height = window.keysMinimized and header or header + 6 + math.max(1, count) * 24
	if height ~= window.keysHeight then
		-- Keep the button under the pointer when folding. Clamp a restored list to the screen.
		if animate then
			local travel = math.max(1, window.viewport.AbsoluteSize.Y - height)
			window.keysY = math.clamp(panel.Position.Y.Offset / travel, 0, 1)
		end
		window.keysHeight = height
		local duration = animate and panel.Visible and 0.18 or 0
		-- An immediate profile load must also cancel an in-flight expand animation.
		if window.keysResize then window.keysResize:Cancel() end
		if window.keysRotate then window.keysRotate:Cancel() end
		window.keysResize = window.UI.Motion:play(panel, duration, {Size = offset(width, height)})
		window.keysRotate = window.UI.Motion:play(window.keysBar, duration, {Rotation = window.keysMinimized and 90 or 0})
		Panel.position(window)
	end
	window:syncPickers("showKeybinds", window.showKeybinds)
	if window.minimizePicker and window.minimizePicker.value ~= window.keysMinimized then
		window.minimizePicker:set(window.keysMinimized, true)
	end
end

function Panel.attach(window, options)
	local UI = window.UI
	window.showKeybinds = options.showKeybinds == true
	window.keysMinimized = options.keysMinimized == true
	window.onKeybindsMinimized = options.onKeybindsMinimized
	window.keysX, window.keysY = 0.012, 0.016

	local Root = UI:box(window.viewport, "Keybinds", 12, 12, width, header, "Section", 10)
	window.keysPanel = Root
	Root.ZIndex, window.root.ZIndex = 3, 2
	UI:outline(Root)
	UI.surfaces:attach(Root,"panels",7)

	-- Separate hit targets let the header move without swallowing the minimize click.
	local Grip = UI:box(Root, "MoveKeybinds", 0, 0, width-header, header, nil, nil, "TextButton")
	UI:text(Grip, "Title", "Keybinds", 11, 0, 116, header, "PrimaryTextColor", false, 13, nil, "Section titles", true)
	for i = 0, 5 do
		UI:box(Grip, "Dot", 136+(i%2)*5, 11+math.floor(i/2)*5, 2, 2, "Muted", 1)
	end
	local Button = UI:box(Root, "Minimize", width-header, 0, header, header, nil, nil, "TextButton")
	local Back = UI:box(Button, "Background", 4, 5, 24, 24, "Control", 6)
	UI:hover(Button, Back)
	UI:box(Back, "Minus", 7, 11, 10, 2, "PrimaryTextColor", 1)
	window.keysBar = UI:box(Back, "Plus", 7, 11, 10, 2, "PrimaryTextColor", 1)
	local Rows = UI:box(Root, "Rows", 0, header, width, 0)
	Rows.Size, Rows.ClipsDescendants = UDim2.new(1, 0, 1, -header), true
	window.keysRows = Rows
	window.noKeys = UI:text(Rows, "Empty", "No active keys", 10, 0, 168, 24, "Muted")

	function window:setKeysMinimized(minimized, silent)
		minimized = minimized == true
		if self.keysMinimized == minimized then return end
		self.keysMinimized = minimized
		self.SaveManager:changed()
		Panel.refresh(self, true)
		if not silent and self.onKeybindsMinimized then Validate.call("Keybind list minimize",self.onKeybindsMinimized,minimized,self) end
	end
	function window:showKeys(visible, silent)
		visible = visible == true
		if self.showKeybinds == visible then return end
		self.showKeybinds = visible
		self.SaveManager:changed()
		Panel.refresh(self)
		if visible then Panel.position(self) end
		if not silent and self.onKeysVisibility then Validate.call("Keybind list visibility",self.onKeysVisibility,visible,self.keysToggle) end
	end
	Button.Activated:Connect(function()
		if window.dismissConfirmation or window.hidden then return end
		window:setKeysMinimized(not window.keysMinimized)
	end)
	UI:drag(window, Grip, function(p, origin)
		local drag = window.drag
		drag.start = drag.start or Root.Position
		local size = window.viewport.AbsoluteSize
		window.keysX = math.clamp((drag.start.X.Offset + p.X-origin.X) / math.max(1,size.X-width), 0, 1)
		window.keysY = math.clamp((drag.start.Y.Offset + p.Y-origin.Y) / math.max(1,size.Y-window.keysHeight), 0, 1)
		Panel.position(window)
	end, function() return not window.dismissConfirmation end)
	Panel.refresh(window)
	window.viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Panel.position(window) end)
end

return Panel
