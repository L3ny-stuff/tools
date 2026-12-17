local Effects = require(script.Parent.Parent.Modules.Effects)
local Variants = require(script.Parent.Parent.Modules.Variants)
local Skins = require(script.Parent.Parent.Views.Skins)
-- Display-only percentage. Profiles store the source control instead.
local Validate = require(script.Parent.Parent.Modules.Validate)
local Progress = {}

function Progress.create(window, section, options)
	Validate.options(options, "Progress", true)
	local initial = if options.default == nil then 0 else Validate.number(options.default, options.text)
	local spec = table.clone(options)
	spec.save = false
	options=Variants.restore(section,options,"Progress")
	local n = Variants.get(window,options,"Progress")
	local row = section:row(spec, 26, "Progress")
	row.type,row.animation=n,Effects.resolve(window,options,n)
	local Finishes=require(script.Parent.Parent.Views.Finishes)
	n=Finishes.base("Progress",n)
	local h = n and ({10,12,12,3,8,16,5,14})[n] or 10
	local ui = window.UI
	local track = ui:box(row.root, "Track", 0, 0, ui:span(48), h, "Control", 8)
	track.AnchorPoint, track.Position = Vector2.new(0, 0.5), UDim2.fromScale(0, 0.5)
	ui:outline(track)
	local fill = ui:box(track,"Fill",0,0,0,h,"PrimaryColor",8)
	if n==2 or n==5 or n==6 or n==8 then
		Skins.radius(track,1)
		Skins.radius(fill,1)
		Skins.segments(ui,track,n==2 and 10 or n==5 and 20 or n==6 and 6 or 14,n==6 and 5 or n==5 and 1 or 3,n==8 and 18 or 0)
	elseif n==3 then ui:gradient(fill,Color3.new(0.56,0.6,1),Color3.new(1,1,1))
	elseif n==7 then
		local runner=ui:box(fill,"Runner",0,0,11,11,"Handle",7)
		runner.AnchorPoint,runner.Position=Vector2.new(0.5,0.5),UDim2.fromScale(1,0.5)
	end
	window.Theme:bind(fill, {BackgroundTransparency = "AccentTransparency"})
	Finishes.apply(ui,track,"Progress",row.type)
	local label = ui:text(row.root, "Percent", "", ui:span(43), 0, 43, 26, "PrimaryTextColor", true, 13, nil, "Values", true)
	label.TextXAlignment = Enum.TextXAlignment.Right
	local tween
	function row:set(value,silent)
		self.value = math.clamp(Validate.number(value, self.id), 0, 100)
		if tween then tween:Cancel() end
		local duration = self.animation and not silent and Effects.time(ui,self.animation) or 0
		tween=ui.Motion:play(fill,duration,{Size=UDim2.fromScale(self.value/100,1)},Effects.curve(self.animation,true))
		-- Keep half steps visible without exposing floating-point noise.
		label.Text = tostring(math.round(self.value * 100) / 100) .. "%"
	end
	function row:getValue() return self.value end
	function row:style(height, opacity, color, showValue)
		height = math.clamp(Validate.number(height, self.id), 8, 24)
		opacity = math.clamp(Validate.number(opacity, self.id), 0, 1)
		Validate.expect(color == nil or typeof(color) == "Color3", self.id, "expected a Color3")
		Validate.expect(showValue == nil or type(showValue) == "boolean", self.id, "expected a boolean")
		track.Size = UDim2.new(1,showValue == false and 0 or -48,0,height)
		if color then
			window.Theme:unbind(fill, "BackgroundColor3")
			fill.BackgroundColor3 = color
		else
			window.Theme:bind(fill, {BackgroundColor3 = "PrimaryColor"})
		end
		window.Theme:unbind(fill, "BackgroundTransparency")
		fill.BackgroundTransparency = 1 - opacity
		label.Visible = showValue ~= false
	end
	row:set(initial,true)
	return row
end

return Progress
