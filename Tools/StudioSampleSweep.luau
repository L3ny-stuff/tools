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

local alternatives = {"Daylight","Side","Low","Review","Option 2","Hilltop","Amber","Rin","Night","Medium","Grid","Edges","Outline","Team","Two","Tides","Morning walk","Mono"}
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
		close()
		result.reopened = true
		return result
	end
	local ok, result = xpcall(run, debug.traceback)
	if window then close() end
	if not ok then error(result, 0) end
	return result
end
