local Effects = require(script.Parent.Parent.Modules.Effects)
local Variants = require(script.Parent.Parent.Modules.Variants)
local Skins = require(script.Parent.Parent.Views.Skins)
local Notification = require(script.Parent.Notification)
local Buttons = require(script.Parent.Buttons)
local Validate = require(script.Parent.Parent.Modules.Validate)
local Button = {}

function Button.create(self, options)
	Validate.options(options,"createButton")
	if options.buttons or options[1] then return self:createButtons(options) end
	Validate.expect(type(options.callback)=="function","Button ["..tostring(options.text).."]","provide callback = function() ... end")
	options=Variants.restore(self,options,"Button")
	local index = Variants.get(self.window,options,"Button")
	local renderer=require(script.Parent.Parent.Modules.Renderer).resolve(self.window,options,"Button",Skins)
	local handle = self:row(options, self.window.design.ButtonHeight or Buttons.height, "Action")
	handle.type,handle.animation = index, Effects.resolve(self.window,options,index)
	handle.isButton = true
	local UI = self.window.UI
	local Background = renderer.button(UI,handle,options,index)
	local sectionWindow = self.window
	function handle:press(...)
		local args = table.pack(...)
		handle:request(nil, function()
			Validate.call("Button ["..handle.id.."]",options.callback,table.unpack(args, 1, args.n))
			Notification.control(sectionWindow, handle)
		end)
	end
	Background.Activated:Connect(function(...) handle:press(...) end)
	return handle
end

return Button
