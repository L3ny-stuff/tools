local Effects = require(script.Parent.Parent.Modules.Effects)
local Validate = require(script.Parent.Parent.Modules.Validate)
local Toggle = {}
local Variants = require(script.Parent.Parent.Modules.Variants)

-- Both flat add-on rows and named groups are supported. Ignore empty groups.
local function groupsFor(options)
	local groups = {}
	local items = options.addons
	if items == nil then items = options.popup end
	if type(items) ~= "table" then return groups end
	local flat
	for _, item in ipairs(items) do
		if type(item) == "table" and item.kind then
			if not flat then
				flat = {text = options.text, rows = {}}
				table.insert(groups, flat)
			end
			table.insert(flat.rows, item)
		elseif type(item) == "table" and type(item.rows) == "table" and #item.rows > 0 then
			table.insert(groups, {text = item.text or options.text, rows = table.clone(item.rows)})
		end
	end
	return groups
end

local View = require(script.Parent.Parent.Views.Toggle)

function Toggle.create(window, section, options, family)
	Validate.options(options,"Toggle",true)
	Validate.expect(options.style == nil or options.style == "Checkbox" or options.style == "Switch", options.text, "choose Checkbox or Switch")
	options=Variants.restore(section,options,family or "Toggle")
	local style = family or options.style
	local index = options.type
	if not style and index==nil then index=window.types.Toggle end
	if not style then
		local defaults = Variants.projectDefaults
		local onlyCheckbox = defaults.Checkbox and not defaults.Switch and not window.types.Switch
		style = (index ~= nil or onlyCheckbox) and "Checkbox" or window.design.ToggleStyle
	end
	if index==nil and not options.style then index=window.types[style] end
	if index==nil and family then index=1 end
	Variants.check(style,index)
	local renderer=require(script.Parent.Parent.Modules.Renderer).resolve(window,options,style,View,"Toggle")
	local Control = section:row(options, 22, "Toggle")
	Control.type, Control.animation = index, Effects.resolve(window,options,index)
	Control.addons = section.depth == 1 and groupsFor(options) or {}

	Control.style = style
	Control.view = renderer.mount(window, Control, options, Control.style)
	local function attachButton()
		if not Control.more and #Control.addons > 0 then Control.view:more() end
	end
	local function register(group, index, row)
		if not Control.addonMenu then Control.addonMenu = require(script.Parent.Addons).new(window, Control) end
		local inline = row.kind == "ColorPicker" and row.inline == true
		if inline then Validate.expect(not Control.inlineSwatch, Control.id, "only one inline swatch fits beside a toggle") end
		local picker = Control.addonMenu:add(group, index, row)
		if inline then Control.view:swatch(picker) end
	end
	for i, group in ipairs(Control.addons) do
		for _, row in ipairs(group.rows) do register(group, i, row) end
	end
	function Control:getAddon(id, index)
		local group = self.addonMenu and self.addonMenu.groups[index or 1]
		return group and group.controls[id]
	end
	attachButton()

	-- Add an option later without mutating the definition shared by other pages.
	function Control:addAddon(row)
		assert(section.depth == 1, "Add options to a top-level toggle")
		assert(type(row) == "table" and row.kind and (row.text or row.id or row.flag), "Expected a control definition")
		if #self.addons == 0 then self.addons[1] = {text = options.text, rows = {}} end
		register(self.addons[#self.addons], #self.addons, row)
		table.insert(self.addons[#self.addons].rows, row)
		attachButton()
		self.view:reserve()
		return self
	end

	-- Each method returns the toggle so calls can be chained.
	local function add(kind, config)
		local row = table.clone(config)
		row.kind = kind
		return Control:addAddon(row)
	end
	function Control:createRangeSlider(config) return add("RangeSlider", config) end
	function Control:createSlider(config) return add("Slider", config) end
	function Control:createToggle(config) return add("Toggle", config) end
	function Control:createDropdown(config) return add("Dropdown", config) end
	function Control:createPicker(config) return add("ColorPicker", config) end
	function Control:createButton(config) return add("Action", config) end
	local function actions(self, kind, config)
		local row = table.clone(config)
		if kind=="ButtonColumns" then row.columns = config.columns or config else row.buttons = config.buttons or config end
		local group = self.addons[#self.addons]
		row.text = row.text or "Buttons " .. (group and #group.rows + 1 or 1)
		return add(kind, row)
	end
	function Control:createButtons(config) return actions(self, "Buttons", config) end
	function Control:createButtonColumn(config) return actions(self, "ButtonColumn", config) end
	function Control:createButtonColumns(config) return actions(self, "ButtonColumns", config) end
	function Control:createButtonRows(rows)
		for _, row in ipairs(rows) do self:createButtons(row) end
		return self
	end
	function Control:createTextArea(config) return add("TextArea", config) end
	function Control:createKeybind(config) return add("Keybind", config) end

	function Control:updateState(data, silent)
		local on = data.state == true
		-- A profile still fires callbacks even when the visual state is unchanged.
		if not window.restoring or self.value~=on then self.view:paint(on, silent) end
		if self.hasBranch then self.owner.layoutHeight = nil end
		self:commit(on, silent)
		if self.hasBranch and window.active and not window.pageBuild then window:layout() end
	end
	function Control:getState() return self.value end
	function Control:set(value, silent)
		Validate.expect(type(value)=="boolean",self.id..":set","expected true or false")
		self:updateState({state=value},silent)
	end
	Control:updateState(options, true)
	function Control:press()
		local target = not Control.value
		Control:request(target, function() Control:set(target) end)
	end
	local function toggle() Control:press() end
	Control.view:connect(toggle)
	return Control
end

return Toggle
