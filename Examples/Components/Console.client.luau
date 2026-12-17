-- Interactive console. Drag a curve point, choose a finish, then save with the folder icon.
-- This standalone window uses the focused console layout and a session store.
local Leny = require(script:FindFirstChild("Leny")
	or script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local styles = {}
for family, n in pairs({Slider = 8, Section = 9, Switch = 1, Dropdown = 7, Button = 3, ColorPicker = 1}) do
	if Leny.types[family][n] and not Leny.defaultTypes[family] then styles[family] = n end
end

local Library = Leny.new({
	types = styles,
	name = "LenyConsole",
	title = "Studio",
	layout = "Console",
	styleMode = "Console",
	pageAnimation = "Horizontal",
	header = {order = 2, format = "Page only"},
	pickerOrder = "Code first",
	uiScale = 120,
	sizeX = 1010,
	sizeY = 674,
	tabSizeX = 153,
	brand = "L E N Y",
	account = game.Players.LocalPlayer.DisplayName,
	subtitle = "Studio",
	settingsTab = true,
	appearanceSettings = true,
	quickProfiles = true,
	searchShortcut = true,
	liveWatermark = true,
	watermark = true,
	watermarkText = "Studio",
	showKeybinds = false,
	profileStore = {read = function() end, write = function() return true end},
	design = {SectionPadding = 14, RowHeight = 38, WindowRadius = 14, TrackHeight = 4, ThumbSize = 12},
})

Library:bindKey({
	id = "lab.hud",
	text = "Watermark",
	group = "HUD",
	default = "H",
	callback = function()
		Library:setWatermark(not Library.watermark)
	end,
})

Library:bindKey({
	id = "lab.status",
	text = "Activity",
	group = "HUD",
	default = "J",
	callback = function()
		Library.statusPanel:setVisible(not Library.panelVisible)
	end,
})

Library:bindKey({
	id = "lab.profiles",
	text = "Configurations",
	group = "Window",
	default = "U",
	callback = function()
		Library:openProfiles()
	end,
})

-- The pages build on first visit. Register shared shortcuts before opening them.
local Tools = Library:createTab({text = "Interactive", icon = "cube"})

Tools:createSubTab({text = "Controls", group = "Studio", icon = "camera", build = function(page)
	local editor = page:createSection({text = "Response"})
	local details = page:createSection({text = "Sampling", position = "Right"})
	local focus = details:createIconStrip({text = "View", id = "lab.view", items = {
		{id = "grid", text = "All"}, {id = "camera", text = "Camera"}, {id = "video", text = "Video"},
		{id = "eye", text = "Display"}, {id = "cube", text = "Model"}, {id = "sun", text = "Lighting"},
	}})
	local curve = editor:createCurve({text = "Response curve", id = "lab.curve", min = -2, max = 20, step = .1, suffix = "°",
		labels = {"0", "500 ms", "1 s", "1.5 s"}, default = {20, 14, 10, 2, -1, 1.6}})
	editor:createSegments({text = "Preset", id = "lab.preset", items = {"Smooth", "Linear", "Fast"}, save = false,
		callback = function(v)
			local values = {Smooth = {20, 14, 10, 2, -1, 1.6}, Linear = {20, 16, 12, 8, 4, 0}, Fast = {20, 8, 3, 1, 0, 0}}
			curve:set(values[v])
		end})
	details:createButton({text = "Sample midpoint", callback = function()
		Library:notify({title = focus.value, text = string.format("Midpoint   %.2f°", curve:sample(.5))})
	end})
	details:createParagraph({text = "Drag a point or choose a curve preset. Sample the halfway value to compare the response."})
end})

Tools:createSubTab({text = "Inventory", group = "Studio", icon = "brush", build = function(page)
	local shelf = page:createSection({text = "Materials"})
	local display = page:createSection({text = "Preview", position = "Right"})
	local swatch = display:createPicker({text = "Swatch", id = "lab.swatch", save = false})
	local label = display:createLabel({text = "Glacier"})
	local finishes, tones = {}, {}
	for i, entry in ipairs({{"Glacier", "98E9FF"}, {"Amethyst", "B49AFF"}, {"Mint", "51D7AC"}, {"Ocean", "468EF3"},
		{"Iris", "796EE0"}, {"Slate", "8698AF"}, {"Copper", "E68E5D"}, {"Rose", "FF78AF"}, {"Gold", "F9D789"},
		{"Clay", "D98971"}, {"Coral", "FF705C"}, {"Honey", "F9C562"}}) do
		local tint = Color3.fromHex(entry[2])
		tones[entry[1]] = tint
		table.insert(finishes, {id = entry[1], color = tint, group = i <= 6 and "Cool" or "Warm"})
	end
	local grid = shelf:createItemGrid({text = "Finish", id = "lab.finish", items = finishes, callback = function(id)
		swatch:set(tones[id], 0, true)
		label:set(id.."   #"..tones[id]:ToHex())
	end})
	swatch:set(tones[grid.value], 0, true)
	label:set(grid.value.."   #"..tones[grid.value]:ToHex())
	display:createButton({
		text = "Reset selection",
		callback = function()
			grid:set("Glacier")
			grid:filter("")
		end,
	})
end})

Tools:createSubTab({text = "Leaderboard", group = "Data", icon = "cup", build = function(page)
	local bars = {}
	for i = 1, 12 do bars[i] = {id = "Round "..i, value = 15+(i*string.byte("Nova"))%100} end
	local performance = page:createSection({text = "Performance", position = "Right"})
	local chart = performance:createBarChart({text = "Score", id = "lab.round", items = bars})

	local players = page:createSection({text = "Players"})
	local scores = players:createDataTable({
		text = "Scores",
		id = "lab.player",
		default = "Nova",
		columns = {"Player", "Score", "Ping"},
		values = {
			{"Nova", "1750", "34"},
			{"Rin", "1700", "28"},
			{"Ivy", "1610", "26"},
			{"Ash", "1530", "49"},
			{"Kit", "1450", "31"},
			{"Kai", "1320", "41"},
		},
		rows = 6,
		callback = function(id)
			if id == "" then return end
			local values = {}
			for i = 1, 12 do
				values[i] = 15 + (i * string.byte(id)) % 100
			end
			chart:setValues(values)
		end,
	})
end})

Tools:createSubTab({text = "Shortcuts", group = "Preferences", icon = "keys", build = function(page)
	local bindings = page:createSection({text = "Bindings"})
	bindings:createBindTable({text = "Find a shortcut", id = "lab.binds"})
	local quick = page:createSection({text = "Quick access", position = "Right"})
	quick:createButton({
		text = "Configurations",
		callback = function()
			Library:openProfiles()
		end,
	})
	quick:createParagraph({text = "Select a key to rebind it. Escape cancels. Press Delete to clear the key. Use Ctrl+F to search this page."})
	quick:createButton({
		text = "Show or hide status",
		callback = function()
			Library.statusPanel:setVisible(not Library.panelVisible)
		end,
	})
	quick:createButton({
		text = "Show or hide live watermark",
		callback = function()
			Library:setWatermark(not Library.watermark)
		end,
	})
end})
Library:createStatusPanel({
	text = "Activity",
	items = {"Preview ready", "Profiles available"},
	visible = false,
})

local Profiles = Library:createProfiles({text = "Profiles"})
Library:mount()
-- Seed only a new store. A returning user may already have an active profile.
if not Profiles.storageError and #Profiles:list() == 0 then Profiles:save("Studio") end
