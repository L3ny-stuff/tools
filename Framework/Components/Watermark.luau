-- An optional independent overlay. Keep normalized coordinates so a saved
-- position survives resolution changes. The developer supplies the caption.
local Validate = require(script.Parent.Parent.Modules.Validate)
local Watermark = {}

function Watermark.attach(window, options)
	local ui, screen = window.UI, window.viewport
	local frame, label
	local text = options.watermarkText or options.title or options.name or "Leny"
	window.tagX, window.tagY = 0.985, 0.02

	local function bounds()
		return math.max(0, screen.AbsoluteSize.X - frame.AbsoluteSize.X),
			math.max(0, screen.AbsoluteSize.Y - frame.AbsoluteSize.Y)
	end
	local function place()
		local x, y = bounds()
		frame.Position = UDim2.fromOffset(math.round(x * window.tagX), math.round(y * window.tagY))
	end
	local function create()
		frame = ui:box(screen, "Watermark", 0, 0, 180, 34, "Section", 10, "TextButton")
		frame.ZIndex = 9
		ui:outline(frame)
		ui.surfaces:attach(frame,"panels",4)
		ui:box(frame, "Accent", 10, 9, 3, 16, "PrimaryColor", 2)
		label = ui:text(frame, "Title", text, 22, 0, ui:span(32), 34, "PrimaryTextColor", false, nil, nil, "Tabs", true)
		local start
		ui:drag(window, frame, function(point, origin)
			start = start or frame.Position
			local x, y = bounds()
			window.tagX = math.clamp((start.X.Offset + point.X - origin.X) / math.max(1, x), 0, 1)
			window.tagY = math.clamp((start.Y.Offset + point.Y - origin.Y) / math.max(1, y), 0, 1)
			place()
		end, nil, function() start = nil end)
		screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
		window.watermarkFrame = frame
	end
	function window:setWatermark(enabled, caption)
		Validate.expect(type(enabled) == "boolean", "setWatermark", "expected a boolean")
		if caption ~= nil then text = Validate.text(caption, "watermarkText") end
		if self.watermark ~= enabled then self.SaveManager:changed() end
		self.watermark = enabled
		if enabled and not frame then create() end
		if frame then
			label.Text, frame.Visible = text, enabled and not self.hidden
			place()
		end
	end
	window:setWatermark(options.watermark == true)
	if options.liveWatermark then
		local dt,frames=0,0
		local clock=game:GetService("RunService").RenderStepped:Connect(function(step)
			if not frame or not frame.Visible then return end
			dt+=step
			frames+=1
			if dt<.5 then return end
			frame.Size=UDim2.fromOffset(270,34)
			label.Text=string.format("%s    ·    %d fps    ·    %s",text,math.round(frames/dt),os.date("%H:%M"))
			dt,frames=0,0
			place()
		end)
		return clock
	end
end

return Watermark
