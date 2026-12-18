-- Move the entire UI, including a detached dock. Screen notifications stay in the viewport.
local Visibility = {}
local Popup = require(script.Parent.Popup)
local Keybind = require(script.Parent.Keybind)
local Notification = require(script.Parent.Notification)
Visibility.styles = {"Slide down", "Slide up", "Slide left", "Slide right", "Fade", "Zoom", "Instant"}
local offsets = {
	["Slide down"] = UDim2.fromScale(0, 1.05),
	["Slide up"] = UDim2.fromScale(0, -1.05),
	["Slide left"] = UDim2.fromScale(-1.05, 0),
	["Slide right"] = UDim2.fromScale(1.05, 0),
}

function Visibility.attach(window, options)
	local UI, root, screen = window.UI, window.root, window.viewport
	local active
	local input = game:GetService("UserInputService")
	local restore = UI:text(screen, "ShowWindow", "Show UI", 12, 10, 98, 40, "PrimaryTextColor", true, 14, "TextButton")
	restore.Visible, restore.ZIndex, restore.BackgroundTransparency = false, 40, 0
	UI:make("UICorner", restore, {CornerRadius = UDim.new(0, 10)})
	window.Theme:bind(restore, {BackgroundColor3 = "TabOnColor"})
	restore.Activated:Connect(function() window:setVisible(true) end)
	window.hideAnimation = options.hideAnimation or "Zoom"

	local function needsRestoreButton()
		return window.narrow or window.short or input.PreferredInput == Enum.PreferredInput.Touch
	end

	function window:getShowHint()
		if needsRestoreButton() then
			return "Tap Show UI to reopen the window."
		end
		return "Press Right Shift to show the UI."
	end

	function window:setHideAnimation(style)
		assert(table.find(Visibility.styles, style), "Unknown visibility animation")
		if self.hideAnimation ~= style then self.SaveManager:changed() end
		self.hideAnimation = style
		self:syncPickers("hideAnimation", style)
	end

	-- Keep the render texture static during zoom. A nested frame handles the
	-- transform. Leave room for shadows and the full travel toward screen center.
	local function canvas(style, showing)
		local size = screen.AbsoluteSize
		local origin = root.Position
		local x, y = origin.X.Offset, origin.Y.Offset
		local margin = math.ceil(64 * window.scale.Scale)
		local dx = margin + math.ceil(size.X * .04)
		local dy = margin + math.ceil(size.Y * .04)
		local left, top = math.max(0,x-dx), math.max(0,y-dy)
		local right = math.min(size.X, x + root.AbsoluteSize.X + dx)
		local bottom = math.min(size.Y, y + root.AbsoluteSize.Y + dy)
		local full = window.dock == "Outside" or right<=left or bottom<=top
		if not full and window.dockCards then
			for _,card in pairs(window.dockCards) do
				if card.floatPane and card.floatPane.Visible then full = true break end
			end
		end
		if full then left, top, right, bottom = 0, 0, size.X, size.Y end
		local layer = UI:box(screen,"Transition",left,top,right-left,bottom-top,nil,nil,"CanvasGroup")
		layer.ZIndex = root.ZIndex
		layer.GroupTransparency = showing and 1 or 0
		local host = UI:box(layer,"Content",-left,-top,size.X,size.Y)
		local zoom
		if style == "Zoom" then
			host.AnchorPoint = Vector2.new(.5,.5)
			host.Position = UDim2.fromOffset(size.X*.5-left,size.Y*.5-top)
			zoom = UI:make("UIScale",host,{Scale=showing and .92 or 1})
		end
		root.Parent = host
		return layer, zoom
	end

	-- Only one transition owns the window. A reversal continues from the
	-- current position and opacity without leaving a delayed cleanup behind.
	local function cancel()
		local t = active
		if not t then return end
		active = nil
		if t.completed then t.completed:Disconnect() end
		if t.tween then t.tween:Cancel() end
		if t.scaleTween then t.scaleTween:Cancel() end
		return t
	end
	window.cancelVisibility = cancel
	local function settle(t, visible)
		if window.destroyed or not root.Parent then return end
		root.Visible = visible
		if t then
			if t.layer then
				root.Parent = screen
				t.layer:Destroy()
			else
				root.Position = t.origin
			end
		end
		root.Interactable = visible
	end
	window.finishVisibility = function()
		if active then settle(cancel(), not window.hidden) end
	end

	function window:setVisible(visible)
		visible = visible == true
		if self.destroyed or visible == (not self.hidden) then return end
		self.closeSearch()
		Popup.close(self,1,true)
		self:stopCapture()
		self:stopDrag()
		self.stopFollowing()
		Keybind.releaseAll(self)
		if self.destroyed then return end
		self.hidden = not visible
		restore.Visible = self.hidden and needsRestoreButton()
		self.keysPanel.Visible = self.showKeybinds and visible
		if self.watermarkFrame then self.watermarkFrame.Visible = self.watermark and visible end
		Notification.arrange(self)

		local style = self.hideAnimation
		local duration = style == "Instant" and 0 or UI.Motion:duration(visible and .25 or .19)
		local t = cancel()
		if duration == 0 then settle(t,visible) return end
		if t and t.style ~= style then
			settle(t,not visible)
			t = nil
		end
		if not t then
			t = {style=style, origin=root.Position}
			if offsets[style] then
				-- Scale components move in viewport units. Preserve the user's
				-- pixel offsets and avoid reparenting the window for all slides.
				if visible then root.Position = t.origin + offsets[style] end
			else
				t.layer, t.zoom = canvas(style,visible)
			end
		end
		active = t
		root.Visible, root.Interactable = true, false
		if t.layer then
			t.tween = UI.Motion:play(t.layer,duration,{GroupTransparency=visible and 0 or 1},Enum.EasingStyle.Sine)
			if t.zoom then t.scaleTween = UI.Motion:play(t.zoom,duration,{Scale=visible and 1 or .92}) end
		else
			t.tween = UI.Motion:play(root,duration,{Position=visible and t.origin or t.origin+offsets[style]})
		end
		local tween = t.tween
		if not tween then window.finishVisibility() return end
		t.completed = tween.Completed:Once(function()
			if active ~= t or t.tween ~= tween then return end
			active = nil
			settle(t,visible)
		end)
	end
end

return Visibility
