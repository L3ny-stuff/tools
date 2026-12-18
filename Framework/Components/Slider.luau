local Validate = require(script.Parent.Parent.Modules.Validate)
local Variants = require(script.Parent.Parent.Modules.Variants)
local State = require(script.Parent.Parent.Modules.SliderState)
local BaseView = require(script.Parent.Parent.Views.Slider)
local Slider = {}

function Slider.create(window, section, options)
	Validate.slider(options,false)
	options = table.clone(options)
	options=Variants.restore(section,options,"Slider")
	local n = Variants.get(window,options,"Slider")
	if not n and not options.style and window.design.SliderStyle=="Stacked" then n=Variants.primary(window,"Slider") end
	options.type = n
	n=require(script.Parent.Parent.Views.Finishes).base("Slider",n)
	options.style = n and (n==7 and "Meter" or n==8 and "Inline" or "Stacked") or options.style or window.design.SliderStyle
	local min, max = options.min or 0, options.max or 100
	local View=require(script.Parent.Parent.Modules.Renderer).resolve(window,options,"Slider",BaseView)
	local Control, Line, Fill, Drag, thumb = View.track(window, section, options, "Slider")
	local move = thumb("Circle")
	local display = View.field(window, Control.root, "Box", options,
		function() return Control.value end, function(value)
			value = State.snap(value, min, max, options.step)
			if value ~= Control.value then Control:updateValue({value = value, animate = true}) end
		end)

	function Control:updateValue(data, silent)
		local value = State.snap(tonumber(data.value) or min, min, max, options.step)
		local fraction = (value - min) / (max - min)
		self:paint(Fill, {Size = UDim2.new(fraction, 0, 1, 0)}, data.animate)
		move(fraction, data.animate)
		if self.showMeter then self:showMeter(value) end
		self:fit(self.trackWidth or section.width, display(value, self.showMeter and 36 or 0))
		self:commit(value, silent)
	end
	function Control:nudge(sign)
		local step = options.step or 1
		local target = self.value + sign * step
		if options.step and sign < 0 and self.value == max then
			target = min + (math.ceil((max-min)/step - 1e-10) - 1) * step
		end
		local n = State.snap(target, min, max, options.step)
		if n ~= self.value then self:updateValue({value = n, animate = true}) end
	end
	function Control:getValue() return self.value end
	function Control:set(value, silent)
		Validate.number(value,self.id..":set")
		self:updateValue({value = value,animate=self.animation~=nil and not silent}, silent)
	end
	Control:updateValue({value = options.default}, true)
	window.UI:drag(window, Drag, function(position)
		local ratio = window.UI:ratio(Line, position)
		local value = State.snap(min + ratio * (max - min), min, max, options.step)
		if value ~= Control.value then Control:updateValue({value = value}) end
	end)
	return Control
end

return Slider
