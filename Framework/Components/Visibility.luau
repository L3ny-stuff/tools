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
	local layer, zoom, current, revision = nil, nil, nil, 0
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

	function window:setVisible(visible)
		visible = visible == true
		if visible == (not self.hidden) then return end
		revision += 1
		local token = revision
		self.closeSearch()
		Popup.close(self,1,true)
		self:stopCapture()
		self:stopDrag()
		self.stopFollowing()
		Keybind.releaseAll(self)
		self.hidden = not visible
		restore.Visible = self.hidden and needsRestoreButton()
		self.keysPanel.Visible = self.showKeybinds and visible
		if self.watermarkFrame then self.watermarkFrame.Visible = self.watermark and visible end
		Notification.arrange(self)

		local style = self.hideAnimation
		local duration = style == "Instant" and 0 or UI.Motion:duration(visible and 0.25 or 0.19)
		local function finish()
			if revision ~= token or not root.Parent then return end
			root.Visible, root.Interactable = visible, visible
			if layer then
				root.Parent = screen
				layer:Destroy()
				layer, zoom = nil, nil
			end
		end
		if duration == 0 then finish() return end
		-- Reuse the layer for rapid reversals. A completed transition releases its canvas.
		if not layer then
			current = style
			local fade = not offsets[current]
			layer = UI:box(screen,"Transition",0,0,0,0,nil,nil,fade and "CanvasGroup" or "Frame")
			layer.Size, layer.ZIndex = UDim2.fromScale(1,1), root.ZIndex
			if fade then
				layer.GroupTransparency = visible and 1 or 0
				if current == "Zoom" then
					layer.AnchorPoint = Vector2.new(0.5,0.5)
					layer.Position = UDim2.fromScale(0.5,0.5)
					zoom = UI:make("UIScale",layer,{Scale=visible and 0.92 or 1})
				end
			elseif visible then
				layer.Position = offsets[current]
			end
			root.Parent = layer
		end
		root.Visible, root.Interactable = true, false
		if offsets[current] then
			UI.Motion:play(layer,duration,{Position=visible and UDim2.fromOffset(0,0) or offsets[current]})
		else
			UI.Motion:play(layer,duration,{GroupTransparency=visible and 0 or 1},Enum.EasingStyle.Sine)
			if zoom then UI.Motion:play(zoom,duration,{Scale=visible and 1 or 0.92}) end
		end
		task.delay(duration*(UI.Motion.speedFactor or 1),finish)
	end
end

return Visibility
