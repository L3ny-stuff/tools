local Theme = {}
Theme.__index = Theme

local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")

function Theme.new(defaults: table)
	local self = setmetatable({
		_keys = {},
		_bindings = {},
		_byKey = {},
		_pages = {},
		_listeners = {},
	}, Theme)

	self:apply(defaults)
	return self
end

function Theme:getKeys()
	local names = {}
	for name in pairs(self._keys) do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

local function validate(self, name, value)
	assert(typeof(name) == "string" and name:find("%S"), "Expected a theme key")
	assert(name:sub(1, 1) ~= "_" and Theme[name] == nil, "Reserved theme key - " .. name)
	assert(value ~= nil, "Missing theme value - " .. name)
	if self._keys[name] then
		assert(typeof(value) == typeof(self[name]), "Expected " .. typeof(self[name]) .. " for " .. name)
	end
end

local function stopTween(binding)
	if binding.finished then binding.finished:Disconnect() end
	if binding.tween then binding.tween:Cancel() end
	binding.tween, binding.finished = nil, nil
end

-- TweenService captures its goal at creation time. Resolve the key on every
-- transition, including when a color changes while the previous tween is running.
local function transition(theme, object, property, binding, duration)
	stopTween(binding)
	local target = theme[binding.key]
	if object[property] == target then return end
	if not duration or duration <= 0 or (theme._motion and theme._motion.disabled) or GuiService.ReducedMotionEnabled then
		object[property] = target
		return
	end
	local info = TweenInfo.new(duration, Enum.EasingStyle.Circular, Enum.EasingDirection.Out)
	local tween = TweenService:Create(object, info, {[property] = target})
	binding.tween, binding.duration = tween, duration
	binding.finished = tween.Completed:Connect(function()
		if binding.tween ~= tween then return end
		binding.finished:Disconnect()
		binding.finished, binding.tween = nil, nil
	end)
	tween:Play()
end

-- Pages keep their own color bindings. Palette changes update the visible page
-- and the window chrome immediately, while hidden pages remember only changed
-- keys. A page catches up once, without a tween, before it becomes visible.
function Theme:registerPage(root)
	self._pages[root]={colors={},dirty={}}
end

function Theme:activatePage(root)
	local page=self._pages[root]
	self._activePage=page
	if not page or not next(page.dirty) then return end
	for name in pairs(page.dirty) do
		for binding,object in pairs(page.colors[name]) do
			transition(self,object,binding.property,binding,0)
		end
	end
	table.clear(page.dirty)
end

-- Resolve ownership once, before a row can be parked or floated. Descendants
-- reuse the nearest tracked ancestor instead of walking the tree on color edits.
local function pageFor(self,object)
	local parent=object.Parent
	while parent do
		local page=self._pages[parent]
		if page then return page end
		local ancestor=self._bindings[parent]
		if ancestor then return ancestor.page end
		parent=parent.Parent
	end
	return nil
end

-- Surface effects share this lifecycle with colors and fonts.
function Theme:track(object)
	local entry=self._bindings[object]
	if not entry then
		entry={properties={},page=pageFor(self,object)}
		self._bindings[object]=entry
		entry.connection=object.Destroying:Connect(function() self:unbind(object) end)
	end
	return entry
end

-- Bind the property to a key, independent of the object's name and current color.
-- Rebinding a property replaces its previous key, including during a transition.
function Theme:bind(object: Instance, properties: table, duration: number?)
	assert(typeof(object) == "Instance", "Expected a UI instance")
	local entry = self._bindings[object]
	for property, key in pairs(properties) do
		local previous = entry and entry.properties[property]
		if previous and previous.key == key then continue end
		-- Build diagnostics only on failure. A dense page binds thousands of properties.
		if not self._keys[key] then error("Unknown theme key for " .. property .. " - " .. tostring(key),2) end
		if typeof(object[property]) ~= typeof(self[key]) then
			error("Incompatible theme key " .. key .. " for " .. property,2)
		end
	end

	entry = entry or self:track(object)

	for property, key in pairs(properties) do
		local binding = entry.properties[property] or {property=property}
		-- A tab can switch its background key while a tween is running.
		-- Remove its old index entry before registering the new target.
		if binding.key~=key then
			if binding.bucket then binding.bucket[binding]=nil end
			binding.key=key
			local index = entry.page and typeof(self[key])=="Color3" and entry.page.colors or self._byKey
			local bucket=index[key]
			if not bucket then bucket={} index[key]=bucket end
			binding.bucket=bucket
			bucket[binding]=object
		end
		entry.properties[property] = binding
		transition(self, object, property, binding, duration)
	end
end

function Theme:unbind(object: Instance, property: string?)
	local entry = self._bindings[object]
	if not entry then return end

	for name, binding in pairs(entry.properties) do
		if not property or property == name then
			stopTween(binding)
			binding.bucket[binding]=nil
			entry.properties[name] = nil
		end
	end

	if not property and entry.bucket then entry.bucket[object]=nil entry.bucket=nil end
	if not entry.bucket and not next(entry.properties) then
		entry.connection:Disconnect()
		self._bindings[object] = nil
	end
end

-- A component can remap its default keys without changing its neighbors.
function Theme:scope(overrides: table?)
	if not overrides then return self end
	local palette = self
	local scope = {}

	function scope:bind(object, properties, duration)
		local mapped = {}
		for property, key in pairs(properties) do
			mapped[property] = overrides[key] or key
		end
		palette:bind(object, mapped, duration)
	end

	return scope
end

function Theme:setTheme(name: string, value)
	validate(self, name, value)
	if self[name] == value then return end

	self._keys[name] = true
	self[name] = value
	local blendable=typeof(value)=="Color3" or type(value)=="number"
	local function paint(bucket)
		for binding,object in pairs(bucket) do
			local duration=blendable and (self._blend or (binding.tween and binding.duration)) or 0
			transition(self,object,binding.property,binding,duration)
		end
	end
	local bucket=self._byKey[name]
	if bucket then paint(bucket) else self._byKey[name]={} end
	if typeof(value)=="Color3" then
		for _,page in pairs(self._pages) do
			local colors=page.colors[name]
			if colors and next(colors) then
				if page==self._activePage then paint(colors) else page.dirty[name]=true end
			end
		end
	end

	for _, callback in ipairs(self._listeners) do
		callback(name, value)
	end
end

function Theme:apply(values: table)
	for name, value in pairs(values) do
		validate(self, name, value)
	end
	for name, value in pairs(values) do
		self:setTheme(name, value)
	end
end

function Theme:onChanged(callback, owner)
	table.insert(self._listeners, callback)
	-- Popup controls have a shorter lifetime than the window's palette.
	if owner then
		owner.Destroying:Connect(function()
			local index = table.find(self._listeners, callback)
			if index then table.remove(self._listeners, index) end
		end)
	end
end

-- Compatibility for older object lists. For a state change, bind the new key.
function Theme:registerToObjects(objects: table)
	for _, data in ipairs(objects) do
		local key = data.theme
		if typeof(key) == "table" then
			key = data.active or key[1]
		end
		self:bind(data.object, {[data.property] = key})
	end
end

function Theme:destroy()
	for object in pairs(self._bindings) do
		self:unbind(object)
	end
	table.clear(self._listeners)
	table.clear(self._pages)
	self._activePage=nil
end

return Theme
