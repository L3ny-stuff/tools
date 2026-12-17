-- Paragraphs
-- Expand the popup text and resize the window. The next row should remain below the wrapped paragraph.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleParagraph",
	title = "Paragraphs",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Paragraphs"})

local Help = Section:createParagraph({
	text = "Write a project note below. Save a profile to reopen it later with the same settings.",
})

-- A popup can grow and shrink while it is open. Its paragraph is display
-- text, so the button does not add a value to saved profiles.
local Details
local expanded = false
Details = Section:createDisclosure({
	text = "Profile help",
	rows = {
		{kind = "Paragraph", id = "help", text = "Profiles remember your settings."},
		{kind = "Action", text = "Toggle details", callback = function()
			expanded = not expanded
			Details:getAddon("help"):set(expanded
				and "Save your current settings in Profiles. Choose Load to restore them, or use the menu beside a profile to load it on startup."
				or "Profiles remember your settings.")
		end},
	},
})

Library:mount()
