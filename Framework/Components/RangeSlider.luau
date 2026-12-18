local Validate = require(script.Parent.Parent.Modules.Validate)
local Variants = require(script.Parent.Parent.Modules.Variants)
local Slider = require(script.Parent.Parent.Modules.SliderState)
local BaseView = require(script.Parent.Parent.Views.Slider)
local RangeSlider = {}

function RangeSlider.create(window, section, options)
	Validate.slider(options,true)
	options = table.clone(options)
	options=Variants.restore(section,options,"RangeSlider")
	local n = Variants.get(window,options,"RangeSlider")
	if not n and not options.style and window.design.RangeSliderStyle=="Stacked" then n=Variants.primary(window,"RangeSlider") end
	options.type = n
	n=require(script.Parent.Parent.Views.Finishes).base("RangeSlider",n)
	options.style = n and (n==7 and "Meter" or n==8 and "Inline" or "Stacked") or options.style or window.design.RangeSliderStyle
	local min, max = options.min or 0, options.max or 100
	local View=require(script.Parent.Parent.Modules.Renderer).resolve(window,options,"RangeSlider",BaseView,"Slider")
	local Control, Line, Fill, Drag, thumb = View.track(window, section, options, "RangeSlider")
	local left, right = thumb("Low"), thumb("High")
	local function change(index, n, animate)
		local low, high = Control.value[1], Control.value[2]
		if index == 1 then low = math.min(n, high) else high = math.max(n, low) end
		low = Slider.snap(low, min, max, options.step)
		high = Slider.snap(high, min, max, options.step)
		if low == Control.value[1] and high == Control.value[2] then return end
		Control:updateValue({value = {low, high}, animate = animate})
	end
	local function field(name, index)
		return View.field(window, Control.root, name, options,
			function() return Control.value[index] end, function(n) change(index, n, true) end)
	end
	local lower, upper = field("Minimum", 1), field("Maximum", 2)

	function Control:updateValue(data, silent)
		local pair = type(data.value) == "table" and data.value or {}
		local low = Slider.snap(tonumber(pair[1]) or min, min, max, options.step)
		local high = Slider.snap(tonumber(pair[2]) or max, min, max, options.step)
		if low > high then low, high = high, low end
		local a, b = (low - min) / (max - min), (high - min) / (max - min)
		-- Use the same duration on both thumbs and the fill, even on a quick reversal.
		self:paint(Fill, {Position = UDim2.fromScale(a, 0), Size = UDim2.fromScale(b - a, 1)}, data.animate)
		left(a, data.animate)
		right(b, data.animate)
		if self.showMeter then self:showMeter(low,high) end
		self:fit(self.trackWidth or section.width, lower(low, upper(high, 0)))
		self:commit({low, high}, silent)
	end
	function Control:getValue() return table.clone(self.value) end
	function Control:set(value, silent)
		Validate.pair(value,self.id..":set")
		self:updateValue({value = value,animate=self.animation~=nil and not silent}, silent)
	end
	Control:updateValue({value = options.default}, true)

	-- Lock to one endpoint for the gesture. Coincident thumbs can split either way.
	window.UI:drag(window, Drag, function(position)
		local gesture = window.drag
		local ratio = window.UI:ratio(Line, position)
		local n = min + ratio * (max - min)
		if not gesture.endpoint then
			local low, high = Control.value[1], Control.value[2]
			if low == high and Slider.snap(n, min, max, options.step) == low then return end
			gesture.endpoint = n < (low + high) / 2 and 1 or 2
		end
		change(gesture.endpoint, n)
	end)
	return Control
end

return RangeSlider
