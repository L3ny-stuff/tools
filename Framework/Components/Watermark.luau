-- Normalize position against the space left after measuring the caption.
local Validate = require(script.Parent.Parent.Modules.Validate)
local Options = require(script.Parent.Parent.Modules.OverlayOptions)
local Tabs = require(script.Parent.Parent.Views.PanelTabs)
local Watermark = {}

function Watermark.attach(window, options)
	local ui, screen = window.UI, window.viewport
	local frame, label, probe, accent, rim, corner, clock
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
	local function measure()
		if not frame or not frame.Parent then return end
		local classic = window.watermarkStyle == 1
		local pad = classic and 32 or 24
		local minWidth = classic and (#window.watermarkFields > 0 and 270 or 180) or 74
		probe.FontFace,probe.TextSize,probe.Text=label.FontFace,label.TextSize,label.Text
		local width = math.ceil(probe.TextBounds.X) + pad + 4
		local glyphs = label:FindFirstChild("Glyphs")
		if glyphs and glyphs.Visible then width = math.max(width,glyphs.Size.X.Offset + pad + 2) end
		width = math.min(math.max(width,minWidth),math.max(1,screen.AbsoluteSize.X-8))
		frame.Size = UDim2.fromOffset(width, classic and 34 or 28)
		place()
	end
	local function update(rate)
		if not frame then return end
		local parts = {text}
		for _, field in ipairs(window.watermarkFields) do
			local detail
			if field=="FPS" then detail=rate.." fps"
			elseif field=="Time" then detail=os.date("%H:%M")
			elseif field=="Date" then detail=os.date("%Y-%m-%d")
			elseif field=="Build" then detail="v"..game.PlaceVersion
			elseif field=="Ping" then detail=math.round(game.Players.LocalPlayer:GetNetworkPing()*1000).." ms" end
			table.insert(parts,detail)
		end
		label.Text = table.concat(parts,window.watermarkStyle==1 and "    ·    " or "  |  ")
		measure()
	end
	local function refresh()
		if clock then clock:Disconnect() clock=nil end
		if not frame then return end
		local style = window.watermarkStyle
		accent.Visible, rim.Visible = style==1, style==2
		corner.CornerRadius = UDim.new(0,({10,3,14})[style])
		label.Position = UDim2.fromOffset(style==1 and 22 or 12,0)
		label.Size = UDim2.new(1,style==1 and -32 or -24,1,0)
		frame.Visible = window.watermark and not window.hidden
		update("--")
		if window.watermark and #window.watermarkFields>0 then
			local dt, frames = 0, 0
			clock = game:GetService("RunService").RenderStepped:Connect(function(step)
				if not frame.Visible then dt,frames=0,0 return end
				dt+=step
				frames+=1
				if dt<.5 then return end
				update(math.round(frames/dt))
				dt,frames=0,0
			end)
		end
	end
	local function create()
		frame = ui:box(screen,"Watermark",0,0,180,34,"Section",10,"TextButton")
		frame.ZIndex = 9
		corner = frame:FindFirstChildWhichIsA("UICorner")
		ui:outline(frame)
		ui.surfaces:attach(frame,"panels",4)
		accent = ui:box(frame,"Accent",10,9,3,16,"PrimaryColor",2)
		rim = ui:box(frame,"Rim",0,0,ui:span(),4)
		Tabs.rim(ui,rim)
		label = ui:text(frame,"Title",text,22,0,ui:span(32),34,"PrimaryTextColor",false,nil,nil,"Tabs")
		label.ClipsDescendants=true
		label.TextTruncate=Enum.TextTruncate.AtEnd
		probe=ui:make("TextLabel",frame,{Name="Measure",Visible=false,Size=UDim2.fromOffset(8192,64)})
		probe:GetPropertyChangedSignal("TextBounds"):Connect(measure)
		label:GetPropertyChangedSignal("FontFace"):Connect(measure)
		label:GetPropertyChangedSignal("TextSize"):Connect(measure)
		local start
		ui:drag(window,frame,function(point,origin)
			start=start or frame.Position
			local x,y=bounds()
			window.tagX=math.clamp((start.X.Offset+point.X-origin.X)/math.max(1,x),0,1)
			window.tagY=math.clamp((start.Y.Offset+point.Y-origin.Y)/math.max(1,y),0,1)
			place()
		end,nil,function() start=nil window.SaveManager:changed() end)
		screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(measure)
		window.watermarkFrame=frame
	end
	function window:setWatermark(enabled, caption)
		Validate.expect(type(enabled)=="boolean","setWatermark","expected a boolean")
		if caption~=nil then text=Validate.text(caption,"watermarkText") end
		if self.watermark~=enabled then self.SaveManager:changed() end
		self.watermark=enabled
		if enabled and not frame then create() end
		if self.tagToggle then self.tagToggle:set(enabled,true) end
		refresh()
	end
	function window:setWatermarkFields(fields)
		self.watermarkFields=assert(Options.readFields(fields),"Expected unique watermark fields")
		if self.tagFields then self.tagFields:set(table.clone(self.watermarkFields),true) end
		self.SaveManager:changed()
		refresh()
	end
	function window:setWatermarkStyle(style)
		assert(type(style)=="number" and Options.styles[style],"Invalid watermark style")
		self.watermarkStyle=style
		if self.tagStyle then self.tagStyle:set(Options.styles[style],true) end
		self.SaveManager:changed()
		refresh()
	end
	window:setWatermarkStyle(options.watermarkStyle or 1)
	window:setWatermarkFields(options.watermarkFields or (options.liveWatermark and {"FPS","Time"} or {}))
	window:setWatermark(options.watermark==true)
	return {Disconnect=function() if clock then clock:Disconnect() clock=nil end end}
end
return Watermark
