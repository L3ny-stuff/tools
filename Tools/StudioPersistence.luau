-- Client-only contract test. Round-trip the same JSON payload through a fresh
-- window, including controls that will not be built until after a second save.
return function(module)
	local UI = require(module)
	local Http = game:GetService("HttpService")
	local bytes, reject, writes = nil, false, 0
	local adapter = {
		read = function() return bytes end,
		write = function(value)
			if reject then return false end
			writes += 1
			bytes = value
			return true
		end,
	}
	local w, context
	local function start(enforce)
		if w then w:destroy() end
		w = UI.new({
			name = "LenyStorageCheck", settingsTab = false, profileStore = adapter,
			showDockLock = not enforce, dockLocked = enforce, dock = "Left", pageAnimation = "Instant",
		})
		local tab = w:createTab({text = "Examples"})
		local page = tab:createSubTab({text = "Start"})
		local s = page:createSection({text = "Overview", id = "section", tabs = {"Main", "More"}})
		local group = s:tab("Main")
		local parent = group:createToggle({id = "on", text = "Enabled", state = true})
		local progress = group:createProgress({id = "bar", text = "Readout"})
		local gain = group:branch(parent):createSlider({
			id = "gain", text = "Gain", step = 0.25, callback = function(n) progress:set(n) end,
		})
		local trim = group:createRangeSlider({id = "trim", text = "Trim", step = 0.1})
		local title = s:tab("More"):createInput({id = "title", text = "Title"})
		local list = s:tab("More"):createListBox({id = "list", text = "List", values = {"North", "South"}})
		local choices = group:createDropdown({id = "options", text = "Options", pages = {
			{text = "A", values = {"Alpha"}}, {text = "B", values = {"Beta"}},
		}})
		local temp = group:createInput({id = "scratch", text = "Scratch", save = false})
		local lock
		if not enforce then lock = group:createDockLock() end
		context = {choices = choices, section = s, parent = parent, gain = gain, trim = trim, progress = progress, title = title, list = list, temp = temp, lock = lock}
		tab:createSubTab({text = "Later", build = function(later)
			local lazy = later:createSection({text = "Deferred", id = "later", tabs = {"A", "B"}})
			context.lazy = lazy
			context.data = lazy:tab("B"):createDataTable({
				id = "grid", text = "Tracks", columns = {"Song", "Length"},
				values = {{"Winter", "3"}, {"Summer", "10"}},
			})
		end})
		w:mount()
		return context, w.SaveManager
	end

	local function run()
		local c, manager = start(false)
		c.gain:set(24.75)
		c.trim:set({3.2, 55.6})
		c.parent:set(false)
		c.title:set("Studio")
		c.list:set("South")
		c.temp:set("Discard")
		c.section:selectTab("More")
		w.tabRows[2].select()
		c.lazy:selectTab("B")
		c.data:set("Summer")
		c.data:sortBy(2, true)
		c.data:filter("Winter")
		w.tabRows[1].select()
		w:setWatermark(true)
		w.tagX, w.tagY = 0.1, 0.8
		w:setDock("Bottom")
		c.lock:press()
		manager:save("Mix")
		local raw = Http:JSONDecode(manager:export("Mix"))
		assert(raw.layout.dockLocked and raw.layout.dock == "Bottom", "Missing dock choice")
		assert(raw.layout.tableSort.grid == -2 and raw.layout.sectionTabs.later == "B", "Missing deferred view state")
		assert(raw.values.scratch == nil and raw.values.bar == nil and raw.values.grid == "Summer")
		manager:rename("Mix", "Evening")
		manager:setAutoload("Evening")
		local saved = bytes
		reject = true
		assert(not pcall(function() manager:save("Unwritten") end) and saved == bytes)
		assert(not manager.profiles.unwritten)
		reject = false

		c, manager = start(false)
		assert(manager.active == "Evening", "autoload")
		assert(w.dockLocked and w.dock == "Bottom" and c.lock.value, "dock and player lock")
		assert(w.watermark and w.tagX == 0.1 and w.tagY == 0.8, "watermark")
		assert(c.section.selectedTab == "More" and c.title.value == "Studio" and c.list.value == "South")
		assert(c.gain.value == 24.75 and c.progress.value == 24.75 and not c.parent.value and not c.gain.root.Visible)
		assert(c.trim.value[1] == 3.2 and c.trim.value[2] == 55.6 and c.temp.value == "")
		assert(not c.data, "autoload built an unrelated page")
		manager:save("Second")
		manager:setAutoload("Second")

		c, manager = start(true)
		assert(w.dockLocked and w.dock == "Left", "a profile moved the pinned dock")
		assert(not c.data)
		w.tabRows[2].select()
		assert(c.lazy.selectedTab == "B" and c.data.value == "Summer" and c.data.query == "")
		assert(c.data.descending and c.data.sortColumn == 2 and c.data.root.Body.Items.Summer.Position.Y.Offset == 0)
		c.data:clearSort()
		c.lazy:selectTab("A")
		manager:load("Second")
		assert(c.data.descending and c.lazy.selectedTab == "B")
		manager:clearAutoload()
		manager:remove("Evening")
		c, manager = start(false)
		assert(not manager.autoload and not manager.profiles.evening and not w.dockLocked)
		assert(c.title.value == "" and not w.watermark)
		manager:load("Second")
		assert(w.dock == "Bottom" and w.dockLocked)
		assert(not pcall(function() manager:import("{") end))
		assert(manager.active == "Second")
		-- A complete gallery export may exceed 256 KiB. Keep the import bounded.
		local json = manager:export("Second")
		local renamed = json:gsub('"Second"', '"Large"', 1)
		assert(manager:import(renamed .. string.rep(" ", 512 * 1024 - #renamed)) == "Large")
		local oversized = renamed:gsub('"Large"', '"Extra"', 1)
		local accepted, reason = pcall(manager.import, manager, oversized .. string.rep(" ", 512 * 1024 + 1 - #oversized))
		assert(not accepted and tostring(reason):find("512 KiB"), "Missing import size check")
		manager:remove("Large")
		local bundle = Http:JSONDecode(manager:export("Second", true))
		assert(bundle.design and not manager.profiles.second.design, "Export mutated a saved profile")
		bundle.name = "Design"
		manager:import(Http:JSONEncode(bundle))
		manager:save("Design", true)
		assert(Http:JSONDecode(manager:export("Design")).design, "Overwriting lost the saved design")
		assert(not Http:JSONDecode(manager:export("Design", false)).design, "Values-only export included design")
		manager:remove("Design")
		manager:load("Second")

		-- Test each trigger alone, then let the last timer write the entire changed profile.
		w.tabRows[2].select()
		manager:setAutoSave(true, .5)
		local count, previous = 0, writes
		local function change(label, fn)
			manager:cancelAutoSave()
			fn()
			assert(manager.pendingSave, label .. " did not queue autosave")
			count += 1
		end
		change("Page transition", function() w:setPageAnimation("Horizontal") end)
		change("Hide animation", function() w:setHideAnimation("Instant") end)
		change("Notifications", function() w:setNotificationPosition("Screen") end)
		change("Watermark", function() w:setWatermark(false) end)
		assert(w.smoothDragging and w.dragSmoothing==110, "Smooth dragging defaults")
		change("Smoothing", function() w:setSmoothDragging(false) end)
		change("Delay", function() w:setDragSmoothing(140) end)
		change("Dock lock", function() c.lock:press() end)
		change("Dock", function() w:setDock("Right") end)
		change("Sidebar", function() w:setSidebarCollapsed(true) end)
		change("Shortcut panel", function() w:showKeys(not w.showKeybinds) end)
		change("Minimize", function() w:setKeysMinimized(not w.keysMinimized) end)
		change("Preview", function() w:setLivePreview(not w.livePreview) end)
		change("Section tab", function() c.section:selectTab("Main") end)
		change("Table order", function() c.data:sortBy(1, false) end)
		change("Clear sort", function() c.data:clearSort() end)
		change("Menu paging", function() c.choices:setPaged(false) end)
		change("Theme", function() w.Theme:setTheme("PrimaryColor", Color3.fromHex("65BCEC")) end)
		change("Scale", function() w:setScale(97) end)
		change("Page", function() w.tabRows[1].select() end)
		local deadline = os.clock() + 4
		repeat task.wait() until writes > previous or os.clock() > deadline
		assert(writes == previous + 1, "Expected one coalesced write")
		manager:load("Second")
		assert(not manager.pendingSave, "Restore triggered an autosave")
		c, manager = start(false)
		manager:load("Second")
		assert(w.pageAnimation == "Horizontal" and w.hideAnimation == "Instant" and w.uiScale == 97)
		assert(w.dock == "Right" and not w.dockLocked and w.collapsed and not w.smoothDragging and w.dragSmoothing == 140)
		assert(w.notificationPosition == "Screen" and not w.watermark and not c.choices.paged)
		assert(c.section.selectedTab == "Main" and w.Theme.PrimaryColor:ToHex():upper() == "65BCEC")
		w.tabRows[2].select()
		assert(not c.data.sortColumn, "Cleared sort returned")
		return {autoSaveTriggers = count, coalescedWrites = 1, fresh = true, deferred = true, rejectedWrite = true, importLimitKiB = 512, exportModes = true}
	end
	local ok, result = pcall(run)
	if w then w:destroy() end
	assert(ok, result)
	return result
end
