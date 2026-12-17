-- A single, full-width page. Filtering reuses the search in the title bar.
local Profiles = {}
local offset = UDim2.fromOffset

function Profiles.create(window, parent)
	local UI, manager = window.UI, window.SaveManager
	local Root = UI:box(parent, "Profiles", 11, 1, UI:span(23), 1)
	local Page = {root = Root}
	local byName, expanded, confirm, editing, query = false, nil, nil, nil, ""
	local draw

	local function panel(name, y, height)
		local frame = UI:box(Root, name, 0, y, UI:span(), height, "Section", 11)
		UI:outline(frame)
		UI:shadow(frame, 3)
		window.Theme:bind(frame, {BackgroundTransparency = "SectionTransparency"})
		return frame
	end
	local function action(parent, title, x, y, width, callback, primary)
		local button = UI:text(parent, title, title, x, y, width, 26, "PrimaryTextColor", true, 12, "TextButton")
		UI:make("UICorner", button, {CornerRadius = UDim.new(0, 6)})
		window.Theme:bind(button, {
			BackgroundColor3 = primary and "PrimaryColor" or "Control",
			TextColor3 = primary and "Control" or "PrimaryTextColor",
		})
		button.BackgroundTransparency = 0
		UI:hover(button, button)
		button.Activated:Connect(callback)
		return button
	end
	local function input(parent, name, placeholder, x, y, width)
		local box = UI:box(parent, name, x, y, width, 26, "Control", 6)
		local field = UI:text(box, "Input", "", 8, 0, UI:span(16), 26, "PrimaryTextColor", false, 12, "TextBox")
		field.PlaceholderText = placeholder
		field.TextTruncate = Enum.TextTruncate.None
		window.Theme:bind(field, {PlaceholderColor3 = "SecondaryTextColor"})
		return field
	end
	local Toolbar = panel("Toolbar", 0, 74)
	local Name = input(Toolbar, "ProfileName", "Profile name", 10, 10, UI:span(162))
	local Status = UI:text(Root, "Status", "", 2, 76, UI:span(4), 30, nil, nil, nil, nil, "Profiles")
	local Editor = panel("JSON", 105, 78)
	local JSON = input(Editor, "Data", "Paste Leny JSON", 10, 9, UI:span(20))
	Editor.Visible = false
	local function run(callback, message)
		if manager.saving then return end
		local ok, reason = pcall(callback)
		if not ok then Status.Text = tostring(reason) return end
		expanded, confirm, editing = nil, nil, nil
		Editor.Visible = false
		Status.Text = message .. (manager.store and "" or "  ·  Session only")
		draw()
	end
	local function create()
		run(function()
			if editing then manager:rename(editing, Name.Text) else manager:save(Name.Text) end
			Name.Text = ""
		end, editing and "Renamed profile" or "Saved current settings")
	end
	local Create = action(Toolbar, "Create", UI:span(144), 10, 68, create, true)
	Name.FocusLost:Connect(function(enter) if enter then create() end end)
	local Apply = action(Editor, "Import", UI:span(84), 42, 74, function()
		run(function() manager:import(JSON.Text) end, "Imported. Select Load to apply.")
	end)
	action(Editor, "Close", 10, 42, 56, function()
		Editor.Visible = false
		Status.Text = ""
		draw()
	end)
	local exporting, withDesign
	local function selectJSON()
		JSON:CaptureFocus()
		JSON.CursorPosition, JSON.SelectionStart = (utf8.len(JSON.Text) or 0) + 1, 1
	end
	local Design
	Design = action(Editor, "Include design", UI:span(142), 42, 132, function()
		if not exporting then return end
		withDesign = not withDesign
		JSON.Text = manager:export(exporting, withDesign)
		Design.Text = withDesign and "Values only" or "Include design"
		selectJSON()
	end)
	local function showJSON(name)
		expanded, confirm, editing = nil, nil, nil
		Editor.Visible = true
		exporting = name
		withDesign = name and manager.profiles[name:lower()].design ~= nil
		Design.Visible = name ~= nil
		Design.Text = withDesign and "Values only" or "Include design"
		JSON.Text = name and manager:export(name) or ""
		JSON.TextEditable = not name
		Apply.Visible = not name
		Status.Text = name and "Copy the selected JSON to keep this profile" or "Import a profile"
		draw()
		selectJSON()
	end
	local Import = action(Toolbar, "Import", UI:span(70), 10, 60, function()
		if editing then
			editing, Name.Text = nil, ""
			draw()
		else
			showJSON()
		end
	end)
	local Include = action(Toolbar, "Include theme", 10, 42, 116, function()
		manager.includeTheme = not manager.includeTheme
		draw()
	end)
	local Sort = action(Toolbar, "Recent", UI:span(88), 42, 78, function()
		byName = not byName
		draw()
	end)
	local List = UI:box(Root, "List", 0, 106, UI:span(), 0)
	local function addRow(profile, y)
		local name = profile.name
		local open, active = expanded == name, manager.active == name
		local auto = manager.autoload == name
		local height = open and (confirm and 100 or 133) or 60
		local Row = UI:box(List, name, 0, y, UI:span(), height, "Section", 10)
		UI:outline(Row, active and "PrimaryColor" or "Line")
		window.Theme:bind(Row, {BackgroundTransparency = "SectionTransparency"})
		UI:box(Row, "Stripe", 10, 15, 3, 30, active and "PrimaryColor" or "Muted", 2)
		UI:caption(Row, "Name", name, 22, 9, UI:span(134), 20, "PrimaryTextColor", nil, nil, "Profiles")
		UI:text(Row, "Modified", auto and "✓  Autoload" or os.date("%b %d  ·  %H:%M", profile.modified), 22, 31, UI:span(134), 18, nil, nil, nil, nil, "Profiles")
		action(Row, "…", UI:span(104), 17, 28, function()
			expanded = not open and name or nil
			confirm = nil
			draw()
		end)
		action(Row, "Load", UI:span(68), 17, 58, function()
			run(function() manager:load(name) end, "Loaded " .. name)
		end, active)
		if not open then return height end
		if confirm then
			UI:text(Row, "Question", "Delete?", 10, 62, UI:span(154), 26, nil, nil, nil, nil, "Profiles")
			action(Row, "Cancel", UI:span(142), 62, 62, function() confirm = nil draw() end)
			action(Row, "Delete", UI:span(74), 62, 64, function()
				run(function() manager:remove(name) end, "Deleted " .. name)
			end)
		else
			local function item(index, title, callback)
				local x = index * 0.25
				local button = action(Row, title, UDim.new(x, 8 - 12*x), 62, UDim.new(0.25, -7), callback)
				button.TextSize = 11
			end
			item(0, "Save", function()
				run(function() manager:save(name, true) end, "Updated " .. name)
			end)
			item(1, "Rename", function()
				expanded, editing = nil, name
				Name.Text, Editor.Visible = name, false
				window.content.CanvasPosition = Vector2.zero
				draw()
				Name:CaptureFocus()
			end)
			item(2, "Export", function()
				window.content.CanvasPosition = Vector2.zero
				showJSON(name)
			end)
			item(3, "Delete", function() confirm = true draw() end)
			action(Row, auto and "✓  Disable autoload" or "Set as autoload", 8, 95, UI:span(16), function()
				run(function()
					if auto then manager:clearAutoload() else manager:setAutoload(name) end
				end, auto and "Autoload disabled" or "Autoload set to " .. name)
			end)
		end
		return height
	end

	draw = function()
		Create.Text = editing and "Rename" or "Create"
		Import.Text = editing and "Cancel" or "Import"
		Include.Text = manager.includeTheme and "✓  Include theme" or "Include theme"
		Sort.Text = byName and "Name A–Z" or "Recent ↓"
		List:ClearAllChildren()
		local y = 0
		for _, profile in ipairs(manager:list(byName)) do
			if profile.name:lower():find(query, 1, true) then y += addRow(profile, y) + 8 end
		end
		if y == 0 then
			local text = query == "" and "No saved profiles" or "No matching profiles"
			UI:text(List, "Empty", text, 0, 0, UI:span(), 58, nil, true, nil, nil, "Profiles")
			y = 58
		end
		if Status.Text == "" then
			Status.Text = manager.storageError or manager.notice or (manager.store and (manager.store.label or "Saved profiles") or "Session only  ·  No storage connected")
		end
		local top = Editor.Visible and 193 or 106
		List.Position, List.Size = offset(0, top), UDim2.new(1, 0, 0, y)
		Root.Size = UDim2.new(1, -23, 0, top + y)
		if window.active == Page then window.content.CanvasSize = offset(0, top + y + 12) end
	end
	function Page:layout(filter)
		window.empty.Visible = false
		if query == filter and not self.refresh then return end
		if query ~= filter then expanded, confirm = nil, nil end
		self.refresh, query = false, filter
		draw()
	end
	return Page
end

return Profiles
