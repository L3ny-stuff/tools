-- Run on the Studio client during Play. See Documentation/Checks.md.
-- Each check gets its own disposable window. No profile files or cloud access.
return function(module)
	local Library = require(module)
	local Popup = require(module.Components.Popup)
	local results = {}
	local function check(name, run)
		local window = Library.new({
			name = "LenyRegression", pageAnimation = "Instant", themeKey = false,
			profileStore = {read = function() return nil end, write = function() return true end},
		})
		local ok, reason = pcall(run, window, window.SaveManager)
		window:destroy()
		if not ok then error(name .. " — " .. tostring(reason), 0) end
		table.insert(results, name)
	end

	-- Fail after creating controls, including objects outside the page root.
	check("Retry and saved flags", function(w, manager)
		local tab = w:createTab({text = "Samples"})
		local home = tab:createSubTab({text = "General"})
		local tries, calls = 0, 0
		tab:createSubTab({text = "More", build = function(page)
			tries += 1
			local section = page:createSection({text = "Preferences"})
			local toggle = section:createToggle({
				id = "feature", text = "Feature", callback = function() calls += 1 end,
			})
			toggle:createSlider({flag = "amount", text = "Amount"})
			section:createKeybind({id = "shortcut", text = "Action", default = "Y"})
			section:createFontPicker({id = "font"})
			if tries == 1 then error("deliberate test failure") end
		end})
		w:mount()
		-- Build Settings first so it also registers a view of each new keybind.
		w:selectTab(2)
		w:selectTab(1)
		manager:import([[{"name":"Source","format":"Leny/1","values":{"feature":true},"popup":{"amount":72}}]])
		manager:load("Source")
		local ok, reason = pcall(w.tabRows[2].select)
		assert(not ok and tostring(reason):find("deliberate test failure", 1, true), tostring(reason))
		assert(w.active == home and home.root.Visible, "previous page hidden")
		assert(not w.Flags.feature and not w.Flags.amount and not w.Flags.shortcut and not w.Flags.font, "stale handles")
		assert(not w.root:FindFirstChild("Addons/feature") and calls == 0, "leaked menu or callback")
		local copy = manager:save("After failure")
		assert(copy.values.feature == true and copy.popup.amount == 72, "lost saved values")
		w.tabRows[2].select()
		assert(w.Flags.feature.value and w.Flags.amount.value == 72, "failed to restore after retry")
		w.tabRows[1].select()
		w.tabRows[2].select()
		assert(tries == 2 and calls == 1 and #w.bindings == 1, "duplicate registration")
	end)

	-- A later callback may throw after another row has already restored.
	check("Interrupted restoration", function(w, manager)
		local tab = w:createTab({text = "Samples"})
		tab:createSubTab({text = "General"})
		local fail = true
		tab:createSubTab({text = "More", build = function(page)
			local s = page:createSection({text = "Options"})
			s:createToggle({id = "first", text = "First"})
			s:createToggle({id = "second", text = "Second", callback = function()
				if fail then error("test callback") end
			end})
		end})
		w:mount()
		manager:import([[{"name":"Source","format":"Leny/1","values":{"first":true,"second":true},"popup":{}}]])
		manager:load("Source")
		local ok, reason = pcall(w.tabRows[2].select)
		assert(not ok and tostring(reason):find("test callback", 1, true), tostring(reason))
		local saved = manager:save("Retry")
		assert(saved.values.first and saved.values.second, "partially consumed saved values")
		fail = false
		w.tabRows[2].select()
		assert(w.Flags.first.value and w.Flags.second.value, "missing restored controls")
	end)

	for _, deferred in ipairs({false, true}) do
		check(deferred and "Deferred dropdown" or "Immediate dropdown", function(w, manager)
			local tab = w:createTab({text = "Samples"})
			tab:createSubTab({text = "General"})
			local calls = 0
			local function build(page)
				local section = page:createSection({text = "Options"})
				section:createDropdown({
					id = "choice", text = "Choice", searchAll = true,
					pages = {{values = {"A"}}, {values = {"B"}}, {values = {"C"}}},
					callback = function() calls += 1 end,
				})
			end
			local page = tab:createSubTab({text = "More", build = deferred and build or nil})
			if not deferred then build(page) end
			w:mount()
			manager:import([[{"name":"Browse","format":"Leny/1","values":{"choice":"A"},"popup":{},"layout":{"dropdownPages":{"choice":3}}}]])
			manager:load("Browse")
			w.tabRows[2].select()
			local d = w.Flags.choice
			assert(d.value == "A" and d.page == 3 and calls == 1, "selection overrode page or callback count")
			assert(manager:save("Copy").layout.dropdownPages.choice == 3, "page lost on second save")
			d:setPaged(false)
			manager:import([[{"name":"No page","format":"Leny/1","values":{"choice":"B"},"popup":{}}]])
			manager:load("No page")
			assert(d.page == 2 and d.paged, "old page or mode leaked into profile with no browsing state")
			d:set("C")
			assert(d.page == 3 and calls == 3, "user selection did not advance")
		end)
	end

	check("Popup wrapping", function(w)
		local tab = w:createTab({text = "Samples"})
		local section = tab:createSubTab({text = "General"}):createSection({text = "Notes"})
		local toggle = section:createToggle({id = "tools", text = "Tools", addons = {
			{text = "Help", rows = {{kind = "Paragraph", id = "note", text = "Short"}}},
			{text = "More", rows = {{kind = "Label", id = "next", text = "Below"}}},
		}})
		w:mount()
		local note, below = toggle:getAddon("note"), toggle:getAddon("next", 2)
		local original = below.root.Position.Y.Offset
		local panel = toggle.addonMenu:open(toggle.more)
		local body = note.root.Parent
		local initial = body.CanvasSize.Y.Offset
		note:set(string.rep("This explanation requires several lines. ", 6))
		local function fits()
			assert(below.root.Position.Y.Offset >= note.root.Position.Y.Offset + note.height, "overlapping rows")
			assert(body.CanvasSize.Y.Offset >= below.root.Position.Y.Offset + below.height, "truncated canvas")
			assert(panel.Size.Y.Offset == math.min(w.sizeY - 20, body.CanvasSize.Y.Offset), "wrong open height")
		end
		assert(body.CanvasSize.Y.Offset > initial and below.root.Position.Y.Offset > original, "no growth")
		fits()
		w:setLabelFont("Controls", {size = 16})
		fits()
		Popup.close(w, 1, true)
		w:setLabelFont("Controls", nil)
		note:set("Short")
		panel = toggle.addonMenu:open(toggle.more)
		fits()
		assert(body.CanvasSize.Y.Offset == initial and below.root.Position.Y.Offset == original, "no shrink")
	end)
	-- Temporary menu rows are reconstructed, including non-boolean values.
	check("Reopen temporary menu", function(w, manager)
		local tab = w:createTab({text = "Samples"})
		local section = tab:createSubTab({text = "General"}):createSection({text = "Options"})
		local anchor = section:createLabel({text = "Menu"})
		w:mount()
		local groups = {{text = "Tools", rows = {
			{kind = "Toggle", text = "Enabled", flag = "enabled", state = true},
			{kind = "Slider", text = "Amount", flag = "amount"},
			{kind = "TextArea", text = "Notes", flag = "note"},
			{kind = "Dropdown", text = "List", flag = "choice", list = {"A", "B"}},
			{kind = "Keybind", text = "Shortcut", flag = "shortcut", default = "Y"},
		}}}
		manager:import([[{"name":"Menu","format":"Leny/1","values":{},"popup":{"enabled":false,"amount":44,"note":"Hello","choice":"B"}}]])
		manager:load("Menu")
		for _ = 1, 2 do
			local panel = w:openMenu(anchor.root, groups)
			assert(panel.Notes.Background.Scroll.Input.Text == "Hello", "lost popup text")
			assert(panel.Amount:FindFirstChild("Value", true).Text == "44", "lost popup slider")
			assert(#w.bindings == 1 and w.Flags.shortcut.key == "Y", "duplicate shortcut")
			Popup.close(w, 1, true)
			task.wait()
		end
		local saved = manager:save("Reopened")
		assert(saved.popup.enabled == false and saved.popup.choice == "B", "lost popup choices")
		assert(saved.layout.keybinds.shortcut.key == "Y", "lost shortcut on save")
	end)
	return results
end
