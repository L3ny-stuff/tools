local Validate = require(script.Parent.Parent.Modules.Validate)
-- Editable multiline content. A profile keeps the user's text, never focus or caret state.
local TextArea = {}

function TextArea.create(window, section, options)
	local UI = window.UI
	Validate.options(options,"TextArea",true)
	if options.height~=nil then Validate.number(options.height,options.text..".height") end
	if options.maxLength~=nil then Validate.number(options.maxLength,options.text..".maxLength") end
	Validate.expect(options.default==nil or type(options.default)=="string",options.text,"default must be text")
	local height = math.clamp(options.height or 96,52,320)
	local row = section:row(options,height+26,"TextArea")
	UI:caption(row.root,"Title",options.text,0,0,UI:span(),20)
	local box = UI:box(row.root,"Background",0,26,UI:span(),height,"Control",6,nil,"inputs")
	local scroll = UI:box(box,"Scroll",6,5,UI:span(12),height-10,nil,nil,"ScrollingFrame")
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ClipsDescendants,scroll.ScrollBarThickness = true,3
	window.Theme:bind(scroll,{ScrollBarImageColor3="Muted"})
	local field = UI:text(scroll,"Input","",2,0,UI:span(8),height-10,"PrimaryTextColor",false,12,"TextBox","Values")
	field.MultiLine,field.TextWrapped,field.TextEditable = true,true,true
	field.AutomaticSize,field.TextYAlignment = Enum.AutomaticSize.Y,Enum.TextYAlignment.Top
	field.TextTruncate,field.PlaceholderText = Enum.TextTruncate.None,options.placeholder or ""
	window.Theme:bind(field,{PlaceholderColor3="Muted"})
	local limit = math.floor(math.clamp(options.maxLength or 2048,1,16384))
	row.input = field
	function row:set(value,silent)
		Validate.expect(type(value)=="string",self.id..":set","expected text")
		local cut = utf8.offset(value,limit+1)
		if cut then value=string.sub(value,1,cut-1) end
		self:commit(value,silent)
		if field.Text~=value then field.Text=value end
	end
	function row:getValue() return self.value end
	row:set(options.default or "",true)
	field:GetPropertyChangedSignal("Text"):Connect(function()
		if row.value~=field.Text then row:set(field.Text) end
	end)
	field:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if field:IsFocused() and field.CursorPosition>=#field.Text then
			scroll.CanvasPosition=Vector2.new(0,math.max(0,scroll.AbsoluteCanvasSize.Y-scroll.AbsoluteSize.Y))
		end
	end)
	return row
end

return TextArea
