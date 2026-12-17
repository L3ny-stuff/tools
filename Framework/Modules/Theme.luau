local Theme = {}
Theme.__index = Theme

local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")

function Theme.new(defaults: table)
	local self = setmetatable({
		_keys = {},
		_bindings = {},
		_byKey = {},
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

-- Surface effects share this lifecycle with colors and fonts.
function Theme:track(object)
	local entry=self._bindings[object]
	if not entry then
		entry={properties={}}
		self._bindings[object]=entry
		entry.connection=object.Destroying:Connect(function() self:unbind(object) end)
	end
	return entry
end

-- Bind the property to a key, independent of the object's name and current color.
-- Rebinding a property replaces its previous key, including during a transition.
function Theme:bind(object: Instance, properties: table, duration: number?)
	assert(typeof(object) == "Instance", "Expected a UI instance")
	for property, key in pairs(properties) do
		assert(self._keys[key], "Unknown theme key for " .. property .. " - " .. tostring(key))
		assert(typeof(object[property]) == typeof(self[key]), "Incompatible theme key " .. key .. " for " .. property)
	end

	local entry = self:track(object)

	for property, key in pairs(properties) do
		local binding = entry.properties[property] or {property=property}
		-- A tab can switch its background key while a tween is running.
		-- Remove its old index entry before registering the new target.
		if binding.key~=key then
			if binding.key then self._byKey[binding.key][binding]=nil end
			binding.key=key
			self._byKey[key][binding]=object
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
			self._byKey[binding.key][binding]=nil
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
	-- A color drag touches only properties currently using this key.
	local bucket = self._byKey[name] or {}
	self._byKey[name] = bucket
	for binding, object in pairs(bucket) do
		local remaining = self._blend or (binding.tween and binding.duration or 0)
		if typeof(value)~="Color3" and type(value)~="number" then remaining=0 end
		transition(self,object,binding.property,binding,remaining)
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
end

return Theme
