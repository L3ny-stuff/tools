-- This starter is a personal project board. All edits stay local until a profile is saved.
local UI = require(script:FindFirstChild("__NAME__") or game:GetService("ReplicatedStorage"):WaitForChild("__NAME__"))
-- A project can supply defaults per family. Omit type on ordinary rows to inherit them.
local rgb = Color3.fromRGB
local Window = UI.new({
	name = "__NAME__", title = "__NAME__   /   Project board", folderName = "__NAME__",
	dock = "Top", sizeX = 760, sizeY = 470, font = "Builder Sans", fontStyle = "Regular",
	settingsTab = true,
	theme = {
		Window = rgb(242, 244, 238), Sidebar = rgb(229, 235, 226), Section = rgb(255, 255, 251),
		Control = rgb(232, 239, 232), PrimaryColor = rgb(14, 115, 93), TabOnColor = rgb(194, 224, 208),
		PrimaryTextColor = rgb(24, 50, 42), SecondaryTextColor = rgb(54, 78, 68), Muted = rgb(89, 111, 100),
		Line = rgb(194, 208, 195), Divider = rgb(209, 220, 207), Inactive = rgb(140, 161, 150),
		Handle = rgb(133, 209, 175),
		WindowTransparency = 0, SectionTransparency = 0, ShadowTransparency = 0.84,
		Done = rgb(25, 132, 96),
	},
})
Window:setLabelFont("Section titles", {size = 15, fontStyle = "Bold"})
local Board = Window:createTab({text = "Board", icon = "eye"})
local Today = Board:createSubTab({text = "Today"})
local Journal = Board:createSubTab({text = "Journal"})

local Tasks = Today:createSection({text = "Review checklist"})
local Status = Tasks:createLabel({text = "0 of 3 complete"})
Tasks:createDivider({id = "board.rule"})
local checks = {}
local function update()
	local count = 0
	for _, check in ipairs(checks) do
		if check:getState() then count += 1 end
	end
	Status:set(count .. " of " .. #checks .. " complete")
end
local function taskRow(id, text)
	table.insert(checks, Tasks:createToggle({
		id = id, text = text, theme = {PrimaryColor = "Done"}, callback = update,
	}))
end
taskRow("board.layout", "Review the layout")
taskRow("board.input", "Try keyboard and touch")
taskRow("board.restore", "Reload a saved profile")
Tasks:createButton({
	text = "Clear completed tasks", important = true,
	confirmText = "Clear the check marks on this board?",
	callback = function()
		for _, check in ipairs(checks) do check:set(false, true) end
		update()
	end,
})

local Plan = Today:createSection({text = "Next session", position = "Right"})
Plan:createDropdown({id = "board.focus", text = "Focus", values = {"Design", "Testing", "Release"}, default = "Design"})
Plan:createRangeSlider({id = "board.time", text = "Time budget", min = 5, max = 90, default = {20, 45}, suffix = " min"})
Plan:createTextArea({id = "board.next", text = "Next step", height = 74, placeholder = "What needs attention?"})

local Log = Journal:createSection({text = "Project notes"})
Log:createTextArea({id = "board.notes", text = "Decisions", height = 150, placeholder = "Record a decision and the reason for it."})
local Help = Journal:createSection({text = "Save your work", position = "Right"})
Help:createParagraph({text = "Use the Profiles tab to save your checklist, time budget and notes together."})
Help:createButton({text = "Open profiles", callback = function() Window:selectTab(2) end})
Window:createProfiles()
Window:mount()
