-- Search is transient. Only the stable first-column value enters a profile.
local Validate = require(script.Parent.Parent.Modules.Validate)
local ListBox = {}
local offset = UDim2.fromOffset

function ListBox.create(window, section, options, kind)
	kind = kind or "ListBox"
	local sortable = kind == "DataTable"
	Validate.options(options, kind, true)
	Validate.expect(options.placeholder == nil or type(options.placeholder) == "string", options.text, "expected a placeholder string")
	Validate.expect(options.default == nil or type(options.default) == "string", options.text, "expected a string key")
	local columns = if options.columns == nil then {} else options.columns
	local source = options.values
	Validate.expect(type(source) == "table" and #source > 0, options.text, "supply a list of values")
	Validate.expect(type(columns) == "table" and #columns <= 4, options.text, "use at most four columns")
	if sortable then Validate.expect(#columns >= 2, options.text, "supply two to four column names") end
	columns = table.clone(columns)
	for _, title in ipairs(columns) do Validate.text(title, options.text) end
	local count = math.max(1, #columns)
	local records, index = {}, {}
	for i, value in ipairs(source) do
		local cells = type(value) == "string" and {value} or value
		Validate.expect(type(cells) == "table" and #cells == count, options.text, "wrong number of columns on row " .. i)
		for _, cell in ipairs(cells) do Validate.text(cell, options.text) end
		local key = cells[1]
		Validate.expect(not index[key], options.text, "duplicate item " .. key)
		index[key] = i
		records[i] = {ordinal = i, key = key, cells = table.clone(cells), search = table.concat(cells," "):lower()}
	end
	local function validate(value)
		Validate.expect(type(value) == "string" and (value == "" or index[value] ~= nil), options.id or options.text, "unknown list item " .. tostring(value))
	end
	validate(options.default or "")
	local UI, theme = window.UI, window.Theme
	local rows = if options.rows == nil then 4 else Validate.number(options.rows, options.text)
	Validate.expect(rows%1 == 0 and rows >= 2 and rows <= 14, options.text, "rows must be an integer from 2 to 14")
	local stride = 24
	local y = options.search == false and 0 or 27
	local header = #columns > 0 and 22 or 0
	local height = rows * stride + 4
	local row = section:row(options, y+height+header, kind)
	row.validateSelection = validate
	local function drawCells(parent, cells, key, clickable)
		local labels = {}
		for i, text in ipairs(cells) do
			local label = UI:text(parent, "Column" .. i, text, 0, 0, 0, stride, key, false, nil, clickable and "TextButton" or nil, "Menu items", true)
			label.Position = UDim2.new((i-1)/count, 6, 0, 0)
			label.Size = UDim2.new(1/count,-10,0,stride)
			labels[i] = label
		end
		return labels
	end
	if y > 0 then
		local field = UI:box(row.root, "Query", 0, 0, UI:span(), 22, "Control", 6)
		UI:outline(field)
		local search = UI:text(field, "Search", "", 6, 0, UI:span(30), 22, "PrimaryTextColor", false, nil, "TextBox", "Values")
		search.TextTruncate, search.PlaceholderText = Enum.TextTruncate.None, options.placeholder or "Search"
		theme:bind(search, {PlaceholderColor3 = "Muted"})
		local clear = UI:text(field, "Clear", "×", UI:span(22), 0, 22, 22, "Muted", true, nil, "TextButton")
		clear.Visible = false
		clear.Activated:Connect(function() search.Text = "" end)
		search:GetPropertyChangedSignal("Text"):Connect(function()
			clear.Visible = search.Text ~= ""
			if search.Text ~= row.query then row:filter(search.Text) end
		end)
		row.search = search
	end
	local body = UI:box(row.root, "Body", 0, y, UI:span(), height+header, "Control", 7)
	UI:outline(body)
	if header > 0 then
		local band = UI:box(body, "Headers", 0, 0, UI:span(), header, "TabOnColor")
		row.headers = drawCells(band, columns, "PrimaryTextColor", sortable)
		if sortable then
			for i, label in ipairs(row.headers) do
				label.Activated:Connect(function()
					row:sortBy(i, row.sortColumn == i and not row.descending)
				end)
			end
		end
		for i = 1, count-1 do UI:box(body, "Divider", UDim.new(i/count, 0), 0, 1, height+header, "Line") end
	end
	local list = UI:box(body, "Items", 0, header+2, UI:span(), height-4, nil, nil, "ScrollingFrame")
	list.ClipsDescendants, list.ScrollBarThickness = true, 3
	theme:bind(list, {ScrollBarImageColor3 = "Muted"})
	local empty = UI:text(list, "Empty", "No matches", 6, 0, UI:span(12), stride, "Muted")
	local function paint(item)
		local active = row.value == item.key
		item.button.BackgroundTransparency = active and 0.12 or item.hover and 0.55 or 1
		for _, label in ipairs(item.labels) do
			theme:bind(label, {TextColor3 = active and "PrimaryColor" or item.hover and "PrimaryTextColor" or "SecondaryTextColor"})
		end
	end
	for _, item in ipairs(records) do
		local b = UI:box(list, item.key, 0, 0, UI:span(3), stride, "Selected", nil, "TextButton")
		item.button, item.labels = b, drawCells(b, item.cells, "SecondaryTextColor")
		b.MouseEnter:Connect(function() item.hover = true paint(item) end)
		b.MouseLeave:Connect(function() item.hover = false paint(item) end)
		b.Activated:Connect(function() row:set(item.key) end)
		paint(item)
	end
	function row:filter(query)
		Validate.expect(type(query) == "string", self.id, "expected a search string")
		self.query = query
		if self.search and self.search.Text ~= query then self.search.Text = query end
		local term = query:lower()
		local visible = 0
		for _, item in ipairs(records) do
			local match = item.search:find(term, 1, true) ~= nil
			item.button.Visible = match
			if match then
				item.button.Position = offset(0, visible*stride)
				visible += 1
			end
		end
		empty.Visible = visible == 0
		list.CanvasSize, list.CanvasPosition = offset(0, visible*stride), Vector2.zero
		return visible
	end
	if sortable then
		-- Choose one comparison mode for the entire column. Mixing numeric
		-- and lexical comparisons within a sort violates transitivity.
		function row:sortBy(column, descending)
			Validate.expect(type(column) == "number" and columns[column] ~= nil, self.id, "unknown column index")
			Validate.expect(descending == nil or type(descending) == "boolean", self.id, "expected a boolean sort direction")
			local numeric = true
			for _, record in ipairs(records) do
				local n = tonumber(record.cells[column])
				if not n or not (math.abs(n) < math.huge) then numeric = false break end
			end
			for _, record in ipairs(records) do
				local value = record.cells[column]
				record.order = numeric and tonumber(value) or value:lower()
			end
			table.sort(records, function(a, b)
				if a.order == b.order then return a.ordinal < b.ordinal end
				if descending then return a.order > b.order end
				return a.order < b.order
			end)
			for i, record in ipairs(records) do index[record.key] = i end
			if self.save and (self.sortColumn ~= column or self.descending ~= (descending == true)) then window.SaveManager:changed() end
			self.sortColumn, self.descending = column, descending == true
			for i, label in ipairs(self.headers) do
				label.Text = columns[i] .. (i == column and (descending and " ↓" or " ↑") or "")
			end
			return self:filter(self.query)
		end
	end
	function row:set(value, silent)
		validate(value)
		local old = index[self.value]
		self.value = value
		if old then paint(records[old]) end
		if index[value] then paint(records[index[value]]) end
		self:commit(value, silent)
	end
	function row:getValue() return self.value end
	row:filter("")
	row:set(options.default or "", true)
	if sortable then
		function row:clearSort()
			table.sort(records, function(a, b) return a.ordinal < b.ordinal end)
			for i, record in ipairs(records) do index[record.key] = i end
			for i, label in ipairs(self.headers) do label.Text = columns[i] end
			if self.save and self.sortColumn then window.SaveManager:changed() end
			self.sortColumn, self.descending = nil, false
			return self:filter(self.query)
		end
		if row.save then
			require(script.Parent.Parent.Modules.ViewState).bind(window, "tableSort", row.id, row.root,
				function() return row.sortColumn and row.sortColumn * (row.descending and -1 or 1) end,
				function(value)
					if value and columns[math.abs(value)] then row:sortBy(math.abs(value), value < 0)
					else row:clearSort() end
				end)
		end
	end
	return row
end

return ListBox
