-- The method-based API builds real sections and returns live control handles.
local Validate = require(script.Parent.Validate)
local Builder = {}
local SectionDock=require(script.Parent.SectionDock)
local Section = require(script.Parent.Parent.Components.Section)

-- A first visit can fail after registering some IDs. Keep only this attempt's
-- additions so a retry doesn't rebuild unrelated pages or copy the entire UI.
local function buildPage(window, page, id, build)
	Validate.expect(not window.pageBuild, id, "another page is still being built")
	local attempt = {id = id, undo = {}, addons = {}, consumed = {}}
	local left, right = #page.columns[1], #page.columns[2]
	window.pageBuild = attempt
	local ok, reason = pcall(function()
		Validate.call(id .. ".build", build, page)
		-- Wait for all declarations to succeed before invoking saved callbacks.
		for _, row in ipairs(attempt.addons) do window.SaveManager:restore(row) end
		if not window.SaveManager.pending then return end
		for _, column in ipairs(page.columns) do
			for _, section in ipairs(column) do
				for _, row in ipairs(section.rows) do window.SaveManager:restore(row) end
			end
		end
	end)
	if ok then
		for _, key in ipairs(attempt.consumed) do window.SaveManager.pending[key] = nil end
		page.buildOnce = nil
	else
		-- Reverse registration order, including rows mirrored into Settings.
		for i = #attempt.undo, 1, -1 do attempt.undo[i]() end
		for index, count in ipairs({left, right}) do
			local column = page.columns[index]
			while #column > count do table.remove(column).root:Destroy() end
		end
	end
	window.pageBuild = nil
	if not ok then error(reason, 0) end
end

-- The demo's motion pages repeat the full catalog. Keep two ready for fast
-- back-and-forth comparisons. Application pages keep the build-once contract.
local function releasePreview(window, page)
	local manager = window.SaveManager
	manager.pending = manager.pending or {}
	local index = {{}, {}}
	page.previewIndex = index
	page.chartValues, page.filters = {}, {}
	for side, column in ipairs(page.columns) do
		for _, section in ipairs(column) do
			local card = {text = section.text, rows = {}}
			table.insert(index[side], card)
			for _, row in ipairs(section.rows) do
				-- Search needs labels and stable IDs, never references to retired GUI.
				local archived = {
					owner = card, defaultPadding = row.defaultPadding,
					id = row.id, kind = row.kind, style = row.style, text = row.text,
					isButton = row.isButton, searchText = row.searchText, retired = true,
					type = row.type, animation = row.animation, popupType = row.popupType,
				}
				table.insert(card.rows, archived)
				window.previewFlags[row.id] = archived
				if row.previewState then page.filters[row.id] = row:previewState() end
				if row.save and not row.themeKey and row.value ~= nil then
					local value = row.value
					if typeof(value) == "Color3" then value = "#" .. value:ToHex():upper() end
					manager.pending[row.id] = type(value) == "table" and table.clone(value) or value
				end
				if row.kind == "BarChart" then
					local values = {}
					for i, item in ipairs(row.items) do values[i] = item.value end
					page.chartValues[row.id] = values
				end
				if window.Flags[row.id] == row then window.Flags[row.id] = nil end
				local cache = window.pickerCache
				if cache and cache.owner == row then
					if cache.idle then cache.panel:Destroy() end
					window.pickerCache = nil
				end
			end
			card.id, card.type = section.id, section.type
			window.designSections[section] = nil
			SectionDock.retire(window,section)
			if section.offscreen then section.offscreen:Destroy() end
			section.root:Destroy()
		end
		table.clear(column)
	end
	page.buildOnce = page.rebuildPreview
end

local function rememberPreview(window, page)
	local recent = window.recentPreviews
	if not recent then recent = {} window.recentPreviews = recent end
	local i = table.find(recent, page)
	if i then table.remove(recent, i) end
	table.insert(recent, page)
	if #recent > 2 then releasePreview(window, table.remove(recent, 1)) end
end

function Builder.createTab(window, options)
	Validate.options(options,"createTab",true)
	local name = options.text
	for _,existing in ipairs(window.definition.pages) do
		Validate.expect(existing.name~=name,"createTab","duplicate title "..name)
	end
	if options.category~=nil then Validate.text(options.category,"createTab.category") end
	Validate.expect(options.indent==nil or type(options.indent)=="boolean","createTab.indent","expected a boolean")
	local groups = {}
	local tab = {
		category=options.category,indent=options.indent,
		name = name, icon = options.icon or "settings",
		groups = groups, subpages = {},
	}
	table.insert(window.definition.pages, tab)

	local function addPage(self,settings,direct)
		Validate.options(settings,name .. ":createSubTab",true)
		local title = settings.text
		assert(not self.subpages[title], "Duplicate subtab " .. title)
		local id = direct and name or name .. "/" .. title
		local build = settings.build
		Validate.expect(build == nil or type(build) == "function", id .. ".build", "expected a page builder function")
		local root = window.UI:box(window.UI.pageCache, id, 0, 0, 0, 0)
		root.Visible = false
		window.Theme:registerPage(root)
		Validate.expect(settings.searchTerms==nil or type(settings.searchTerms)=="string",id..".searchTerms","expected a string")
		local page = {root = root, columns = {{}, {}}, icon=settings.icon, searchTerms=settings.searchTerms}
		if direct then
			self.direct=page
			self.groups,self.subpages=nil,nil
		else
			self.subpages[title] = page
			-- A section heading is optional. Reuse it across sibling pages.
			local label = settings.group or settings.label or options.label
			local group
			for _, entry in ipairs(groups) do
				if entry.name == label then group = entry break end
			end
			if not group then
				group = {name = label, items = {}}
				table.insert(groups,group)
			end
			table.insert(group.items, title)
		end

		function page:createSection(config)
			Validate.options(config,id .. ":createSection",true)
			Validate.expect(config.position==nil or config.position=="Left" or config.position=="Right",id,"section position must be Left or Right")
			local index = config.position == "Right" and 2 or 1
			local section = Section.create(window, root, {
				ordinal = #self.columns[1] + #self.columns[2] + 1,
				text = config.text, type = config.type, spacing = config.spacing, tabs = config.tabs, save = config.save,
				id = config.id or id .. "/" .. config.text,
			})
			table.insert(self.columns[index], section)
			SectionDock.attach(window,self,section,config,index)
			return section
		end

		-- Only a successful first visit retires the builder. A failed page can retry.
		if build then
			function page:buildOnce()
				buildPage(window, self, id, build)
				if self.previewIndex then
					for key, values in pairs(self.chartValues) do
						local chart = window.Flags[key]
						if chart then chart:setValues(values, true) end
					end
					for key, state in pairs(self.filters) do
						local row = window.Flags[key]
						if row and row.resumePreview then row:resumePreview(state) end
					end
					for _, column in ipairs(self.previewIndex) do
						for _, card in ipairs(column) do
							for _, row in ipairs(card.rows) do window.previewFlags[row.id] = nil end
						end
					end
					self.previewIndex, self.chartValues, self.filters = nil, nil, nil
				end
			end
			if settings.recycleMotion then
				page.rebuildPreview = page.buildOnce
				page.rememberPreview = rememberPreview
				window.previewFlags = window.previewFlags or {}
				window.previewPages = window.previewPages or {}
				table.insert(window.previewPages, page)
			end
		end
		return page
	end
	-- Direct sections share the normal page implementation and use Tab/Section IDs.
	function tab:createSection(config)
		Validate.expect(self.direct or not next(self.subpages),name,"put sections on the subtab when using createSubTab")
		Validate.options(config,name..":createSection",true)
		Validate.expect(config.position==nil or config.position=="Left" or config.position=="Right",name,"invalid section position")
		local view=self.direct or addPage(self,{text=name},true)
		return view:createSection(config)
	end
	function tab:createSubTab(settings)
		Validate.expect(not self.direct,name,"place sections directly on this tab or use subtabs, not both")
		return addPage(self,settings,false)
	end
	return tab
end

return Builder
