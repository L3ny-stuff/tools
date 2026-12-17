local Skins = require(script.Parent.Parent.Views.Skins)
local icon = require(script.Parent.Parent.Modules.Icons)
local View = {}

function View.mount(UI, Control, section, options)
	local stacked = Control.style == "Stacked"
	local Finishes=require(script.Parent.Finishes)
	local Row,n = Control.root,Finishes.base("Dropdown",Control.type)
	local h = UI.design.FieldHeight or 24
	local Label = UI:caption(Row, "TextLabel", options.text, 0, 0, UI:span(stacked and 0 or 141), stacked and 19 or h)
	local Box = UI:box(Row, "Box", UI:span(135), 0, 135, h, "Control", 5, "TextButton","dropdowns")
	local inset = n and Skins.field(UI,Box,n,h,true) or 8
	Finishes.apply(UI,Box,"Dropdown",Control.type)
	local TextButton = UI:caption(Box, "Selection", "", inset, 0, UI:span(inset+23), h, nil, false, Box, "Values")
	local Arrow = icon(UI, Box, n==11 and "apps" or (n==6 or n==7) and "arrow" or "chevron", n==1 and "Muted" or "PrimaryTextColor")
	Arrow.Position = UDim2.new(1, -13, 0.5, 0)
	UI:hover(Box, Box)
	function Control:fit(width)
		if stacked then
			Box.Size, Box.Position = UDim2.new(1,0,0,h), UDim2.fromOffset(0,21)
			return
		end
		local w = math.clamp(math.round(width * 0.55), 84, 135)
		if self.boxWidth == w then return end
		self.boxWidth = w
		Box.Size, Box.Position = UDim2.fromOffset(w, h), UDim2.new(1, -w, 0, 0)
		Label.Parent.Size = UDim2.new(1, -w - 7, 0, h)
	end
	Control:fit(section.width)
	function Control:setDockReadOnly(locked)
		self.readOnly = locked
		Box.Interactable, Arrow.Visible = not locked, not locked
		TextButton.Text = self.value .. (locked and " (locked)" or "")
	end
	return Box, TextButton, Arrow
end

return View
