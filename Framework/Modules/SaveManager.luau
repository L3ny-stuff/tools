local Keybind = require(script.Parent.Parent.Components.Keybind)
local Layout = require(script.Parent.Layout)
local Presets = require(script.Parent.Parent.Themes.Presets)
local ProfileStore = require(script.Parent.ProfileStore)
local Http = game:GetService("HttpService")
local Manager = {}
Manager.__index = Manager

local function check(ok, message)
	if not ok then error(message, 0) end
end

local function clean(name)
	check(type(name) == "string", "Enter a profile name")
	name = name:match("^%s*(.-)%s*$")
	check(ProfileStore.validName(name) and (utf8.len(name) or 33) <= 32, "Use a name of 1 to 32 characters")
	return name
end

local function encode(value)
	if typeof(value) == "Color3" then return "#" .. value:ToHex():upper() end
	return type(value) == "table" and table.clone(value) or value
end

local function isColor(value)
	return type(value) == "string" and value:match("^#%x%x%x%x%x%x$") ~= nil
end

local function validate(profile)
	check(type(profile) == "table" and profile.format == "Leny/1", "Expected a Leny/1 profile")
	local name = clean(profile.name)
	check(type(profile.values) == "table" and type(profile.popup) == "table", "Invalid profile data")
	check(profile.theme == nil or type(profile.theme) == "table", "Invalid palette")
	for _, entries in ipairs({profile.values, profile.popup, profile.theme or {}}) do
		for key, value in pairs(entries) do
			check(type(key) == "string" and #key <= 512, "Invalid control ID")
			local kind = type(value)
			if kind == "table" then
				local numeric = #value >= 2 and #value <= 16 and type(value[1]) == "number"
				for i, item in pairs(value) do
					check(type(i) == "number" and i >= 1 and i <= #value and ((numeric and type(item)=="number" and math.abs(item) < math.huge) or (not numeric and type(item) == "string")), "Invalid selection")
				end
			else
				check(kind == "string" or kind == "boolean" or (kind == "number" and math.abs(value) < math.huge), "Invalid value")
			end
		end
	end
	return name
end

local function decode(text)
	check(type(text) == "string" and #text <= 512 * 1024, "Profile file exceeds 512 KiB")
	local ok, profile = pcall(Http.JSONDecode, Http, text)
	check(ok, "Invalid JSON")
	return profile
end

function Manager.new(window, store)
	local self = setmetatable({
		window = window, store = store, profiles = {}, includeTheme = true,
	}, Manager)
	if store then
		local ok, reason = pcall(function()
			if store.readList then
				self.profiles, self.autoload = store.readList(validate)
				self.notice = store.warning
				return
			end
			local text = store.read()
			if not text then return end
			local saved = Http:JSONDecode(text)
			check(type(saved) == "table", "Invalid profile store")
			-- A plain list can contain a profile named "format".
			if type(saved.format) == "string" then
				check(saved.format == "LenyStore/1" and type(saved.profiles) == "table", "Expected a LenyStore/1 profile list")
				self.autoload, saved = saved.autoload, saved.profiles
				check(self.autoload == nil or type(self.autoload) == "string", "Invalid autoload")
			end
			for key, profile in pairs(saved) do
				check(validate(profile):lower() == key and type(profile.modified) == "number", "Invalid profile")
			end
			self.profiles = saved
		end)
		if not ok then
			warn("[Leny] Could not read profile storage — "..tostring(reason))
			self.storageError = "Storage unavailable. Saving disabled."
			self.profiles, self.autoload = {}, nil
		end
		if self.autoload then
			local selected = self.profiles[self.autoload:lower()]
			self.autoload = selected and selected.name or nil
			if not selected then self.notice = "Autoload profile is missing" end
		end
	end
	return self
end

-- Auto save is opt-in and writes only to the active named profile.
-- Never queue writes from a restore, an unfinished page or a destroyed window.
function Manager:cancelAutoSave()
	-- Only cancel a waiting timer. An in-progress storage write owns its own result.
	if self.pendingSave then task.cancel(self.pendingSave) self.pendingSave=nil end
	self.revision=(self.revision or 0)+1
end

function Manager:setAutoSave(state,seconds)
	check(type(state)=="boolean","Expected a boolean")
	seconds=seconds or 1.3
	check(type(seconds)=="number" and seconds>=.5 and seconds<=60,"Delay must be 0.5 to 60 seconds")
	self:cancelAutoSave()
	self.autoSave,self.delay=state,seconds
end

function Manager:changed()
	local w,name=self.window,self.active
	if w.destroyed or not self.autoSave or not name or w.pageBuild or w.restoring or self.loading then return end
	self:cancelAutoSave()
	local generation=self.revision
	self.pendingSave=task.delay(self.delay,function()
		self.pendingSave=nil
		if not w.screenGui.Parent or not self.autoSave or generation~=self.revision or name~=self.active then return end
		if self.saving or w.pageBuild or w.drag or w.colorDraft then self:changed() return end
		local ok,message=pcall(self.save,self,name,true)
		if not ok and w.screenGui.Parent then w:notify({title="Auto save failed",text=tostring(message)}) end
	end)
end

function Manager:list(byName)
	local result = {}
	for _, profile in pairs(self.profiles) do table.insert(result, profile) end
	table.sort(result, function(a, b)
		if not byName and a.modified ~= b.modified then return a.modified > b.modified end
		return a.name:lower() < b.name:lower()
	end)
	return result
end

-- A setter or builder can yield or call back into the manager. Never take
-- a snapshot of half-built controls or replace their pending source mid-build.
local function checkReady(window)
	if window.pageBuild then
		error("[Leny] Finish building " .. window.pageBuild.id .. " before saving or loading a profile", 0)
	end
end

local function snapshotDesign(self)
	local w = self.window
	local design = require(script.Parent.DesignProfile).snapshot(w)
	-- Preserve unopened controls without replacing the live design.
	for id, entry in pairs(self.pendingDesign or {}) do
		if type(id) == "string" and type(entry) == "table" and not design.elements[id] and not w.Flags[id] then
			design.elements[id] = entry
		end
	end
	return design
end

function Manager:getSavedData(name)
	local window = self.window
	checkReady(window)
	local profile = {format = "Leny/1", name = clean(name), modified = os.time(), values = {}, popup = {}}
	profile.layout = window:getLayout()
	if window.saveDesign then profile.design = snapshotDesign(self) end
	-- Keep unopened pages. For known IDs the current handle decides what can be
	-- saved, even when an older profile had a value for a now temporary control.
	for id, value in pairs(self.pending or {}) do
		if not window.Flags[id] then profile.values[id] = encode(value) end
	end
	for id, value in pairs(window.popupValues) do
		if not window.Flags[id] then profile.popup[id] = encode(value) end
	end
	for id, control in pairs(window.Flags) do
		if control.save and not control.themeKey and (self.includeTheme or not control.themeSetting) then
			local target = control.addon and profile.popup or profile.values
			target[id] = encode(control.value)
		end
	end
	if self.includeTheme then
		profile.theme = {}
		for _, key in ipairs(window.Theme:getKeys()) do
			local draft = window.colorDraft
			local value = window.Theme[key]
			if draft and key == draft.key then value = draft.color end
			if draft and key == draft.alphaKey then value = draft.alpha end
			profile.theme[key] = encode(value)
		end
	end
	return profile
end

function Manager:persist(nextList, autoload)
	check(not self.storageError, self.storageError)
	check(not self.saving, "A save is in progress")
	if self.store then
		self.saving = true
		local ok, result = pcall(function()
			if self.store.sync then
				return self.store.sync(self.profiles, nextList, self.autoload, autoload)
			end
			local data = {format = "LenyStore/1", profiles = nextList, autoload = autoload}
			return self.store.write(Http:JSONEncode(data))
		end)
		self.saving = false
		if not ok then warn("[Leny] Storage write failed — "..tostring(result)) end
		check(ok and result ~= false, "Could not save profiles. Check the storage provider and Output.")
	end
	self.profiles, self.autoload = nextList, autoload
end

function Manager:setAutoload(name)
	local profile = self.profiles[clean(name):lower()]
	check(profile, "Profile not found — "..tostring(name))
	self:persist(self.profiles, profile.name)
end

function Manager:clearAutoload()
	self:persist(self.profiles, nil)
end

function Manager:loadAutoloadConfig()
	if not self.autoload then return end
	local ok,reason = pcall(self.load,self,self.autoload)
	if not ok then
		self.notice = "Could not load " .. self.autoload
		warn("[Leny] "..self.notice.." — "..tostring(reason))
	end
	return ok
end

-- Write the new list before changing the visible one. Failed writes keep the old entry.
local function setActive(self,name)
	self.active=name
	local chip=self.window.profileCaption
	if chip then chip.Text=name or "Unsaved" end
end

function Manager:commit(oldName, profile)
	check(not self.storageError, self.storageError)
	local nextList = table.clone(self.profiles)
	if oldName then
		check(nextList[oldName:lower()], "Profile not found")
		nextList[oldName:lower()] = nil
	end
	if profile then
		local key = validate(profile):lower()
		check(not nextList[key], "That name is already in use")
		nextList[key] = profile
	end
	local auto = self.autoload
	if oldName and auto and oldName:lower() == auto:lower() then auto = profile and profile.name or nil end
	self:persist(nextList, auto)
	if oldName and self.active and oldName:lower() == self.active:lower() then
		setActive(self,profile and profile.name or nil)
	end
end

function Manager:save(name, overwrite)
	local profile = self:getSavedData(name)
	-- Updating values in a lightweight window must not strip a previously saved design.
	local previous = overwrite and self.profiles[profile.name:lower()]
	if previous and not self.window.saveDesign then profile.design = previous.design end
	self:commit(overwrite and profile.name or nil, profile)
	setActive(self,profile.name)
	return profile
end

function Manager:remove(name)
	self:commit(name)
end

function Manager:rename(name, newName)
	local profile = table.clone(self.profiles[name:lower()])
	profile.name = clean(newName)
	self:commit(name, profile)
end

function Manager:export(name, includeDesign)
	local profile = assert(self.profiles[name:lower()], "Profile not found")
	if includeDesign == nil then return Http:JSONEncode(profile) end
	check(type(includeDesign) == "boolean", "Expected a boolean design option")
	local copy = table.clone(profile)
	if includeDesign then
		checkReady(self.window)
		copy.design = copy.design or snapshotDesign(self)
	else
		copy.design = nil
	end
	return Http:JSONEncode(copy)
end

local function valueFor(control, value)
	if control.validateSelection then control.validateSelection(value) end
	if control.kind == "RangeSlider" then
		check(type(value) == "table" and #value == 2 and type(value[1]) == "number" and type(value[2]) == "number"
			and value[1] <= value[2], "Invalid range for " .. control.text)
		return table.clone(value)
	end
	if control.kind == "ColorPicker" then
		check(isColor(value), "Invalid color for "..control.id..". Expected #RRGGBB")
		return Color3.fromHex(value:sub(2))
	end
	check(type(value)==type(control.value),"Invalid value for "..control.id..". Expected "..type(control.value)..", got "..type(value))
	return encode(value)
end

local function restoreValue(window, control, value)
	local previous = window.restoring
	window.restoring = true
	local ok, err = pcall(control.set, control, value)
	window.restoring = previous
	if not ok then error(err,0) end
end

function Manager:restore(control)
	local source = control.addon and self.window.popupValues or self.pending
	local value = source and source[control.id]
	if value == nil or not control.save or control.themeKey then return end
	local ok, result = pcall(valueFor, control, value)
	if ok then restoreValue(self.window,control,result) else warn("[Leny] Skipping "..control.id.." — "..tostring(result)) end
	if not control.addon then
		local attempt = self.window.pageBuild
		if attempt then table.insert(attempt.consumed, control.id) else self.pending[control.id] = nil end
	end
end

-- Resolve and validate known controls before changing the active UI.
local function prepare(self, profile)
	local window, updates, palette = self.window, {}, {}
	local pending = table.clone(profile.values)
	for id, control in pairs(window.Flags) do
		if control.save and not control.themeKey and (profile.theme or not control.themeSetting) then
			local source = control.addon and profile.popup or profile.values
			local value = source[id]
			if value == nil then value = encode(control.initial) end
			if value ~= nil then updates[control] = valueFor(control, value) end
		end
		pending[id] = nil
	end
	for key, value in pairs(profile.theme or {}) do
		local ref = window.defaults[key]
		if ref ~= nil then
			if typeof(ref) == "Color3" then
				check(isColor(value),"Invalid theme color for "..key..". Expected #RRGGBB")
				value = Color3.fromHex(value:sub(2))
			end
			check(typeof(ref)==typeof(value),"Invalid theme value for "..key)
			if key=="Preset" then
				-- Old profiles store each color. Retain those colors under a valid picker name.
				if value=="Dark" then value="Default" end
				check(Presets.has(value),"Unknown theme preset "..tostring(value))
			end
			if key:find("Transparency$") then check(value >= 0 and value <= 1, "Invalid transparency") end
			palette[key] = value
		end
	end
	-- Older profiles used one sidebar color over the window base.
	if palette.Sidebar and palette.Rail == nil then
		palette.Rail = palette.Sidebar
		palette.RailTransparency = 0.29
		palette.SidebarTransparency = palette.SidebarTransparency or 0.29
	end
	if palette.Window and palette.Page == nil then
		palette.Page, palette.PageTransparency = palette.Window, 1
	end
	return pending, updates, palette
end

function Manager:import(text)
	local data = decode(text)
	local name = validate(data)
	prepare(self, data)
	self:commit(nil, {format = "Leny/1", name = name, modified = os.time(),
		values = data.values, popup = data.popup, theme = data.theme, design = data.design, layout = Layout.read(data.layout)})
	return name
end

local function loadProfile(self,name)
	checkReady(self.window)
	local profile = self.profiles[name:lower()]
	check(profile, "Profile not found")
	local window = self.window
	local pending, updates, palette = prepare(self, profile)
	local layout = Layout.read(profile.layout)
	Keybind.releaseAll(window)
	require(script.Parent.Parent.Components.Popup).close(window, 1, true)
	if window.dismissConfirmation then window.dismissConfirmation() end
	self.pending = pending
	local elements = type(profile.design) == "table" and profile.design.elements
	self.pendingDesign = type(elements) == "table" and elements or nil
	window.popupValues = table.clone(profile.popup)
	-- Layout.read returns fresh tables. Reset missing paging preferences
	-- before callbacks fire so an older profile cannot inherit the last load.
	window.dropdownPages = layout and layout.dropdownPages or {}
	window.dropdownModes = layout and layout.dropdownModes or {}
	window.colorTransparency = table.clone(layout and layout.colorTransparency or {})
	for control, value in pairs(updates) do
		if control.restorePaging then control:restorePaging(true) end
		if control.restoreTransparency then control:restoreTransparency() end
		restoreValue(window,control,value)
	end
	window.Theme:apply(palette)
	if layout then window:applyLayout(layout) end
	setActive(self,profile.name)
end

function Manager:load(name)
	check(not self.loading and not self.saving,"A profile operation is already running")
	self:cancelAutoSave()
	self.loading=true
	local ok,reason=pcall(loadProfile,self,name)
	self.loading=false
	if not ok then error(reason,0) end
end

return Manager
