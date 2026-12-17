-- A short stack for one window. Repeated changes to a slider reuse its toast.
local Notification = {}
local offset = UDim2.fromOffset

local function arrange(window)
	local counts = {Window=0, Screen=0}
	for _,entry in ipairs(window.notices) do
		local location = window.hidden and "Screen" or entry.position or window.notificationPosition
		local screen = location=="Screen"
		local target = screen and window.viewport or window.root
		counts[location] += 1
		if entry.root.Parent ~= target then entry.root.Parent = target end
		local margin = screen and 20 or 16
		local y = -margin-58-(counts[location]-1)*68
		window.UI.Motion:play(entry.root,0.2,{Position=UDim2.new(1,-232-margin,1,y)})
	end
end
Notification.arrange = arrange

local function cancelTimer(entry)
	if entry.timer then task.cancel(entry.timer) entry.timer=nil end
end

function Notification.clear(window)
	for _,entry in ipairs(window.notices) do
		cancelTimer(entry)
		entry.closed=true
	end
	table.clear(window.notices)
end

function Notification.show(window, settings)
	if type(settings) == "string" then settings = {text = settings} end
	local UI, stack = window.UI, window.notices
	if window.destroyed or not window.root.Parent then return end
	local entry
	local position = settings.position
	if position~="Screen" and position~="Window" then position=nil end
	for _, existing in ipairs(stack) do
		if settings.id and settings.id == existing.id then entry = existing break end
	end
	if not entry then
		if #stack >= 3  then stack[#stack].close() end
		local Panel = UI:box(window.root, "Notification", 0, 0, 232, 58, nil, nil, "TextButton")
		local Card = UI:box(Panel, "Card", 0, 0, 232, 58, "Section", 9, "CanvasGroup")
		Card.GroupTransparency = 1
		UI.Motion:play(Card,0.2,{GroupTransparency=0})
		Panel.ZIndex, Panel.Position = 20, UDim2.new(1,-216,1,-88)
		UI:outline(Card)
		UI.surfaces:attach(Card,"panels",8)
		UI:box(Card, "Stripe", 0, 10, 3, 38, "PrimaryColor", 2)
		local Title = UI:text(Card, "Title", "", 14, 6, 194, 21, "PrimaryTextColor", false, 13, nil, "Section titles", true)
		local Text = UI:text(Card, "Message", "", 14, 27, 206, 24, "SecondaryTextColor", false, 12, nil, "Controls", true)
		UI:text(Card, "Dismiss", "×", 209, 5, 17, 18, "Muted", true)
		entry = {position=position, root = Panel, title = Title, text = Text, id = settings.id}
		function entry.close()
			if entry.closed then return end
			entry.closed = true
			cancelTimer(entry)
			local index = table.find(stack, entry)
			if index then table.remove(stack,index) end
			Panel.Interactable = false
			local current = Panel.Position
			local duration = UI.Motion:duration(0.18)
			UI.Motion:play(Card,duration,{GroupTransparency=1},Enum.EasingStyle.Sine)
			UI.Motion:play(Panel,duration,{Position=UDim2.new(1,-198,1,current.Y.Offset+5)},Enum.EasingStyle.Sine)
			if duration == 0 then Panel:Destroy()
			else task.delay(duration,function() if Panel.Parent then Panel:Destroy() end end) end
			arrange(window)
		end
		Panel.Activated:Connect(entry.close)
		table.insert(stack, 1, entry)
	end
	entry.position = position
	arrange(window)
	entry.title.Text = window.UI:heading(settings.title or "Notification")
	entry.text.Text = settings.text or settings.message or ""
	cancelTimer(entry)
	entry.timer=task.delay(math.clamp(tonumber(settings.duration) or 2.6,1,30),function()
		entry.timer=nil
		if entry.root.Parent then entry.close() end
	end)
	return entry
end

function Notification.control(window, handle)
	local setting = handle.notification
	if not setting or window.restoring then return end
	local opts = type(setting) == "table" and table.clone(setting) or {}
	if type(setting) == "string" then opts.text = setting end
	local value = handle.value
	local message = "Done"
	if type(value) == "boolean" then message = value and "Enabled" or "Disabled"
	elseif type(value) == "table" then message = #value == 0 and "Selection cleared" or table.concat(value,", ")
	elseif typeof(value) == "Color3" then message = "#" .. value:ToHex():upper()
	elseif value ~= nil then message = tostring(value) end
	opts.id, opts.title, opts.text = handle.id, opts.title or handle.text, opts.text or opts.message or message
	Notification.show(window,opts)
end

return Notification
