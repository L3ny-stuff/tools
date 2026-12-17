-- Client-side integration check for a mounted component example in a disposable session.
-- Call with the Leny ModuleScript, its mounted window and one or more family names.
-- For grouped buttons, supply true as the final argument.
return function(module, window, families, grouped)
	local UI = require(module)
	local Popup = require(module.Components.Popup)
	local pages, result = {}, {pages = 0, entries = 0, menus = 0, replays = 0, snippets = 0}
	for _, row in ipairs(window.tabRows) do
		if row.select then pages[row.name] = row.select end
	end
	local function visit(name)
		assert(pages[name], "Missing page " .. name)()
		result.pages += 1
		task.wait()
	end
	local combined = pages.Compare ~= nil and pages["All types"] == nil
	local function check(family, motion)
		local catalog = UI.types[family]
		if not next(catalog) then return end
		local primary = UI.defaultTypes[family] or 1
		assert(window.types[family] == primary, "Default " .. family)
		local prefix = "test." .. family .. "." .. tostring(motion or "auto") .. "."
		if combined then prefix = "motion." .. motion .. "." .. family .. "." end
		local sections = {}
		for _, column in ipairs(window.active.columns) do
			for _, section in ipairs(column) do sections[section.id] = section end
		end
		local first, count = nil, 0
		for id in pairs(catalog) do
			local key = prefix .. id
			local item
			if family == "Section" then
				item = sections[key]
				if motion ~= nil then
					window.Flags[key .. ".replay"]:press()
					result.replays += 1
				end
			else
				item = window.Flags[key]
				if family == "Button" and grouped then
					assert(item.buttons[2].type == id, key .. " second action")
					item = item.buttons[1]
				end
			end
			assert(item and item.type == id, key .. " type")
			assert(item.root:IsDescendantOf(window.active.root), key .. " page")
			if family ~= "Section" and family ~= "Divider" then
				local expected = motion == nil and ((id - 1) % 6 + 1) or motion
				assert(item.animation == expected, key .. " motion")
				if family == "Dropdown" or family == "ColorPicker" then
					item:open()
					local panel = window.overlays[1].Panel
					assert(panel:GetAttribute("Animation") == expected, key .. " popup")
					Popup.close(window, 1, true)
					result.menus += 1
				end
			end
			if not first or item.root.AbsolutePosition.X < first.root.AbsolutePosition.X or
				(item.root.AbsolutePosition.X == first.root.AbsolutePosition.X and item.root.AbsolutePosition.Y < first.root.AbsolutePosition.Y) then
				first = item
			end
			count += 1
		end
		assert(first.type == primary, prefix .. " default order")
		local replay = window.Flags[prefix .. "replay"]
		if replay then replay:press() result.replays += 1 end
		if not combined and count > 1 and family ~= "Section" then
			local choice = assert(window.Flags[prefix .. "choice"], prefix .. " picker")
			assert(not choice.save, prefix .. " transient picker")
			assert(choice.value == primary .. "   " .. catalog[primary], prefix .. " primary choice")
			for id, caption in pairs(catalog) do
				choice:set(id .. "   " .. caption)
				local text = "type = " .. id
				if motion ~= nil and family ~= "Divider" then text ..= ", animation = " .. motion end
				assert(window.Flags[prefix .. "snippet"].text == text, prefix .. " code")
				result.snippets += 1
			end
		end
		result.entries += count
	end
	if combined then
		visit("Compare")
		for n = 0, 6 do
			local key = "effect." .. n
			window.Flags[key .. ".replay"]:press()
			assert(window.Flags[key .. ".meter"].value == 80 and window.Flags[key .. ".mark"].value, key)
			result.replays += 1
		end
	end
	for n = combined and 0 or -1, 6 do
		local motion = if n >= 0 then n else nil
		visit(motion == nil and "All types" or n .. "   " .. UI.animations[n])
		for _, family in ipairs(families) do check(family, motion) end
		if families[1]=="ColorPicker" and UI.pickerPopupTypes[2] then
			if motion==nil then visit("Picker popups") end
			for id in ipairs(UI.pickerPopupTypes) do
				local item=window.Flags["compare.popup."..tostring(motion or "auto").."."..id]
				item:open()
				local panel=window.overlays[1].Panel
				assert(panel:GetAttribute("PopupType")==id and panel:GetAttribute("Animation")==item.animation)
				if motion~=nil then assert(motion==item.animation) end
				Popup.close(window,1,true)
				result.popupMenus=(result.popupMenus or 0)+1
			end
		end
	end
	if combined then
		pages.Compare()
	else
		visit("Usage")
		pages["All types"]()
	end
	return result
end
