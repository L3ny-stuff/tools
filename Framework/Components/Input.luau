local Effects = require(script.Parent.Parent.Modules.Effects)
local Variants = require(script.Parent.Parent.Modules.Variants)
local Skins = require(script.Parent.Parent.Views.Skins)
local Validate = require(script.Parent.Parent.Modules.Validate)
local Input = {}

function Input.create(window, section, options)
	Validate.options(options, "Input", true)
	Validate.expect(options.default == nil or type(options.default) == "string", options.text, "expected a string")
	Validate.expect(options.placeholder == nil or type(options.placeholder) == "string", options.text, "expected a placeholder string")
	local limit = if options.maxLength == nil then 128 else Validate.number(options.maxLength, options.text)
	Validate.expect(limit%1 == 0 and limit >= 1 and limit <= 4096, options.text, "maxLength must be an integer from 1 to 4096")
	local UI = window.UI
	options=Variants.restore(section,options,"Input")
	local n = Variants.get(window,options,"Input")
	local h = window.design.FieldHeight or 22
	local row = section:row(options, 19+h, "Input")
	row.type,row.animation=n,Effects.resolve(window,options,n)
	UI:caption(row.root, "Title", options.text, 0, 0, UI:span(), 17)
	local box = UI:box(row.root,"Field",0,19,UI:span(),h,"Control",6,nil,"inputs")
	local Finishes=require(script.Parent.Parent.Views.Finishes)
	n=Finishes.base("Input",n)
	local x = Skins.field(UI,box,n,h,false)
	Finishes.apply(UI,box,"Input",row.type)
	local input = UI:text(box,"Input","",x,0,UI:span(x+6),h,"PrimaryTextColor",false,nil,"TextBox","Values")
	input.MultiLine, input.ClearTextOnFocus = false, false
	input.TextTruncate = Enum.TextTruncate.None
	input.PlaceholderText = options.placeholder or ""
	window.Theme:bind(input, {PlaceholderColor3 = "Muted"})
	local line = box:FindFirstChildOfClass("UIStroke") or UI:outline(box)
	local idle = n==2 and "Inactive" or "Line"
	if n and n~=2 then line.Transparency=1 end
	input.Focused:Connect(function() line.Transparency=0 window.Theme:bind(line, {Color = "PrimaryColor"}, 0.1) end)
	input.FocusLost:Connect(function() if n and n~=2 then line.Transparency=1 end window.Theme:bind(line, {Color = idle}, 0.1) end)
	local feedback=Effects.attach(UI,box,row.animation)
	input.Focused:Connect(function() feedback(false) end)
	row.input = input
	function row:set(value, silent)
		Validate.expect(type(value) == "string", self.id, "expected a string")
		value = value:gsub("[\r\n]+", " ")
		local cut = utf8.offset(value, limit+1)
		if cut then value = value:sub(1, cut-1) end
		self.value = value
		if input.Text ~= value then input.Text = value end
		self:commit(value, silent)
	end
	function row:getValue() return self.value end
	row:set(options.default or "", true)
	input:GetPropertyChangedSignal("Text"):Connect(function()
		if input.Text ~= row.value then row:set(input.Text) end
	end)
	return row
end

return Input
