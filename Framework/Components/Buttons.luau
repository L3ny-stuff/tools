-- One section entry owns a row, a vertical stack or several side-by-side stacks.
-- Child controls retain stable IDs and indices even when a filter hides siblings.
local Validate = require(script.Parent.Parent.Modules.Validate)
local Spacing = require(script.Parent.Parent.Modules.Spacing)
local Variants = require(script.Parent.Parent.Modules.Variants)
local Buttons = {height = 25}

local function press(self, index, ...)
	local button = assert(self.buttons[index], "Unknown button index")
	return button:press(...)
end

local function visibleCount(group)
	local count = 0
	for _, button in ipairs(group.buttons) do
		if button.root.Visible then count += 1 end
	end
	return count
end

local function layout(self, available)
	local gap, height = self.gap, self.buttonHeight
	local width, depth = 0, 0
	if self.columns then
		for _, column in ipairs(self.columns) do
			column.visibleCount = visibleCount(column)
			if column.visibleCount > 0 then width += 1 end
			depth = math.max(depth, column.visibleCount)
		end
	else
		local count = visibleCount(self)
		width, depth = self.vertical and 1 or count, self.vertical and count or 1
	end
	local x, y, index, size = 0, 0, 0, height
	local win=self.owner.window
	self.available=available or self.available or self.owner.width or 220
	local cell=(self.available+gap)/math.max(1,width)-gap
	for _, button in ipairs(self.buttons) do
		if button.root.Visible then
			local l,r,t,b=Spacing.edges(win,button,cell,32)
			button.root.Position = UDim2.new(x/width, x*gap/width+l, 0, y+t)
			button.root.Size = UDim2.new(1/width, -gap*(width-1)/width-l-r, 0, height)
			index+=1
			y+=t+height+b
			size=math.max(size,y)
			if index == (self.columns and button.column.visibleCount or depth) then
				x, y, index = x+1, 0, 0
			else y+=gap end
		end
	end
	if self.height ~= size then
		self.height = size
		self.root.Size = UDim2.new(self.root.Size.X, UDim.new(0, size))
		self.owner.layoutHeight = nil
	end
	return width > 0 and depth > 0
end

function Buttons.create(section, options, vertical, columns)
	Validate.options(options,"createButtons")
	Variants.check("Button",options.type)
	local items = options.buttons or options
	Validate.expect(type(items)=="table","createButtons","pass an array of actions")
	assert(#items > 0, "Expected at least one button")
	local labels = {}
	for i, item in ipairs(items) do
		Validate.options(item,"Button "..i,true)
		if item.padding~=nil then Spacing.padding(item.padding,true) end
		Validate.expect(not item.buttons and not item[1],"Button "..i,"expected a single action")
		Validate.expect(type(item.callback)=="function","Button "..i,"provide a callback for "..item.text)
		Variants.check("Button",item.type)
		labels[i] = assert(item.text, "Each button needs text")
	end
	local text = options.text or table.concat(labels, " / ")
	local rowId = options.id or options.flag or section.id .. "/Buttons/" .. (#section.rows + 1)
	-- Check the complete row before adding any of its controls.
	local reserved = {[rowId]=true}
	for i, item in ipairs(items) do
		local key = item.id or item.flag
		if not item.flag and (not item.id or section.depth>1) then key=rowId.."/"..(item.id or i) end
		Validate.expect(#key<=512, "Button "..i, "ID exceeds 512 bytes. Set a shorter flag.")
		Validate.expect(not reserved[key] and not section.window.Flags[key],"Button "..i.." in "..rowId,"duplicate id "..key)
		reserved[key]=true
	end
	local row = section:row({text = text, id = rowId, padding=options.padding, save = false}, section.window.design.ButtonHeight or Buttons.height, "Buttons")
	row.searchText = text .. " " .. table.concat(labels, " ")
	row.buttons = {}
	-- A local section keeps the children out of the vertical section layout.
	local parent = setmetatable({
		root = row.root, rows = {}, buttonGroup=row, window = section.window, id = row.id,
		depth = section.depth, width = section.width,
	}, getmetatable(section.host or section))
	row.gap, row.buttonHeight = section.window.design.ButtonGap or 6, row.height
	row.vertical, row.columns = vertical == true, columns
	row.layoutButtons, row.press, row.fit = layout, press, layout
	local index = 1
	for i, item in ipairs(items) do
		local spec = table.clone(item)
		spec.type = item.type or options.type
		if spec.animation==nil then spec.animation=options.animation end
		if not spec.flag and (not spec.id or section.depth > 1) then
			spec.id = row.id .. "/" .. (spec.id or i)
		end
		local button = parent:createButton(spec)
		row.buttons[i] = button
		if columns then
			local column = columns[index]
			row[index], button.column = column, column
			table.insert(column.buttons, button)
			if i == column.last then index += 1 end
		end
	end
	row:layoutButtons()
	return row
end

function Buttons.columns(section, options)
	Validate.options(options, "createButtonColumns")
	local groups = options.columns or options
	Validate.expect(type(groups)=="table" and #groups>0,"createButtonColumns","supply at least one column")
	local spec, columns = table.clone(options), {}
	spec.buttons = {}
	for i, group in ipairs(groups) do
		Validate.options(group, "Column "..i)
		Variants.check("Button", group.type)
		local items = group.buttons or group
		Validate.expect(type(items)=="table" and #items>0,"Column "..i,"supply at least one action")
		for _, item in ipairs(items) do
			Validate.options(item, "Column "..i, true)
			local copy = table.clone(item)
			copy.type = copy.type or group.type
			if copy.animation == nil then copy.animation = group.animation end
			table.insert(spec.buttons, copy)
		end
		columns[i] = {buttons={}, last=#spec.buttons, press=press}
	end
	return Buttons.create(section, spec, true, columns)
end

return Buttons
