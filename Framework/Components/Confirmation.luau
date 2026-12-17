-- This layer belongs to one window. Only direct user actions pass through it.
local Confirmation = {}
local GuiService = game:GetService("GuiService")

function Confirmation.request(window, control, options, target, run)
	if window.dismissConfirmation then return end
	if not control.important then return run() end
	window:stopDrag()
	local UI, root = window.UI, window.root
	local title = options.confirmTitle or (options.text .. "?")
	local message = options.confirmText or "Do you want to continue?"
	local verb = options.confirmLabel or "Confirm"
	if target ~= nil then
		local action = target and "Turn on" or "Turn off"
		title = options.confirmTitle or (action .. " " .. options.text .. "?")
		verb = options.confirmLabel or action
	end

	-- Disable the existing controls, including menu layers behind the prompt.
	local disabled = {}
	local previous = GuiService.SelectedObject
	local wasVisible = window.keysPanel.Visible
	window.keysPanel.Visible = false
	for _, object in ipairs(root:GetChildren()) do
		if object:IsA("GuiObject") and object.Interactable then
			object.Interactable = false
			table.insert(disabled, object)
		end
	end
	local Veil = UI:box(root, "Confirmation", 0, 0, UI:span(), 0, "Shadow", 12, "TextButton")
	Veil.Size, Veil.ZIndex = UDim2.fromScale(1, 1), 60
	Veil.Selectable = false
	Veil.BackgroundTransparency = 1
	local Panel = UI:box(Veil, "Dialog", 0, 0, 328, 164, "Section", 12, "TextButton")
	Panel.AnchorPoint = Vector2.new(0.5, 0.5)
	Panel.Position, Panel.Selectable = UDim2.fromScale(0.5, 0.5), false
	UI:outline(Panel)
	UI.surfaces:attach(Panel,"popups",12)
	UI:box(Panel, "Accent", 18, 15, 28, 3, "PrimaryColor", 2)
	local Title = UI:text(Panel, "Title", title, 18, 25, 292, 33, "PrimaryTextColor", false, 15, nil, "Section titles", true)
	local Body = UI:text(Panel, "Message", message, 18, 59, 292, 47, "SecondaryTextColor", false, 12, nil, "Controls", true)
	Title.TextWrapped, Body.TextWrapped = true, true
	local Cancel = UI:text(Panel, "Cancel", "Cancel", 18, 116, 141, 32, "SecondaryTextColor", true, 12, "TextButton")
	local Confirm = UI:text(Panel, "Confirm", verb, 169, 116, 141, 32, "PrimaryTextColor", true, 12, "TextButton")
	for _, button in ipairs({Cancel, Confirm}) do
		UI:make("UICorner", button, {CornerRadius = UDim.new(0, 6)})
		UI:hover(button, button)
		button.BackgroundTransparency = 0
	end
	window.Theme:bind(Cancel, {BackgroundColor3 = "Control"})
	window.Theme:bind(Confirm, {BackgroundColor3 = "TabOnColor"})
	UI:outline(Confirm, "PrimaryColor").Transparency = 0.4
	Cancel.NextSelectionRight, Confirm.NextSelectionLeft = Confirm, Cancel
	if previous then GuiService.SelectedObject = Cancel end
	local Scale = UI:make("UIScale", Panel, {Scale = 0.94})
	UI.Motion:play(Veil, 0.15, {BackgroundTransparency = 0.38})
	UI.Motion:play(Scale, 0.19, {Scale = 1}, Enum.EasingStyle.Quart)

	local settled = false
	local function finish(accepted)
		if settled then return end
		settled = true
		window.dismissConfirmation = nil
		for _, object in ipairs(disabled) do
			if object.Parent then object.Interactable = true end
		end
		window.keysPanel.Visible = wasVisible
		Veil:Destroy()
		if previous and previous.Parent then GuiService.SelectedObject = previous end
		if accepted and control.root.Parent then run() end
	end
	window.dismissConfirmation = function() finish(false) end
	Cancel.Activated:Connect(window.dismissConfirmation)
	Veil.Activated:Connect(window.dismissConfirmation)
	Confirm.Activated:Connect(function() finish(true) end)
end

return Confirmation
