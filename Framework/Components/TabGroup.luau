-- A named group shares its page callbacks between the side list and the
-- horizontal menu. Opening a menu never changes the saved folded state.
local Dock = require(script.Parent.Dock)
local Popup = require(script.Parent.Popup)
local icon = require(script.Parent.Parent.Modules.Icons)
local PageTabs=require(script.Parent.Parent.Modules.PageTabs)
local TabGroup = {}
local offset = UDim2.fromOffset

local function openMenu(window, group)
	local UI, theme = window.UI, window.Theme
	local width, step = 196, 34
	local total = #group.items * step
	local height = math.min(total, 7 * step)
	local panel = Popup.open(window, group.button, width, height + 12, 1, "Window", window.pageTabs and "Top" or Dock.edge(window))
	local list = UI:box(panel, "List", 6, 6, width - 12, height, nil, nil, "ScrollingFrame")
	list.CanvasSize, list.ClipsDescendants = offset(0, total), true
	list.ScrollBarThickness = total > height and 2 or 0
	theme:bind(list, {ScrollBarImageColor3 = "Muted"})

	for i, item in ipairs(group.items) do
		local active = item.name == group.selected
		local y = (i - 1) * step
		local row = UI:box(list, item.name, 0, y, UI:span(4), step - 2, active and "TabOnColor" or "Selected", 7, "TextButton")
		UI:caption(row, "Title", item.name, 10, 0, UI:span(40), step - 2,
			active and "PrimaryTextColor" or "SecondaryTextColor", false, row, "Tabs")
		UI.surfaces:attach(row,"subtabs",nil,active)
		if active then
			theme:bind(row, {BackgroundTransparency = "TabOnTransparency"})
			UI:text(row, "Check", "✓", UI:span(28), 0, 22, step - 2, "PrimaryColor", true, 14, nil, "Tabs")
			list.CanvasPosition = Vector2.new(0, math.clamp(y - step, 0, total - height))
		else
			row.BackgroundTransparency = 1
			row.MouseEnter:Connect(function() UI.Motion:play(row, 0.12, {BackgroundTransparency = 0.4}) end)
			row.MouseLeave:Connect(function() UI.Motion:play(row, 0.14, {BackgroundTransparency = 1}) end)
		end
		row.Activated:Connect(item.select)
	end
	return panel
end

function TabGroup.create(window, name, key, folded)
	local UI = window.UI
	local button = UI:box(window.sidebar, "Category", 0, 0, UI:span(), 22, "TabOnColor", 8, "TextButton")
	button.BackgroundTransparency = 1
	local label = UI:text(button, "Title", name, 0, 0, UI:span(), 22, "PrimaryTextColor", false, 14, nil, key and "Tabs" or "Tab groups", true)
	local group = {heading = true, name = name, button = button, label = label, items = {}}
	-- Static headings, such as Profiles, have no expandable children.
	if not key then return group end
	local arrow = icon(UI, button, "chevron", "SecondaryTextColor")
	local panel
	local function rotate()
		local angle = folded[key] and -90 or 0
		if (window.horizontal or window.pageTabs) and not PageTabs.selector(window) then
			local up = not window.pageTabs and Dock.edge(window) == "Bottom"
			angle = up ~= (panel ~= nil) and 180 or 0
		end
		UI.Motion:play(arrow, 0.16, {Rotation = angle})
	end

	function group:refresh()
		local horizontal = (window.horizontal or window.pageTabs) and not PageTabs.selector(window)
		local inline=horizontal and self.inlineItems==true
		button.Visible=not inline
		if inline and panel and panel.Parent then Popup.close(window,1,true) end
		arrow.Position = UDim2.new(1, horizontal and -14 or -7, 0.5, 0)
		for _, item in ipairs(self.items) do
			item.button.Visible = inline or (not horizontal and not folded[key])
		end
		UI.surfaces:attach(button,"subtabs",window.pageTabs and window.header.subtabType==8 and 7 or nil,horizontal and self.selected~=nil or false)
		if horizontal then
			window.Theme:bind(button, {BackgroundTransparency = self.selected and "TabOnTransparency" or "TabOffTransparency"}, UI.Motion:duration(0.15))
		else
			window.Theme:unbind(button, "BackgroundTransparency")
			button.BackgroundTransparency = 1
		end
		PageTabs.row(window,button,label,horizontal and self.selected~=nil,true)
		rotate()
	end

	button.Activated:Connect(function()
		if PageTabs.selector(window) or not (window.horizontal or window.pageTabs) then
			folded[key] = not folded[key] or nil
			window.SaveManager:changed()
			Dock.list(window, true)
			return
		end
		if #group.items == 0 then return end
		local opened = openMenu(window, group)
		panel = opened
		rotate()
		opened.Destroying:Connect(function()
			if panel ~= opened then return end
			panel = nil
			if arrow.Parent then rotate() end
		end)
	end)
	return group
end

return TabGroup
