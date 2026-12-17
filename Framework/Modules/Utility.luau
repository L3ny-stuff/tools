local Fonts = require(script.Parent.Fonts)
local Motion = require(script.Parent.Motion)
local Utility = {}
Utility.__index = Utility
local offset = UDim2.fromOffset
-- Keep handles and icons round when the author changes panel geometry.
local fixed = {Ring=true, Dot=true, Circle=true, High=true, Low=true, Cursor=true, Grip=true}

function Utility.new(theme)
	return setmetatable({Theme = theme, Motion = Motion.new(), scaledLabels = {}}, Utility)
end

function Utility:make(class, parent, properties)
	local object = Instance.new(class)
	for key, value in pairs(properties or {}) do
		object[key] = value
	end
	object.Parent = parent
	return object
end

-- Use UI:span(12) for the parent's width minus 12, for sizes or right-aligned positions.
function Utility:span(inset)
	return UDim.new(1, -(inset or 0))
end

local function horizontal(x, y)
	if type(x) == "number" then return offset(x, y) end
	return UDim2.new(x.Scale, x.Offset, 0, y)
end

function Utility:box(parent, name, x, y, width, height, color, radius, class, surface)
	local box = self:make(class or "Frame", parent, {
		Name = name, Position = horizontal(x, y), Size = horizontal(width, height),
		BorderSizePixel = 0, BackgroundTransparency = color and 0 or 1,
	})
	if color=="Control" then
		self.Theme:bind(box,{BackgroundColor3=color,BackgroundTransparency="ControlTransparency"})
		if surface==nil and radius and name~="Badge" and name~="Halo" then surface="controls" end
	elseif color then self.Theme:bind(box,{BackgroundColor3=color}) end
	if surface then self.surfaces:attach(box,surface) end
	if radius and not fixed[name] then
		local specific = if name=="Window" then self.design.WindowRadius
			elseif color=="Section" then self.design.SectionRadius
			elseif color=="Control" then self.design.ControlRadius else nil
		radius = specific or self.design.CornerRadius or radius
	end
	if radius then self:make("UICorner", box, {CornerRadius = UDim.new(0, radius)}) end
	if box:IsA("TextButton") then
		box.Text, box.AutoButtonColor = "", false
	end
	if box:IsA("TextBox") then
		box.Text, box.ClearTextOnFocus = "", false
	end
	if box:IsA("ScrollingFrame") then
		box.CanvasSize = offset(0, 0)
		box.ScrollingDirection = Enum.ScrollingDirection.Y
		box.ScrollBarThickness = 0
		box.ElasticBehavior = Enum.ElasticBehavior.Never
	end
	return box
end

-- Use the same heading treatment on page sections and popup groups.
-- Never change the source name used by a profile, search or selection.
function Utility:heading(text)
	if not text:find("%s") then
		text = text:lower():gsub("^%l", string.upper)
	end
	return text
end

function Utility:text(parent, name, text, x, y, w, h, key, centered, size, class, role, fit, caption)
	local label = self:box(parent, name, x, y, w, h, nil, nil, class or "TextLabel")
	label.Text = role == "Section titles" and self:heading(text) or text
	label.TextXAlignment = centered and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd
	self.Theme:bind(label, {TextColor3 = key or "SecondaryTextColor"})
	if not key or key == "SecondaryTextColor" then self.Theme:bind(label, {TextTransparency = "TextTransparency"}) end
	if key == "PrimaryTextColor" then self.Theme:bind(label, {TextTransparency = "TitleTransparency"}) end
	role = role or (class == "TextBox" and "Values" or class == "TextButton" and "Buttons" or "Controls")
	Fonts.track(self, label, role, size or 12, fit or class == "TextButton")
	if not caption then self.Motion:watchField(label) end
	return label
end

-- Let Roblox measure the actual font. Only the text can move within this clip.
function Utility:caption(parent, name, text, x, y, w, h, key, centered, hoverTarget, role)
	local Clip = self:box(parent, name .. "Clip", x, y, w, h)
	Clip.ClipsDescendants = true
	local Label = self:text(Clip, name, text, 0, 0, self:span(), h, key, centered, nil, nil, role, self.Motion:duration(1) == 0, true)
	if self.Motion:duration(1) > 0 then
		self.Motion:watch(Label, Clip, hoverTarget or Clip)
	end
	return Label
end

function Utility:outline(object, color)
	local line = self:make("UIStroke", object, {
		Thickness = self.design.BorderThickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
	self.Theme:bind(line, {Color = color or "Line"})
	return line
end

function Utility:shadow(object, blur)
	local shadow = self:make("UIShadow", object, {
		BlurRadius = UDim.new(0, blur or 10), Offset = offset(0, 1),
	})
	self.Theme:bind(shadow, {Color = "Shadow", Transparency = "ShadowTransparency", Enabled = "Shadows"})
	return shadow
end

function Utility:hover(button, object)
	local outline = self:outline(object, "PrimaryColor")
	outline.Transparency = 1
	button.MouseEnter:Connect(function() self.Motion:play(outline,0.12,{Transparency=0.32}) end)
	button.MouseLeave:Connect(function() self.Motion:play(outline,0.16,{Transparency=1}) end)
	return outline
end

function Utility:hit(parent, width, height)
	return self:box(parent, "HitArea", 0, 0, width, height, nil, nil, "TextButton")
end

function Utility:gradient(parent, a, b, rotation, alpha)
	local params = {Color = ColorSequence.new(a, b), Rotation = rotation or 0}
	if alpha then params.Transparency = NumberSequence.new(1, 0) end
	return self:make("UIGradient", parent, params)
end

-- Ratios use rendered pixels, so dragging also works inside a UIScale.
function Utility:drag(window, object, callback, canStart, finish)
	object.Active = true
	object.InputBegan:Connect(function(input)
		local kind = input.UserInputType
		if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
		if window.drag or (canStart and not canStart(input.Position)) then return end
		local drag = {object = object, input = input, origin = input.Position, move = callback, finish = finish}
		window.drag = drag
		-- A second touch cannot steal the gesture or scroll a parent while editing.
		if kind == Enum.UserInputType.Touch then
			local scroll = object:FindFirstAncestorWhichIsA("ScrollingFrame")
			if scroll and scroll.ScrollingEnabled then
				drag.scroller = scroll
				scroll.ScrollingEnabled = false
			end
		end
		callback(input.Position, input.Position)
	end)
end

function Utility:ratio(object, position)
	local p, size = object.AbsolutePosition, object.AbsoluteSize
	return math.clamp((position.X - p.X) / math.max(size.X, 1), 0, 1),
		math.clamp((position.Y - p.Y) / math.max(size.Y, 1), 0, 1)
end

return Utility
