-- Page transitions affect the incoming content only. The rail and window stay still.
local PageMotion = {}
PageMotion.styles = {"Vertical", "Horizontal", "Fade", "Zoom", "Spring", "Instant", "Adaptive", "Lift", "Glide"}
local offset = UDim2.fromOffset

function PageMotion.attach(window, options)
	window.pageAnimation = table.find(PageMotion.styles, options.pageAnimation) and options.pageAnimation or "Adaptive"
	function window:setPageAnimation(name)
		assert(table.find(PageMotion.styles, name), "Unknown page animation")
		if self.pageAnimation ~= name then self.SaveManager:changed() end
		self.pageAnimation = name
		if name=="Instant" then self.UI.Motion:stopTabReveals() end
		self:syncPickers("pageAnimation", name)
		PageMotion.stop(self)
	end
end

-- A fast second click must not leave a half-scaled or masked page behind.
function PageMotion.stop(window)
	local running = window.pageMotion
	if not running then return end
	window.pageMotion = nil
	for _, tween in ipairs(running.tweens) do tween:Cancel() end
	running.root.Position = running.target
	if running.effect then running.effect:Destroy() end
end

function PageMotion.show(window, root, target, direction)
	PageMotion.stop(window)
	local style, motion = window.pageAnimation, window.UI.Motion
	root.Position = target
	if style == "Instant" or motion:duration(1) == 0 then return end
	-- Read the previous page before Navigation updates the breadcrumb.
	local active=window.searchData and window.searchData[window.activeIndex]
	local nested=window.headerPage and active and window.headerPage.tab==active.name
	if style=="Adaptive" then
		local across=if nested then (window.pageTabs or window.horizontal) else window.horizontal
		style=across and "Glide" or "Lift"
	end
	local running = {root = root, target = target, tweens = {},style=style,direction=direction}
	window.pageMotion = running
	local function play(object, length, goal, easing)
		table.insert(running.tweens, motion:play(object, length, goal, easing))
	end
	local x, y = target.X.Offset, target.Y.Offset
	if style=="Glide" then
		local travel=math.clamp(window.content.Size.X.Offset*.046,13,38)
		root.Position=offset(x+direction*travel,y)
		play(root,.245,{Position=target},Enum.EasingStyle.Quint)
	elseif style=="Lift" then
		local scale=window.UI:make("UIScale",root,{Scale=.984,Name="PageLift"})
		running.effect=scale
		root.Position=offset(x+window.content.Size.X.Offset*.008,y+direction*16)
		play(root,.26,{Position=target},Enum.EasingStyle.Quart)
		play(scale,.26,{Scale=1},Enum.EasingStyle.Quart)
	elseif style == "Fade" then
		-- Reveal the page without overwriting transparency on individual controls.
		local mask = window.UI:box(root, "PageFade", 0, 0, window.UI:span(), 0, "Window")
		mask.ZIndex, mask.Size = 8, UDim2.fromScale(1, 1)
		running.effect = mask
		play(mask, 0.22, {BackgroundTransparency = 1}, Enum.EasingStyle.Sine)
	elseif style == "Zoom" then
		local scale = window.UI:make("UIScale", root, {Scale = 0.94, Name = "PageZoom"})
		running.effect = scale
		root.Position = offset(x + window.content.Size.X.Offset * 0.03, y + window.content.Size.Y.Offset * 0.03)
		play(scale, 0.24, {Scale = 1})
		play(root, 0.24, {Position = target})
	elseif style == "Horizontal" then
		root.Position = offset(x + direction * 32, y)
		play(root, 0.24, {Position = target})
	elseif style == "Spring" then
		root.Position = offset(x, y + direction * 26)
		play(root, 0.36, {Position = target}, Enum.EasingStyle.Back)
	else
		root.Position = offset(x, y + direction * 14)
		play(root, 0.26, {Position = target})
	end
	task.delay(0.39*(motion.speedFactor or 1), function()
		if window.pageMotion == running and root.Parent then PageMotion.stop(window) end
	end)
end

return PageMotion
