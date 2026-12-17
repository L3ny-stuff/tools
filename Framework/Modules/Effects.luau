-- Each effect owns only its feedback transform. Never move a hit target,
-- re-run callbacks, or let stale completion handlers commit state.
local Validate = require(script.Parent.Validate)
local Effects = {}
Effects.names = table.freeze({[0]="Instant","Ease","Spring","Pop","Bounce","Sweep","Turn"})
local easing = Enum.EasingStyle
local curves = {easing.Quart,easing.Back,easing.Exponential,easing.Bounce,easing.Sine,easing.Cubic}
local times = {0.17,0.28,0.13,0.33,0.23,0.22}
local starts = {0.93,0.78,0.68,0.82,0.96,0.88}

function Effects.check(n)
	if n~=nil then
		Validate.expect(type(n)=="number" and n%1==0 and n>=0 and n<=6,"animation","use an integer from 0 to 6")
	end
	return n
end
-- A row overrides the window. Otherwise cycle the six effects by design number.
-- Zero is an explicit instant transition and must remain a valid selection.
function Effects.resolve(window,options,n)
	if options.animation~=nil then return Effects.check(options.animation) end
	return window.animation or (n and (n-1)%6+1) or nil
end
function Effects.time(ui,n,exact)
	if not exact and n~=0 then n=ui.Motion.feedback or n end
	return ui.Motion:duration(n==0 and 0 or times[n] or 0.17)
end
function Effects.curve(n, bounded)
	-- Back overshoots endpoints and can invert an empty fill or a collapsed range.
	if bounded and n==2 then return easing.Quint end
	return curves[n] or easing.Quart
end

-- Anchored content only. Home is captured before the first animation.
function Effects.attach(ui,obj,n,customScale)
	if n==nil or n==0 then return function() end end
	local pos,rotation=obj.Position,obj.Rotation
	local scale,move,zoom
	return function(silent)
		local n=ui.Motion.feedback or n
		if move then move:Cancel() end
		if zoom then zoom:Cancel() end
		local seconds = silent and 0 or Effects.time(ui,n)
		obj.Position,obj.Rotation=pos,rotation
		if scale then scale.Scale=1 end
		if seconds==0 or not obj.Parent then return end
		if n==5 then
			obj.Position=pos+UDim2.fromOffset(-5,0)
			move=ui.Motion:play(obj,seconds,{Position=pos},curves[n])
		else
			if n==6 then
				obj.Rotation=rotation-24
				move=ui.Motion:play(obj,seconds,{Rotation=rotation},curves[n])
			end
			scale=scale or ui:make("UIScale",obj,{Name="VariantMotion"})
			scale.Scale=customScale or starts[n]
			zoom=ui.Motion:play(scale,seconds,{Scale=1},curves[n])
		end
	end
end

function Effects.panel(ui,panel,n)
	if n==nil then return end
	local reveal=panel.Reveal
	local fit=panel:GetAttribute("Fit")
	local seconds=Effects.time(ui,n,true)
	-- Use the fitted size as the destination even on a small screen.
	reveal.Scale=fit*(starts[n] or 1)
	if n==0 then
		reveal.Scale=fit
		panel.BackgroundTransparency=0
		return
	end
	ui.Motion:play(reveal,seconds,{Scale=fit},curves[n])
	if n==6 then
		panel.Rotation=-4
		ui.Motion:play(panel,seconds,{Rotation=0},curves[n])
	end
end
return table.freeze(Effects)
