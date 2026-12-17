-- Leny's default window and palette. Alternate styles apply to individual controls.
-- Put this LocalScript in StarterPlayerScripts and Leny.rbxmx in ReplicatedStorage,
-- or use the bundled showcase model alone.
local Leny = require(script:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Window = Leny.new({
	name = "LenyShowcase", title = "Studio mix", folderName = "LenyShowcase",
	-- Try layout = "Horizontal" or design = {ComponentSpacing = 4} here.
	watermarkText = "Studio mix", showDockLock = true,
})
local Library = Window:createTab({text = "Library", icon = "grid"})
local Mix = Library:createSubTab({text = "Mixer"})
-- A named style applies to a specific row. Omit it to inherit a generated project default.
local Styles = Library:createSubTab({text = "Control styles"})
local sound = Mix:createSection({text = "Playback"})
-- The gain callback also runs on profile restoration, so the meter needs no second saved value.
local level = sound:createProgress({id = "mix.readout", text = "Readout", default = 65})
local output = sound:createToggle({id = "mix.output", text = "Output", state = true})
local mix = sound:branch(output)
local gain = mix:createSlider({
	id = "mix.gain", text = "Level", min = 0, max = 100, step = 0.5, default = 65, suffix = "%",
	callback = function(value) level:set(value) end,
})
mix:createRangeSlider({id = "mix.loop", text = "Loop range", min = 0, max = 30, step = 0.25, default = {5, 20}, suffix = "s"})
sound:createButtons({
	{text = "Mute", callback = function() gain:set(0) end},
	{text = "Reset", callback = function() gain:set(65) end},
})

local tracks = Mix:createSection({text = "Tracks", position = "Right"})
local project = tracks:createInput({
	id = "mix.title", text = "Project name", default = "Late afternoon", maxLength = 32,
	callback = function(value)
		Window:setWatermark(Window.watermark, value:find("%S") and value or "Studio mix")
	end,
})
tracks:createDataTable({
	id = "mix.track", text = "Tracks", columns = {"Track", "BPM"}, rows = 4,
	placeholder = "Find a track", default = "Ember",
	values = {{"Ember", "88"}, {"Tides", "116"}, {"Daybreak", "98"}, {"Signal", "123"}, {"Cove", "106"}},
})
local views = Mix:createSection({text = "Session", tabs = {"Queue", "Display"}})
views:tab("Queue"):createListBox({
	id = "mix.queue", text = "Queue", placeholder = "Find a playlist", rows = 3,
	values = {"Morning walk", "Focus", "Night drive", "Weekend"}, default = "Focus",
})
local display = views:tab("Display")
display:createDockLock({id = "mix.lock"})
display:createToggle({
	id = "mix.tag", text = "Watermark",
	callback = function(visible) Window:setWatermark(visible, project.value:find("%S") and project.value or "Studio mix") end,
})
display:createParagraph({text = "Drag the watermark to move it. Edit the project name to change its caption."})
local tint = Mix:createSection({text = "Equalizer", position = "Right"})
for _, band in ipairs({"Bass", "Mid", "Treble"}) do
	tint:createSlider({id = "mix." .. band, text = band, min = -6, max = 6, step = 0.5, default = 0, suffix = " dB"})
end

-- Each pair uses the same controller, validation and persistence pathway.
local left = Styles:createSection({text = "Switches and menus"})
left:createToggle({text = "Switch", state = true})
left:createToggle({text = "Checkbox", style = "Checkbox", state = true})
for _, style in ipairs({"Inline", "Stacked"}) do
	left:createDropdown({text = style, style = style, values = {"Stereo", "Mono"}, default = "Stereo"})
end
local right = Styles:createSection({text = "Tracks", position = "Right"})
for _, style in ipairs({"Inline", "Stacked", "Classic", "Meter"}) do
	right:createSlider({text = style, style = style, min = 0, max = 1, step = 0.05, default = 0.65})
end

Window:createProfiles()
Window:mount()
