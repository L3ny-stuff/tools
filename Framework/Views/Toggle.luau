local Effects = require(script.Parent.Parent.Modules.Effects)
-- Both presentations use one controller, including confirmation and add-ons.
local icon = require(script.Parent.Parent.Modules.Icons)
local View = {}
local Marks = require(script.Parent.Marks)

local function addOptions(window, control, x)
	local UI, motion = window.UI, window.UI.Motion
	local More = UI:box(control.root, "More", x, 0, 22, 22, "Selected", 5, "TextButton")
	More.BackgroundTransparency = 1
	local dots = {}
	for i = 1, 3 do
		dots[i] = UI:box(More, "Dot", 5 + (i-1)*5, 10, 2, 2, "SecondaryTextColor", 2)
	end

	local hovered, active = false, nil
	local function highlight()
		if not More.Parent or not window.screenGui.Parent then return end
		local lit = hovered or active ~= nil
		motion:play(More, 0.14, {BackgroundTransparency = lit and 0.15 or 1})
		for _, dot in ipairs(dots) do
			window.Theme:bind(dot, {BackgroundColor3 = lit and "PrimaryColor" or "SecondaryTextColor"}, motion:duration(0.12))
		end
	end
	More.MouseEnter:Connect(function() hovered = true highlight() end)
	More.MouseLeave:Connect(function() hovered = false highlight() end)
	More.Activated:Connect(function()
		local panel = control.addonMenu:open(More)
		if not panel then return end
		hovered, active = false, panel
		highlight()
		panel.Destroying:Connect(function()
			if active == panel then active = nil highlight() end
		end)
	end)
	control.more = More
end

-- One outline follows both interactive targets. The label, switch, and
-- checkbox keep their original click handlers. Add-on buttons stay separate.
local function bindHover(ui,theme,control,button,switch,label,surface,n,hollow)
	local rim=ui:outline(surface,"PrimaryColor")
	local thickness=rim.Thickness
	local hovered,tween=false,nil
	local function draw(on,seconds)
		local plain=not switch and not n
		local idle=hollow and (on and .12 or .65) or (plain or (switch and n==4)) and 0 or 1
		theme:bind(rim,{Color=plain and not hovered and "Line" or "PrimaryColor"},seconds)
		if not switch and n then
			theme:bind(label,{TextColor3=on and "PrimaryTextColor" or hovered and "SecondaryTextColor" or "Muted"},seconds)
		end
		if tween then tween:Cancel() end
		tween=ui.Motion:play(rim,seconds,{
			Transparency=hovered and .06 or idle,
			Thickness=hovered and math.max(1.4,thickness) or thickness,
			BorderOffset=UDim.new(0,hovered and 2 or 0),
		})
	end
	-- Hiding a page, filtered row, or screen can skip MouseLeave. Only
	-- the active target needs to watch its ancestors for visibility changes.
	local watchers
	local function disconnect()
		if not watchers then return end
		for _,connection in ipairs(watchers) do connection:Disconnect() end
		watchers=nil
		hovered=false
	end
	local function leave()
		if not hovered then return end
		disconnect()
		if button.Parent and rim.Parent then draw(control.value,control.animation==0 and 0 or .15) end
	end
	local function enter()
		if hovered then return end
		hovered=true
		watchers={button.Destroying:Connect(disconnect)}
		local target=button
		while target do
			local key=target:IsA("GuiObject") and "Visible" or target:IsA("ScreenGui") and "Enabled"
			if not key then break end
			table.insert(watchers,target:GetPropertyChangedSignal(key):Connect(leave))
			target=target.Parent
		end
		draw(control.value,control.animation==0 and 0 or .12)
	end
	button.MouseEnter:Connect(enter)
	button.MouseLeave:Connect(leave)
	if switch then
		switch.MouseEnter:Connect(enter)
		switch.MouseLeave:Connect(leave)
	end
	return draw
end

function View.mount(window, control, options, style)
	local UI, Theme = window.UI, window.Theme:scope(options.theme)
	local row = control.root
	local box = style == "Checkbox"
	local button = UI:hit(row, UI:span(box and 0 or 41), 22)
	local Finishes=require(script.Parent.Finishes)
	local n = Finishes.base(style,control.type)
	local pad = box and (n and (window.design.CheckboxSize or 16)+(window.design.LabelGap or 8) or 21) or 0
	local label = UI:caption(button, "TextLabel", options.text, pad, 0, UI:span(pad), 22, nil, false, button)
	local background, circle, switch, slide, tick
	local paintMark,well,hollow
	if box and n then
		paintMark,well,hollow = Marks.checkbox(window,button,control,Theme,n)
	elseif box then
		background = UI:box(button, "Check", 1, 4, 14, 14, "Control", 4,nil,"checkboxes")
		tick = UI:text(background, "Tick", "✓", 0, -1, UI:span(), 15, "Control", true, 12, nil, "Values", true)
	else
		if n then
			background,circle = Marks.switch(window,row,n)
		else
			background = UI:box(row, "Background", UI:span(34), 1, 34, 20, nil, 12)
			circle = UI:box(background, "Circle", 2, 2, 16, 16, nil, 10)
			circle.BackgroundTransparency = 0
			UI.surfaces:attach(circle,"switches",3)
		end
		UI.surfaces:attach(background,"switches")
		switch = UI:box(row, "Switch", UI:span(36), -3, 38, 28, nil, nil, "TextButton")
		Theme:bind(label, {TextColor3 = "SecondaryTextColor"})
	end
	local drawHover=bindHover(UI,Theme,control,button,switch,label,well or background,n,hollow)
	Finishes.apply(UI,well or background,style,control.type)
	local view = {}
	function view:connect(press)
		button.Activated:Connect(press)
		if switch then switch.Activated:Connect(press) end
	end
	function view:reserve()
		local space = box and 0 or 41
		if #control.addons > 0 then space += 24 end
		if control.inlineSwatch then space += 24 end
		if control.hasBranch then space += 18 end
		button.Size = UDim2.new(1, -space, 0, 22)
	end
	function view:more()
		addOptions(window, control, UI:span(box and 22 or 61))
		self:reserve()
	end
	function view:swatch(picker)
		local swatch = picker.root.Swatch
		swatch.Parent, swatch.Position = row, UDim2.new(1, box and -45 or -83, 0, 3)
		swatch.Size = UDim2.fromOffset(16, 16)
		control.inlineSwatch, picker.inline = swatch, true
		self:reserve()
		local edit = UI:text(picker.root, "Edit", "Edit", UI:span(38), 0, 38, 20, "PrimaryColor", true, 12, "TextButton")
		edit.Activated:Connect(function() picker:open(edit) end)
	end
	function view:branch()
		self:reserve()
		local arrow = icon(UI, button, "arrow", "Muted")
		arrow.Position = UDim2.new(1, 9, 0.5, 0)
		arrow.Rotation = control.value and 0 or -90
		control.branchArrow = arrow
	end
	function view:paint(on, silent)
		local duration = silent and 0 or Effects.time(UI,control.animation)
		drawHover(on,duration)
		if paintMark then
			paintMark(on,duration)
			if control.branchArrow then UI.Motion:play(control.branchArrow,duration,{Rotation=on and 0 or -90}) end
			return
		end
		Theme:bind(background, {
			BackgroundColor3 = on and (n==7 and "Selected" or n~=4 and "PrimaryColor") or "Control",
			BackgroundTransparency = on and "AccentTransparency" or "ControlTransparency",
		}, duration)
		if circle then
			Theme:bind(circle, {BackgroundColor3 = on and ((n==4 or n==7) and "PrimaryColor" or "Handle") or "Muted"}, duration)
			if duration>0 and control.value ~= on and (not n or control.animation==3) then UI.Motion:pulse(circle, 0.84) end
			if slide then slide:Cancel() end
			slide = UI.Motion:play(circle, duration, {Position = n and UDim2.new(0,on and 24 or 10,0.5,0) or UDim2.fromOffset(on and 16 or 2, 2)},Effects.curve(control.animation))
		else
			tick.Visible = on
			Theme:bind(label, {TextColor3 = on and "PrimaryTextColor" or "SecondaryTextColor"}, duration)
		end
		if control.branchArrow then UI.Motion:play(control.branchArrow, duration, {Rotation = on and 0 or -90}) end
	end
	return view
end

return View
