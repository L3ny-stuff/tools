-- Construct each toggle's controls once. Only their floating panel is temporary.
-- A closed add-on keeps its flag, default, save value and callback.
local Section = require(script.Parent.Section)
local Popup = require(script.Parent.Popup)
local Addons = {}
local offset = UDim2.fromOffset

function Addons.new(window, owner)
	local UI = window.UI
	local body = UI:box(window.root, "Addons/" .. owner.id, 0, 0, 261, 1, nil, nil, "ScrollingFrame")
	body.Visible = false
	body.ScrollBarThickness = 2
	window.Theme:bind(body, {ScrollBarImageColor3 = "Muted"})
	local menu = {groups = {}, height = 0}
	if window.pageBuild then
		-- The body is parented to the window, outside the page being rolled back.
		table.insert(window.pageBuild.undo, function() body:Destroy() end)
	end

	local function reflow()
		if not body.Parent then return end
		menu.height = Section.layoutPopup(menu.groups)
		if not body.Parent then return end -- text measurement can yield
		body.CanvasSize = offset(0, menu.height)
		if window.addonBody == body and menu.anchor and menu.anchor.Parent then
			local height = math.min(menu.height, window.sizeY - 20)
			body.Size = offset(261, height)
			Popup.place(window, body.Parent, menu.anchor, 261, height)
		end
	end

	function menu:add(group, index, options)
		local entry = self.groups[index]
		if not entry then
			local divider
			if self.height > 0 then
				divider = UI:box(body, "Divider", 12, self.height, 237, 1, "Divider")
				self.height += 2
			end
			local prefix = "Addons/" .. owner.id .. "/" .. index .. "/" .. group.text
			local section = setmetatable({
				window = window, root = body, width = 237, rows = {}, depth = 2, id = prefix, reflow = reflow,
			}, Section)
			entry = {section = section, controls = {}, divider = divider}
			self.groups[index] = entry
			entry.heading = UI:text(body, "Title", group.text, 12, self.height + 9, 237, 20, "PrimaryTextColor", nil, nil, nil, "Section titles", true)
			self.height += 38
		end
		local spec = table.clone(options)
		local key = assert(spec.id or spec.flag or spec.text, "Give the add-on a name or ID")
		assert(not entry.controls[key], "Duplicate add-on " .. key)
		-- IDs are local to this toggle. An explicit flag is globally addressable.
		spec.id = spec.flag or (entry.section.id .. "/" .. key)
		local control = window:addControl(entry.section, spec)
		local row = entry.section.rows[#entry.section.rows]
		entry.controls[key] = control
		self.height = entry.section:placePopupRow(row, self.height)
		body.CanvasSize = offset(0, self.height)
		if window.addonBody == body then reflow() end
		if row.save and not row.themeKey then
			row.addon = true
			if window.pageBuild then
				table.insert(window.pageBuild.addons, row)
			else
				window.SaveManager:restore(row)
			end
		end
		return control
	end

	function menu:open(anchor)
		-- A closed menu may have missed a change of font or scale.
		reflow()
		local height = math.min(self.height, window.sizeY - 20)
		local panel = Popup.open(window, anchor, 261, height, 1)
		body.Size, body.Parent, body.Visible = offset(261, height), panel, true
		self.anchor = anchor
		window.addonBody, window.reflowMenu = body, reflow
		return panel
	end
	return menu
end

return Addons
