-- Click the badge, switch pages and reload a profile. The controller saves a boolean.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleRenderer",
	title = "Custom views",
	settingsTab = false,
})
local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Renderers"})

Section:createControl({
	id = "badge.active", text = "Status", default = false, height = 28,
	render = function(context)
		local badge = context.ui:box(context.root, "Badge", 0, 0, context.ui:span(), 28, "Control", 8, "TextButton")
		local label = context.ui:text(badge, "Status", "", 0, 0, context.ui:span(), 28, "Muted", true)
		context:connect(badge.Activated, function()
			context:set(not context.control:getValue())
		end)
		return {
			paint = function(_, active, silent)
				label.Text = active and "Active" or "Paused"
				context.theme:bind(label, {TextColor3 = active and "PrimaryColor" or "Muted"}, silent and 0 or 0.15)
			end,
		}
	end,
})

-- Replace one view while keeping the standard button's press and callback logic.
Section:createButton({
	text = "Send message",
	renderer = {
		button = function(ui, row, options)
			local button = ui:box(row.root, "Send", 0, 0, ui:span(), row.height, "TabOnColor", 6, "TextButton")
			ui:text(button, "Text", options.text, 0, 0, ui:span(), row.height, "PrimaryColor", true)
			return button
		end,
	},
	callback = function() Library:notify({text = "Message received"}) end,
})

Library:mount()
