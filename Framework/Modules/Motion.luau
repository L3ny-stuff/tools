local Motion = {}
Motion.__index = Motion

local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local origin = UDim2.fromOffset(0, 0)

function Motion.new()
	return setmetatable({labels = {}}, Motion)
end

function Motion:duration(seconds)
	return (self.disabled or GuiService.ReducedMotionEnabled) and 0 or seconds
end

function Motion:play(object, seconds, properties, easing)
	if self:duration(seconds) == 0 then
		for property, value in pairs(properties) do object[property] = value end
		return
	end
	local info = TweenInfo.new(seconds * (self.speedFactor or 1), easing or Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	local tween = TweenService:Create(object, info, properties)
	tween:Play()
	return tween
end

-- Animate the visual content, leaving hit targets in place. A new tween
-- targeting the same property replaces the old one even on rapid presses.
function Motion:pulse(object, start)
	if self:duration(1) == 0 then return end
	local scale = object:FindFirstChild("Feedback")
	if not scale then
		scale = Instance.new("UIScale")
		scale.Name,scale.Parent = "Feedback",object
	end
	scale.Scale = start or 0.9
	self:play(scale,0.19,{Scale=1},Enum.EasingStyle.Quart)
end

-- Stop any active scroll if the row disappears without a mouse-leave event.
local function visible(clip)
	local p, size = clip.AbsolutePosition, clip.AbsoluteSize
	local node = clip.Parent
	while node do
		if node:IsA("ScreenGui") then return node.Enabled end
		if node:IsA("GuiObject") then
			if not node.Visible then return false end
			if node.ClipsDescendants then
				local top, bottom = node.AbsolutePosition.Y, node.AbsolutePosition.Y + node.AbsoluteSize.Y
				if p.Y >= bottom or p.Y + size.Y <= top then return false end
			end
		end
		node = node.Parent
	end
	return false
end

-- Slide only the overflow past the clip. The label always contains the full text.
local function advance(label, state, dt)
	if not visible(label.Parent) or GuiService.ReducedMotionEnabled then
		state.rest()
		return
	end
	state.elapsed += dt
	local t = state.elapsed - 0.18
	if t <= 0 then return end

	local progress
	if t < state.pan then
		progress = t / state.pan
	elseif t < state.pan + 1.15 then
		progress = 1
	elseif t < state.pan + 1.85 then
		local a = (t - state.pan - 1.15) / 0.7
		progress = 1 - a*a*(3 - 2*a)
	else
		state.rest()
		return
	end
	if progress ~= state.progress then
		label.Position = UDim2.fromScale(-progress * state.overflow, 0)
		state.progress = progress
	end
end

function Motion:remove(label)
	self.labels[label] = nil
	if self.clock and not next(self.labels) then
		self.clock:Disconnect()
		self.clock = nil
	end
end

function Motion:watch(label, clip, target, onRest)
	local watching
	local function rest()
		if not watching then return end
		for _, connection in ipairs(watching) do connection:Disconnect() end
		watching = nil
		self:remove(label)
		label.Position = origin
		label.AutomaticSize = Enum.AutomaticSize.None
		label.TextTruncate = Enum.TextTruncate.AtEnd
		if onRest then onRest() end
	end
	local function measure()
		if not watching then return end
		local w, available = label.AbsoluteSize.X, clip.AbsoluteSize.X
		if available <= 0 or w <= available + 0.5 then
			self:remove(label)
			label.Position = origin
			return
		end
		local extra = (w - available) / available
		self.labels[label] = {
			elapsed = 0, overflow = extra, rest = rest,
			pan = math.max(0.55, extra * available / 36),
		}
		label.Position = origin
		if not self.clock then
			self.clock = RunService.Heartbeat:Connect(function(dt)
				for text, state in pairs(self.labels) do
					if text.Parent then advance(text, state, dt) else self:remove(text) end
				end
			end)
		end
	end
	local function start()
		if watching or GuiService.ReducedMotionEnabled then return end
		-- Only the hovered label needs to react to text edits or a moving divider.
		watching = {
			label:GetPropertyChangedSignal("AbsoluteSize"):Connect(measure),
			clip:GetPropertyChangedSignal("AbsoluteSize"):Connect(measure),
			label:GetPropertyChangedSignal("Text"):Connect(measure),
		}
		label.TextTruncate = Enum.TextTruncate.None
		label.AutomaticSize = Enum.AutomaticSize.X
		measure()
	end
	if target then
		target.MouseEnter:Connect(start)
		target.MouseLeave:Connect(rest)
	end
	label.Destroying:Connect(function() self:remove(label) end)
	return start
end

-- Inputs and buttons must keep their geometry, focus and underlying value.
-- Measure one temporary text run on hover and only animate it if it overflows.
function Motion:watchField(field)
	local clip, text, original, watching
	local function stop()
		if not clip then return end
		for _, connection in ipairs(watching) do connection:Disconnect() end
		watching = nil
		local old = clip
		clip = nil
		if original ~= nil then field.TextTransparency = original original = nil end
		self:remove(text)
		old:Destroy()
	end
	field.MouseEnter:Connect(function()
		if clip or field.Text == "" or field.TextWrapped or not field.TextBounds or self:duration(1)==0 then return end
		if field:IsA("TextBox") and field:IsFocused() then return end
		watching = {}
		for _, prop in ipairs({"Text","AbsoluteSize","FontFace","TextSize","TextColor3"}) do
			table.insert(watching, field:GetPropertyChangedSignal(prop):Connect(stop))
		end
		clip = Instance.new("Frame")
		clip.Name,clip.ClipsDescendants,clip.BackgroundTransparency = "TextViewport",true,1
		clip.Size = UDim2.fromScale(1,1)
		clip.Parent = field
		text = Instance.new("TextLabel")
		text.Text,text.FontFace,text.TextSize = field.Text,field.FontFace,field.TextSize
		text.TextColor3,text.TextXAlignment = field.TextColor3,Enum.TextXAlignment.Left
		text.BackgroundTransparency,text.TextTransparency = 1,1
		text.Size,text.AutomaticSize = UDim2.fromScale(0,1),Enum.AutomaticSize.X
		text.Parent = clip
		local measured = clip
		RunService.Heartbeat:Once(function()
			if not clip or measured~=clip or not field.Parent then return end
			if text.AbsoluteSize.X<=clip.AbsoluteSize.X+0.5 then stop() return end
			original = field.TextTransparency
			field.TextTransparency,text.TextTransparency = 1,original
			local start = self:watch(text,clip,nil,stop)
			start()
		end)
	end)
	field.MouseLeave:Connect(stop)
	if field:IsA("TextBox") then field.Focused:Connect(stop) end
	field.Destroying:Connect(function() if text then self:remove(text) end clip=nil end)
end

-- Movement belongs to the button contents. Keep the final hit rectangles
-- and scroll bounds stable while a resize continues or changes direction.
local function finishReveal(self,button,record)
	if not self.tabReveals or self.tabReveals[button]~=record then return end
	self.tabReveals[button]=nil
	if not next(self.tabReveals) then self.tabReveals=nil end
	if record.finished then record.finished:Disconnect() end
	record.move:Cancel()
	record.fade:Cancel()
	if record.label.Parent then record.label.TextTransparency=record.rest end
	record.pad:Destroy()
end

function Motion:stopTabReveals()
	local active=self.tabReveals
	if not active then return end
	for button,record in pairs(active) do finishReveal(self,button,record) end
end

function Motion:revealTab(button,label,opening,order)
	if not button.Visible or self:duration(1)==0 then return end
	local step=math.min(order-1,5)
	local x=opening and -7-step*1.5 or 9
	local y=opening and 3 or -3
	local duration=opening and .2+.014*step or .19
	local pad=Instance.new("UIPadding")
	pad.Name="SubtabEntrance"
	pad.PaddingLeft,pad.PaddingRight=UDim.new(0,x),UDim.new(0,-x)
	pad.PaddingTop,pad.PaddingBottom=UDim.new(0,y),UDim.new(0,-y)
	pad.Parent=button
	local record={pad=pad,label=label,rest=label.TextTransparency}
	self.tabReveals=self.tabReveals or {}
	self.tabReveals[button]=record
	label.TextTransparency=math.max(.72,record.rest)
	record.fade=self:play(label,duration*.78,{TextTransparency=record.rest},Enum.EasingStyle.Sine)
	record.move=self:play(pad,duration,{
		PaddingLeft=UDim.new(),PaddingRight=UDim.new(),PaddingTop=UDim.new(),PaddingBottom=UDim.new(),
	},Enum.EasingStyle.Cubic)
	record.finished=record.move.Completed:Once(function() finishReveal(self,button,record) end)
end

function Motion:destroy()
	self:stopTabReveals()
	if self.clock then self.clock:Disconnect() end
	self.clock = nil
	table.clear(self.labels)
end

return Motion
