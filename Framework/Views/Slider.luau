local Effects = require(script.Parent.Parent.Modules.Effects)
local Skins = require(script.Parent.Skins)
local Slider = {}
local offset = UDim2.fromOffset

-- Shared editable number box. Keep the suffix out of the input while typing.
function Slider.field(window, row, name, options, get, set)
	local suffix = options.suffix or ""
	-- Reserve the widest endpoint so crossing a digit boundary cannot move a live track.
	local digits = math.max(#tostring(options.min or 0), #tostring(options.max or 100))
	local meter = options.style == "Meter"
	local width = math.clamp(9 + 7 * (digits + (utf8.len(suffix) or #suffix)), 32, 57)
	local UI = window.UI
	local Box = UI:box(row, name, 0, 0, 30, 20, "Control", 4,nil,"sliders")
	if meter then
		window.Theme:unbind(Box, "BackgroundTransparency")
		Box.BackgroundTransparency = 1
		width = math.max(width, 36)
	end
	local Value = UI:text(Box, meter and name == "Box" and "Step" or "Value", "", 0, 0, UI:span(), 20, "SecondaryTextColor", true, 11, "TextBox", "Values", true)
	local function display(n)
		if meter and name == "Box" then return tostring(options.step or 1) end
		return tostring(n) .. (meter and "" or suffix)
	end
	if meter then window.Theme:bind(Value, {TextColor3="Muted"}) end
	if options.type==11 then
		window.Theme:unbind(Box,"BackgroundTransparency")
		Box.BackgroundTransparency=1
		Value.TextXAlignment=Enum.TextXAlignment.Right
		width=math.max(28,width-5)
		window.Theme:bind(Value,{TextColor3="Muted"})
	end
	local outline = UI:outline(Box, "PrimaryColor")
	local editing, hovering = false, false
	local function highlight()
		UI.Motion:play(outline, 0.12, {Transparency = editing and 0 or hovering and 0.45 or 1})
	end
	outline.Transparency = 1
	Value.MouseEnter:Connect(function() hovering = true highlight() end)
	Value.MouseLeave:Connect(function() hovering = false highlight() end)
	Value.Focused:Connect(function()
		editing = true
		Value.Text = tostring(get())
		Value.CursorPosition, Value.SelectionStart = #Value.Text + 1, 1
		highlight()
	end)
	Value.FocusLost:Connect(function(_, input)
		editing = false
		local n = tonumber(Value.Text)
		if input and input.KeyCode == Enum.KeyCode.Escape then n = nil end
		if n and math.abs(n) < math.huge and n ~= get() then set(n) end
		Value.Text = display(get())
		highlight()
	end)
	Box.Size = offset(width, 20)
	local lastInset
	return function(value, inset)
		if not editing then Value.Text = display(value) end
		if inset ~= lastInset then
			Box.Position = UDim2.new(1, -inset - width, 0, 0)
			lastInset = inset
		end
		return inset + width + 6
	end
end

function Slider.track(window, section, options, kind)
	local UI, Theme = window.UI, window.Theme:scope(options.theme)
	local style = options.style
	local meter = style == "Meter"
	local inline, classic = style == "Inline", style == "Classic"
	-- The lower track ends at 34. Reserve 5 more pixels below its handle.
	local Control = section:row(options, meter and 36 or inline and 20 or 39, kind)
	local n=options.type
	Control.style,Control.type,Control.animation = style,n,Effects.resolve(window,options,n)
	local Finishes=require(script.Parent.Finishes)
	n=Finishes.base(kind,n)
	local Row = Control.root
	local TextLabel = UI:caption(Row, "TextLabel", options.text, 0, 0, UI:span(38), 20)
	local Line = UI:box(Row, "Line", 0, 28, UI:span(), inline and 5 or 6, inline and "Muted" or "Control", 4,nil,"sliders")
	if inline then Line.BackgroundTransparency = 0.28 end
	local Fill = UI:box(Line, "Fill", 0, 0, 0, 6, "PrimaryColor", 4)
	local Drag = UI:box(Row, "Drag", 0, 21, UI:span(), 19, nil, nil, "TextButton")
	Theme:bind(Fill, {BackgroundColor3 = "PrimaryColor", BackgroundTransparency = "AccentTransparency"})
	local height = window.design.TrackHeight or (n and ({6,3,8,5,10,4,15,5,3,9,10,5})[n] or inline and 5 or 6)
	if Control.type==23 then
		height=10
		Skins.radius(Line,1) Skins.radius(Fill,1)
		UI:outline(Line,"Line")
		UI:gradient(Fill,Color3.new(.55,.61,.72),Color3.new(1,1,1),0)
	elseif Control.type==24 then
		for i=1,9 do
			local tick=UI:box(Line,"Graduation",0,0,1,i==5 and 8 or 5,"Muted")
			tick.Position=UDim2.new(i/10,0,1,1)
		end
	end
	if not meter then
		if not inline then
			Line.Position=offset(0,31-math.floor(height/2))
			Line.Size=UDim2.new(1,0,0,height)
			if n==11 then
				Control.height=36
				Row.Size=UDim2.new(Row.Size.X.Scale,Row.Size.X.Offset,0,36)
				Line.Position=offset(0,math.min(23,35-height))
				Drag.Position,Drag.Size=offset(0,19),UDim2.new(1,0,0,18)
				UI:hover(Drag,Line)
			end
		end
		if n==12 then
			for i=1,9 do
				local notch=UI:box(Line,"Tick",0,0,1,3,"Muted")
				notch.Position=UDim2.new(i/10,0,1,2)
			end
		end
		if n==3 then
			Skins.segments(UI,Line,12,3,0)
			Skins.radius(Line,1)
			Skins.radius(Fill,1)
		elseif n==5 then UI:gradient(Fill,Color3.new(0.55,0.62,1),Color3.new(1,1,1),0) end
	end
	-- A drag or load takes over immediately.
	-- The value and its callback commit once, independently of the display tween.
	function Control:fit(width, inset)
		if self.trackWidth == width and (not inset or self.inset == inset) then return end
		self.trackWidth = width
		self.inset = inset or self.inset
		local used = self.inset or 0
		if inline then
			local track = math.clamp(math.round(width * 0.57) - used, 48, 98)
			track = math.min(track, math.max(32, width - used - 44))
			used += track
			Line.Size, Line.Position = offset(track,height), UDim2.new(1,-used,0,10-math.floor(height/2))
			Drag.Size, Drag.Position = offset(track, 26), UDim2.new(1, -used, 0, -3)
			used += 8
		end
		TextLabel.Parent.Size = UDim2.new(1, -math.min(used, math.max(width - 1,0)), 0, 20)
	end
	if meter then
		Line.Position, Line.Size = offset(0,21), UDim2.new(1,0,0,15)
		UI:outline(Line)
		UI:gradient(Fill, Color3.new(0.86,0.86,0.90), Color3.new(0.65,0.65,0.69), 90)
		Drag.Size, Drag.Position = UDim2.new(1,0,0,18), offset(0,19)
		local Readout = UI:text(Line, "Value", "", 1, -1, UI:span(2), 17, "PrimaryTextColor", true, 13, nil, "Values", true)
		Readout.TextStrokeTransparency, Readout.ZIndex = 0.36, 2
		window.Theme:bind(Readout, {TextStrokeColor3 = "Control"})
		UI:hover(Drag, Line)
		local suffix = options.suffix or ""
		function Control:showMeter(low, high)
			Readout.Text = tostring(low) .. (high and " – " .. tostring(high) or "") .. suffix
		end
		if kind == "Slider" then
			for _, sign in ipairs({-1, 1}) do
				local button = UI:text(Row, sign < 0 and "Less" or "More", sign < 0 and "−" or "+", UI:span(sign < 0 and 36 or 18),0,18,19,"SecondaryTextColor",true,14,"TextButton")
				button.Activated:Connect(function()
					Control:nudge(sign)
				end)
				button.MouseEnter:Connect(function() window.Theme:bind(button,{TextColor3="PrimaryColor"}) end)
				button.MouseLeave:Connect(function() window.Theme:bind(button,{TextColor3="SecondaryTextColor"}) end)
			end
		end
	end
	local transitions = {}
	function Control:paint(object, goal, animate)
		local previous = transitions[object]
		if previous then previous:Cancel() end
		local duration = self.animation and Effects.time(UI,self.animation) or 0.24
		transitions[object] = UI.Motion:play(object, animate and duration or 0, goal, Effects.curve(self.animation,true))
	end
	local function thumb(name)
		if meter or (kind=="Slider" and (n==11 or n==3 or n==5)) then return function() end end
		local size = window.design.ThumbSize or (classic and 10 or n==6 and 10 or 13)
		local point = UI:box(Line, name, 0, 0, size, size, "Handle", classic and 2 or 8)
		point.AnchorPoint = Vector2.new(0.5, 0.5)
		if n==1 then point.UICorner.CornerRadius=UDim.new(1,0) end
		if Control.type==23 then
			point.Size=offset(4,14) Skins.radius(point,0) UI:outline(point,"Line")
		elseif n==4 or n==11 then
			point.Size=offset(4,size+1)
			Skins.radius(point,2)
		elseif n==6 then
			Skins.radius(point,1)
			point.Rotation=45
		elseif n==2 then
			UI:box(point,"Core",math.floor(size/2)-2,math.floor(size/2)-2,4,4,"PrimaryColor",4)
		elseif n==9 then
			local halo=UI:box(point,"Halo",2,2,size-4,size-4,"Control",9)
			halo.AnchorPoint,halo.Position=Vector2.new(.5,.5),UDim2.fromScale(.5,.5)
			UI:outline(halo,"PrimaryColor")
		elseif n==10 then
			Skins.radius(point,2)
			for _,x in ipairs({-2,1}) do
				local grip=UI:box(point,"Grip",0,0,1,7,"Control")
				grip.Position=UDim2.new(.5,x,.5,-3)
			end
		end
		if not classic then UI.surfaces:attach(point,"sliders",4) end
		local ring = UI:outline(point, "PrimaryColor")
		ring.Transparency = 1
		local function emphasize(active)
			local diameter = active and size + 2 or size
			UI.Motion:play(ring, 0.14, {Transparency = active and 0.3 or 1})
			UI.Motion:play(point, 0.14, {Size = offset((n==4 or n==11) and 4 or diameter,diameter)})
		end
		Drag.MouseEnter:Connect(function() emphasize(true) end)
		Drag.MouseLeave:Connect(function() emphasize(false) end)
		return function(fraction, animate)
			Control:paint(point, {Position = UDim2.new(fraction, size * (0.5 - fraction), 0.5, 0)}, animate)
		end
	end
	Finishes.apply(UI,Line,kind,Control.type)
	return Control, Line, Fill, Drag, thumb
end

return Slider
