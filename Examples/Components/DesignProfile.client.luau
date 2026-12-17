-- Rebuild a saved design and restore user values
-- Save a snapshot, change both fields and rebuild. The new window recovers its design and values.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

-- Each new window starts with an empty store. The snapshot carries the design and values.
local store = {read = function() end, write = function() return true end}

local Library = Leny.new({
	name = "LenyExampleProfile", title = "Profile preview", settingsTab = false,
	profileStore = store, saveDesign = true, animation = 3,
	tokens = {SectionRadius = 12, SectionPadding = 16},
})

local snapshot
local rebuilding = false
local Preview = {text = "Preview"}
Preview.build = function(Page)
	local Edit = Page:createSection({id = "edit", text = "Appearance"})
	local Meter = Edit:createProgress({id = "readout", text = "Level", default = 40})
	Edit:createSlider({id = "level", text = "Level", default = 40, suffix = "%",
		callback = function(value) Meter:set(value) end})
	Edit:createToggle({id = "enabled", text = "Show labels", state = true})

	local Actions = Page:createSection({id = "actions", text = "Snapshot", position = "Right"})
	Actions:createButton({id = "capture", text = "Save snapshot", callback = function()
		Library.SaveManager:save("Preview", snapshot ~= nil)
		snapshot = Library.SaveManager:export("Preview")
		Library:notify("Saved. Change the controls, then rebuild.")
	end})
	Actions:createButton({id = "reopen", text = "Rebuild and restore", callback = function()
		if not snapshot then Library:notify("Save a snapshot first.") return end
		if rebuilding then return end
		rebuilding = true
		task.defer(function()
			Library:destroy()
			Library = Leny.new({
				name = "LenyExampleProfile", title = "Profile preview", settingsTab = false,
				profileStore = store, saveDesign = true, designProfile = snapshot,
			})
			Library:createTab({text = "Profile", icon = "grid"}):createSubTab(Preview)
			Library:mount()
			local name = Library.SaveManager:import(snapshot)
			Library.SaveManager:load(name)
			rebuilding = false
		end)
	end})
	Actions:createParagraph({text = "Save a snapshot, edit the level and toggle, then rebuild to recover both."})
end

Library:createTab({text = "Profile", icon = "grid"}):createSubTab(Preview)
Library:mount()
