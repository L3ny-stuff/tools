-- Custom responsive layout
-- Resize across the breakpoint. Wide windows use unequal columns and narrow windows stack the cards.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

-- Register the name once on this library, before constructing windows or importing designs.
if not Leny.hasLayout("ReadingDesk") then
Leny.registerLayout("ReadingDesk", {
	base = "Horizontal", gap = 14, margin = 16, threshold = 460,
	columns = function(width)
		-- Below the threshold the library stacks automatically. A fraction divides available width.
		return width >= 640 and 0.60 or 0.50
	end,
	place = function(id, side)
		-- Keep the editor on the left when there is room for two columns.
		return id == "editor" and 1 or side
	end,
})
end

local Library = Leny.new({
	name = "LenyExampleLayout", title = "Workspace", settingsTab = false,
	layout = "ReadingDesk", -- Try "Inspector", "Workbench" or "Reader" here.
	saveDesign = true,
})
local Page = Library:createTab({text = "Workspace", icon = "grid"}):createSubTab({text = "Notes"})
local Editor = Page:createSection({text = "Editor", id = "editor"})
Editor:createTextArea({text = "Draft", id = "notes.text", height = 110, placeholder = "Write a note"})
local Details = Page:createSection({text = "Details", id = "meta", position = "Right"})
Details:createInput({text = "Title", id = "notes.title", placeholder = "Untitled"})
Details:createToggle({text = "Pinned", id = "notes.pinned"})
-- A design snapshot remembers the layout name. Register its callbacks again in a fresh library.
Library:createProfiles()
Library:mount()
