-- Run on the client with a factory that mounts a fresh disposable sample.
-- The factory must use the supplied memory store and return the mounted window.
local Http = game:GetService("HttpService")
local function same(a, b)
	if type(a) ~= type(b) then return false end
	if type(a) == "number" then return math.abs(a - b) < 1e-5 end
	if type(a) ~= "table" then return a == b end
	for key, value in pairs(a) do if not same(value, b[key]) then return false end end
	for key in pairs(b) do if a[key] == nil then return false end end
	return true
end

local function visit(window, onPreview)
	local count = 0
	for index in ipairs(window.searchData) do
		window:selectTab(index)
		local pages = {}
		for _, row in ipairs(window.tabRows) do
			if row.select then table.insert(pages, row.select) end
		end
		for _, selectPage in ipairs(pages) do
			selectPage()
			if window.active.rebuildPreview then
				if onPreview then
					for _, column in ipairs(window.active.columns) do
						for _, section in ipairs(column) do
							for _, row in ipairs(section.rows) do onPreview(row.id, row) end
						end
					end
				end
				task.wait()
			end
			count += 1
		end
		if #pages == 0 then count += 1 end
	end
	window:selectTab(1)
	task.wait()
	return count
end

local alternatives = {"Daylight","Side","Low","Review","Option 2","Hilltop","Amber","Rin","Night","Medium","Grid","Edges","Outline","Team","Two","Tides","Morning walk","Mono","Headphones"}
-- Candidate strings come from the shipped samples. Validate before choosing a replacement.
local function edit(row)
	local v, k = row.value, row.kind
	if type(v) == "boolean" then
		row:set(not v, true)
	elseif k == "Slider" then
		row:set(v > 0 and 0 or 80, true)
		if row.value == v then row:set(37, true) end
	elseif k == "RangeSlider" then
		row:set({10, 67}, true)
	elseif k == "ColorPicker" and row.getTransparency then
		row:set(Color3.fromHex("7755DD"), .26, true)
	elseif k == "Input" or k == "TextArea" then
		row:set("Studio check", true)
	elseif k == "Graph" then
		row:setEasing(1,row:getPoints()[1].style=="Linear" and "Sine" or "Linear",true)
	elseif k == "LineChart" then
		row:set(v>.5 and .25 or .75,true)
	elseif k == "Curve" then
		local points = table.clone(v)
		points[1], points[#v] = v[#v], v[1]
		row:set(points, true)
	elseif row.items and #row.items > 1 then
		row:set(row.items[v == row.items[1].id and 2 or 1].id, true)
	elseif k == "Dropdown" and type(v) == "table" then
		if #v > 0 then row:set({}, true) end
	elseif k == "Dropdown" or k == "DataTable" or k == "ListBox" then
		for _, choice in ipairs(alternatives) do
			if v ~= choice and pcall(row.validateSelection, choice) then
				row:set(choice, true)
				break
			end
		end
	end
	if row.setPaged and row.pageCount > 1 then row:setPaged(not row.paged) end
	if k == "DataTable" and row.sortBy then row:sortBy(2, true) end
	return not same(v, row.value)
end

local function check(window, saved, stage, navigated)
	local current = window.SaveManager:getSavedData(saved.name)
	for _, field in ipairs({"values","popup","theme","layout"}) do
		for key, expected in pairs(saved[field] or {}) do
			local actual = current[field][key]
			-- A tour deliberately scrolls the sidebar to each page. Verify scroll on a
			-- separate restore at the saved scale. Selections must match throughout.
			if navigated and field == "layout" and key == "navigation" then
				assert(expected.page == actual.page and same(expected.items, actual.items)
					and same(expected.folded, actual.folded), "Page selection changed")
				continue
			end
			if not same(expected, actual) then
				error(stage .. " " .. field .. "." .. key .. " expected " .. Http:JSONEncode(expected):sub(1,180) ..
					" got " .. Http:JSONEncode(actual):sub(1,180))
			end
		end
	end
end

-- Exercise the shipped main example through its actual buttons and profile store.
-- The sample sweep supplies a private adapter and a fresh window on each mount.
local function mainWorkspace(window, manager)
	local flags, cards = window.Flags, window.dockCards
	assert(cards["Components/General/Controls"].grip.Visible, "General must allow dragging")
	flags["demo.arrange"]:press()
	local playback, mix = cards["layout.playback"], cards["layout.mix"]
	local timing = cards["layout.timing"]
	assert(playback and mix and timing, "Section layout shortcut")
	mix:dock("Left", 2)
	assert(playback.dockOrder == 3, "Same-column reorder")
	flags["layout.selection"]:set("Playback")
	flags["layout.moves"]:press(2)
	assert(playback.dockSide == 2, "Move right")
	flags["layout.float"]:press(1)
	assert(playback.floating and playback.floatPane.Visible, "Float")
	flags["layout.float"]:press(2)
	assert(not playback.floating and playback.dockSide == 1, "Return to declaration")
	playback:dock("Right", 2)
	timing:float(.32, .61)
	flags["layout.speed"]:set(135)
	flags["layout.range"]:set({15, 75})
	flags["demo.curves"]:press()
	local graph, chart = flags["lab.points"], flags["lab.history"]
	graph:setPoint(2, .5, .64)
	graph:setEasing(1, "Cubic")
	flags["lab.chartActions"]:press(1)
	assert(math.abs(chart:sample(.5)[2] - .64) < .0001, "Plot curve")
	flags["lab.chartActions"]:press(2)
	assert(chart:sample(1)[1] == 0, "Append sample")
	chart:set(.375)

	local motion = {}
	for _, entry in ipairs(window.tabRows) do
		if entry.select and entry.name:match("^%d   ") then table.insert(motion, entry.name) end
	end
	assert(#motion >= 3, "Missing motion pages")
	window:visitSearchResult(2, motion[1])
	local section = window.active.columns[1][1]
	local id = section.id
	section:dock("Right", 1)
	window:visitSearchResult(2, motion[2])
	window:visitSearchResult(2, motion[3])
	assert(not cards[id], "Motion page was not retired")
	window:selectTab(1)
	flags["layout.locks"]:press(1)
	assert(window.sectionsLocked and not mix.grip.Visible, "Lock layout")
	local saved = manager:save("Workspace")
	assert(saved.layout.sectionDock[id].side == 2, "Unloaded card lost its position")
	assert(not saved.layout.sectionDock["Components/General/Controls"], "Unchanged position recorded")
	local data = Http:JSONDecode(manager:export("Workspace"))
	data.name = "Workspace copy"
	assert(manager:import(Http:JSONEncode(data)) == data.name, "Import layout")
	manager:setAutoload(data.name)
	return id, motion[1]
end

local function verifyWorkspace(window, id, page)
	local flags, cards = window.Flags, window.dockCards
	assert(window.SaveManager.active == "Workspace copy", "Workspace autoload")
	flags["demo.arrange"]:press()
	local playback, timing = cards["layout.playback"], cards["layout.timing"]
	assert(window.sectionsLocked and not playback.grip.Visible, "Restore lock")
	assert(playback.dockSide == 2 and playback.dockOrder == 2 and cards["layout.mix"].dockOrder == 2, "Restore columns")
	assert(timing.floating and (timing.floating - Vector2.new(.32,.61)).Magnitude < .001, "Restore floating position")
	assert(flags["layout.speed"].value == 135 and same(flags["layout.range"].value, {15, 75}), "Restore card values")
	flags["demo.curves"]:press()
	local graph, chart = flags["lab.points"], flags["lab.history"]
	local points = graph:getPoints()
	assert(points[1].style == "Cubic" and points[2].x == .5 and points[2].y == .64, "Restore graph")
	assert(chart.value == .375 and chart:sample(1)[1] == 1 and not graph:undo(), "Cursor and temporary data")
	window:visitSearchResult(2, page)
	assert(cards[id].dockSide == 2 and cards[id].dockOrder == 1, "Restore retired motion card")
	flags["demo.arrange"]:press()
	flags["layout.locks"]:press(2)
	flags["layout.locks"]:press(3)
	assert(playback.grip.Visible and not timing.floating and playback.dockSide == 1, "Unlock and reset")
	assert(not window.SaveManager:save("Defaults").layout.sectionDock, "Reset left stale positions")
end

return function(factory)
	local bytes, window
	local adapter = {
		label = "Example test",
		read = function() return bytes end,
		write = function(value) bytes = value return true end,
	}
	local function mount()
		window = factory(adapter)
		assert(window.SaveManager.store == adapter, "Disposable store required")
		window.screenGui.Enabled = false
		return window.SaveManager
	end
	local function close()
		local gui = window.screenGui
		window:destroy()
		assert(not gui.Parent, "Window leaked")
		window = nil
	end
	local function run()
		local manager = mount()
		local result = {pages = visit(window), edited = 0, temporary = 0, values = 0, pending = 0}
		local initial = manager:save("Initial")
		local seen = {}
		local function exercise(id, row)
			if seen[id] then return end
			seen[id] = true
			if not row.save then
				assert(initial.values[id] == nil and initial.popup[id] == nil, "Transient flag " .. id)
				result.temporary += 1
			elseif not row.themeKey and row.set and edit(row) then
				result.edited += 1
			end
		end
		if window.previewPages then visit(window,exercise) end
		for id,row in pairs(window.Flags) do exercise(id,row) end
		for id in pairs(initial.layout.keybinds or {}) do
			local bind = window.Flags[id]
			if bind and bind.setMode and id ~= "ui.preset" then
				bind:setMode(bind.mode == "Hold" and "Press" or "Hold")
			end
		end
		window:setNotificationPosition("Screen")
		window:setPageAnimation("Horizontal")
		window:setScale(93)
		task.wait()
		window:setWatermark(not window.watermark)
		window.Theme:apply({PrimaryColor = Color3.fromHex("78B6EE")})
		local original = manager:save("Edited")
		if window.previewPages then
			local full = Http:JSONDecode(manager:export("Edited",true))
			local lean = Http:JSONDecode(manager:export("Edited",false))
			assert(full.design and not lean.design and not original.design and same(full.values,lean.values))
			local total = 0
			for _ in pairs(full.design.elements) do total += 1 end
			result.designs = total
			result.lightweight = true
		end
		local exported = manager:export("Edited")
		local data = Http:JSONDecode(exported)
		result.bytes = #exported
		data.name = "Imported"
		local name = manager:import(Http:JSONEncode(data))
		manager:load("Initial")
		check(window, initial, "reset")
		manager:load(name)
		check(window, original, "import")
		manager:setAutoload(name)
		close()

		manager = mount()
		assert(manager.active == name, "Autoload failed")
		for _ in pairs(manager.pending or {}) do result.pending += 1 end
		local before = manager:save("Unopened")
		for _, field in ipairs({"values","popup"}) do
			assert(same(before[field], original[field]), "Unopened " .. field)
		end
		if original.design then
			local count = 0
			for key, entry in pairs(original.design.elements) do
				assert(same(entry, before.design.elements[key]), "Missing design " .. key)
				count += 1
			end
			result.designs = count
		end
		manager:load("Unopened")
		local visited = {}
		assert(visit(window, function(id, row)
			if not row.save then return end
			local value = row.value
			if typeof(value) == "Color3" then value = "#" .. value:ToHex():upper() end
			assert(same(original.values[id], value), "Rebuilt value " .. id)
			visited[id] = true
		end) == result.pages, "Page count changed")
		for _, field in ipairs({"values","popup"}) do
			for id in pairs(original[field]) do
				assert(visited[id] or window.Flags[id] and window.Flags[id].save, "Unbuilt control " .. id)
				result.values += 1
			end
		end
		check(window, original, "tour", true)
		manager:load("Unopened")
		check(window, original, "reopen")
		if window.Flags["demo.arrange"] and window.Flags["demo.curves"] then
			manager:load("Initial")
			local id, page = mainWorkspace(window, manager)
			close()
			mount()
			verifyWorkspace(window, id, page)
			result.workspaceRestored = true
		end
		close()
		result.reopened = true
		return result
	end
	local ok, result = xpcall(run, debug.traceback)
	if window then close() end
	if not ok then error(result, 0) end
	return result
end
