-- Animate the text inside its assigned rectangle. Header layout and drag
-- handles never follow the motion, even when the title moves to the rail.
local Options = require(script.Parent.Parent.Modules.OverlayOptions)
local RunService = game:GetService("RunService")
local TitleMotion = {}

function TitleMotion.attach(window, options)
	local label = window.title
	local clock, pad, shine
	local function stop()
		if clock then clock:Disconnect() clock=nil end
		if pad then pad:Destroy() pad=nil end
		if shine then shine:Destroy() shine=nil end
	end
	function window:setTitleEffect(effect)
		assert(table.find(Options.effects,effect),"Unknown title effect")
		if self.titleEffect==effect then return end
		self.titleEffect=effect
		if self.titleChoice then self.titleChoice:set(effect,true) end
		self.SaveManager:changed()
		stop()
		if effect=="Still" then return end
		if effect~="Glimmer" then pad=self.UI:make("UIPadding",label,{Name="Baseline"}) end
		if effect~="Wave" then
			shine=self.UI:make("UIGradient",label,{Name="Sweep",Color=ColorSequence.new({
				ColorSequenceKeypoint.new(0,Color3.fromRGB(164,177,206)),
				ColorSequenceKeypoint.new(.5,Color3.new(1,1,1)),
				ColorSequenceKeypoint.new(1,Color3.fromRGB(164,177,206)),
			})})
		end
		local elapsed=0
		local paused=false
		clock=RunService.RenderStepped:Connect(function(dt)
			if self.hidden or not label.Visible then return end
			local inactive=self.UI.Motion:duration(1)==0 or label.TextWrapped
			if paused and inactive then return end
			paused=inactive
			elapsed+=dt
			if pad then
				local dy=inactive and 0 or math.round(2*math.sin(elapsed*4))
				pad.PaddingTop=UDim.new(0,dy)
				pad.PaddingBottom=UDim.new(0,-dy)
			end
			if shine then
				local glyphs=label:FindFirstChild("Glyphs")
				shine.Parent=glyphs and glyphs.Visible and glyphs or label
				shine.Enabled=not inactive and (shine.Parent~=label or not (label:FindFirstChild("GlyphMask") and label.GlyphMask.Enabled))
				shine.Offset=Vector2.new((elapsed*.75)%2-1,0)
			end
		end)
	end
	window:setTitleEffect(options.titleEffect or "Still")
	return stop
end
return TitleMotion
