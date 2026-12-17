-- Type a few lines and commit the note.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleTextArea",
	title = "Multiline text areas",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Multiline text areas"})

local Note = Section:createTextArea({
	id = "notes.draft", text = "Project notes", height = 125,
	maxLength = 1000, placeholder = "Write a note…",
	callback = function(value)
		print("Note characters", utf8.len(value))
	end,
})
Section:createButton({
	text = "Clear notes", important = true, confirmText = "Clear this draft?",
	callback = function() Note:set("") end,
})

Library:mount()
