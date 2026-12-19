local Effects = require(script.Parent.Parent.Modules.Effects)
local Variants = require(script.Parent.Parent.Modules.Variants)
local PickerLayout=require(script.Parent.Parent.Modules.PickerLayout)
local Menu=PickerLayout.popup
local BaseEditor = require(script.Parent.Parent.Views.ColorPicker)
local Validate = require(script.Parent.Parent.Modules.Validate)
local ColorPicker = {}
local Motion=require(script.Parent.Parent.Modules.ColorMotion)
local Popup = require(script.Parent.Popup)
local Section = require(script.Parent.Section)
local icon = require(script.Parent.Parent.Modules.Icons)
local offset = UDim2.fromOffset
local white, black = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

local function parse(text, rgb)
	local hex8=text:match("^%s*#?(%x%x%x%x%x%x%x%x)%s*$")
	if hex8 then return Color3.fromHex(hex8:sub(1,6)),1-tonumber(hex8:sub(7),16)/255 end
	local r,g,b,a=text:match("^%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*,%s*([%d%.]+)%s*$")
	if a and tonumber(a) and tonumber(a)<=1 and math.max(tonumber(r),tonumber(g),tonumber(b))<=255 then
		return Color3.fromRGB(tonumber(r),tonumber(g),tonumber(b)),1-tonumber(a)
	end
	if rgb then
		local r, g, b = text:match("^%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*$")
		if r and math.max(tonumber(r), tonumber(g), tonumber(b)) <= 255 then
			return Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b))
		end
	else
		local hex = text:match("^%s*#?(%x%x%x%x%x%x)%s*$")
		if hex then return Color3.fromHex(hex) end
	end
end

function ColorPicker.create(window, section, options)
	local UI, Theme = window.UI, window.Theme
	Validate.options(options,"ColorPicker",true)
	if options.key then Validate.expect(typeof(Theme[options.key])=="Color3",options.text,"unknown color key "..tostring(options.key)) end
	if options.default~=nil then Validate.expect(typeof(options.default)=="Color3",options.text,"default must be a Color3") end
	options=Variants.restore(section,options,"ColorPicker")
	local defaults=Motion.defaults(options)
	local n = Variants.get(window,options,"ColorPicker")
	local popupType=Menu.read(options.popupType,true)
	local arrangement=options.pickerOrder and PickerLayout.read(options.pickerOrder,true)
	local Editor=require(script.Parent.Parent.Modules.Renderer).resolve(window,options,"ColorPicker",BaseEditor)
	local Control = section:row(options, 20, "ColorPicker")
	Control.type,Control.animation=n,Effects.resolve(window,options,n)
	Control.popupType=popupType
	local Finishes=require(script.Parent.Parent.Views.Finishes)
	n=Finishes.base("ColorPicker",n)
	local key = options.key
	local initial = key and (window.defaults[key] or Theme[key]) or options.default or white
	local alphaKey = ({
		Window = "WindowTransparency", Shadow = "ShadowTransparency",
		Rail = "RailTransparency", Sidebar = "SidebarTransparency", Page = "PageTransparency",
		PrimaryColor = "AccentTransparency", TabOnColor = "TabOnTransparency",
		Section = "SectionTransparency", Control = "ControlTransparency",
		SecondaryTextColor = "TextTransparency", PrimaryTextColor = "TitleTransparency",
	})[key]
	local startingAlpha = alphaKey and window.defaults[alphaKey] or 0
	local alpha = startingAlpha

	-- UI references
	local Row = Control.root
	UI:caption(Row, "TextLabel", options.text, 0, 0, UI:span(defaults and 108 or 40), 20)
	local Swatch = UI:box(Row, "Swatch", UI:span(30), 2, 30, 16, nil, 4, "TextButton")
	Editor.swatch(UI,Swatch,n)
	Finishes.apply(UI,Swatch,"ColorPicker",Control.type)
	UI.surfaces:attach(Swatch,"colorPickers")
	Swatch.BackgroundTransparency = 0
	if not alphaKey then
		function Control:restoreTransparency()
			alpha = self.save and window.colorTransparency[self.id] or startingAlpha
			Swatch.BackgroundTransparency = alpha
		end
		Control:restoreTransparency()
	end
	function Control:getTransparency() return alphaKey and Theme[alphaKey] or alpha end
	UI:hover(Swatch, Swatch)
	if key then Theme:bind(Swatch, {BackgroundColor3 = key}) else Swatch.BackgroundColor3 = initial end
	function Control:getColor() return key and Theme[key] or (defaults and self.value) or Swatch.BackgroundColor3 end
	function Control:set(color, transparency, silent)
		Validate.expect(typeof(color)=="Color3",self.id..":set","expected Color3")
		if transparency~=nil then Validate.number(transparency,self.id..".transparency") end
		alpha = math.clamp(transparency or (alphaKey and Theme[alphaKey]) or alpha,0,1)
		if alphaKey then Theme:setTheme(alphaKey, alpha) end
		if key then Theme:setTheme(key, color) else Swatch.BackgroundColor3 = color end
		if not alphaKey then
			Swatch.BackgroundTransparency = alpha
			if self.save then window.colorTransparency[self.id] = alpha end
		end
		self:commit(color, silent)
		if self.refreshMotion then self:refreshMotion() end
	end
	if alphaKey then Theme:bind(Swatch, {BackgroundTransparency = alphaKey}) end
	Control.value = Control:getColor()
	Control.initial = "#" .. Control.value:ToHex()
	if key then
		-- Reading a flag after a preset change must return the current swatch.
		Theme:onChanged(function(changed, color)
			if changed == key then Control.value = color end
		end, Row)
	end

	function Control:open(anchor)
		local depth = self.inline and not anchor and 1 or section.depth
		if Editor.open then
			return Editor.open({window=window,control=self,anchor=anchor or Swatch,depth=depth,options=options,popup=Popup})
		end
		local height = Editor.height(n)
		local trim = 172-height
		local plan=Menu.plan(window,self.popupType or window.pickerPopupType,height)
		-- One retained editor per window. Only a compatible, already dismissed
		-- panel may be reused. Active and animating panels own their own draft.
		Popup.close(window,depth,true)
		local order = table.concat(arrangement or window.pickerOrder, "/")
		local cache = window.pickerCache
		window.pickerCache = nil
		if cache and cache.idle then
			if cache.owner == self and cache.id == plan.id and cache.width == plan.width and
				cache.height == plan.height and cache.order == order and cache.design == window.design and
				cache.color == self:getColor() and cache.alpha == self:getTransparency() and cache.depth == depth then
				cache.idle = false
				window.pickerCache = cache
				Popup.open(window,anchor or Swatch,plan.width,plan.height,depth,nil,nil,self.animation,cache.panel)
				cache.restart()
				return
			end
			cache.panel:Destroy()
		end
		local Panel = Popup.open(window,anchor or Swatch,plan.width,plan.height,depth,nil,nil,self.animation)
		Panel:SetAttribute("PopupType",plan.id)
		if plan.id==1 then Finishes.apply(UI,Panel,"ColorPicker",Control.type) end
		local original = self:getColor()
		local originalAlpha = alphaKey and Theme[alphaKey] or alpha
		local draft = {owner=self,depth = depth, key = key, alphaKey = alphaKey, color = original, alpha = originalAlpha}
		local function preview(color, opacity)
			if key then Theme:setTheme(key, color) else Swatch.BackgroundColor3 = color end
			if alphaKey then Theme:setTheme(alphaKey, opacity) else Swatch.BackgroundTransparency = opacity end
		end
		function draft.cancel()
			if window.colorDraft ~= draft then return end
			window.colorDraft = nil
			if draft.showing then preview(original, originalAlpha) end
			if self.refreshMotion then self:refreshMotion() end
		end
		window.colorDraft = draft
		local Title = UI:text(Panel, "Title", "Color Picker", 12, 10, 122, 20, "PrimaryTextColor", nil, nil, nil, "Section titles")
		local Alpha = UI:box(Panel, "Transparency", 12, 242-trim, 210, 8, "Handle", 6)
		Theme:unbind(Alpha,"BackgroundColor3")
		Alpha.BackgroundColor3=white
		local Fade = UI:gradient(Alpha,white,self:getColor(),plan.vertical and -90 or 0)
		local function marker(parent)
			local Ring = UI:box(parent, "Marker", 0, 0, 12, 12, nil, 8)
			Ring.AnchorPoint = Vector2.new(0.5, 0.5)
			UI:outline(Ring, "Handle")
			UI:shadow(Ring, 3)
			return Ring
		end
		local AlphaMark = marker(Alpha)
		local outlines = {}
		local function action(text, x, y, w)
			local Button = UI:box(Panel, text, x, y, w, 22, "Control", 4, "TextButton")
			local Label = UI:text(Button, "TextLabel", text, 0, 0, w, 22, "SecondaryTextColor", true, nil, nil, "Buttons", true)
			table.insert(outlines, UI:hover(Button, Button))
			return Button, Label
		end
		local Copy, CopyLabel = action("Copy code", 138, 9, 84)
		local Mode, ModeLabel = action("HEX", 12, 262-trim, 65)
		ModeLabel.Size = offset(47, 22)
		icon(UI, Mode, "arrow", "PrimaryTextColor").Position = offset(53, 11)
		local Box = UI:box(Panel, "Value", 85, 262-trim, 97, 22, "Control", 4)
		local Value = UI:text(Box, "TextBox", "", 0, 0, 97, 22, "SecondaryTextColor", true, 11, "TextBox")
		local Sample = action("", 190, 262-trim, 32)
		Sample.Name = "Sample"
		icon(UI, Sample, "pipette", "PrimaryTextColor")
		local Apply = action("Apply Color", 12, 320-trim, 101)
		local Reset = action("Reset Color", 121, 320-trim, 101)
		local h, s, v = self:getColor():ToHSV()
		local transparency = alphaKey and Theme[alphaKey] or alpha
		local rgb = n==4
		local paint,paintPopup
		local function update()
			if window.colorDraft ~= draft then return end
			local color = Color3.fromHSV(h, s, v)
			if window.livePreview then
				draft.showing = true
				preview(color, transparency)
			elseif draft.showing then
				draft.showing = false
				preview(original, originalAlpha)
			end
			Title.Text = "Color Picker"
			paint(color,h,s,v)
			Fade.Color = ColorSequence.new(white,color)
			AlphaMark.Position = plan.vertical and UDim2.fromScale(.5,transparency) or UDim2.fromScale(1-transparency,.5)
			if paintPopup then paintPopup(color,h,s,v,transparency) end
			ModeLabel.Text = rgb and "RGB" or "HEX"
			Value.Text = rgb and string.format("%d, %d, %d", math.round(color.R*255), math.round(color.G*255), math.round(color.B*255)) or "#" .. color:ToHex():upper()
		end
		local inline = setmetatable({
			window = window, root = Panel, width = 210, rows = {}, depth = 2, id = Control.id .. "/Picker",
		}, Section)
		local Live = inline:createToggle({
			text = "Live preview", state = window.livePreview, save = false,
			callback = function(on) window:setLivePreview(on) update() end,
		})
		Live.root.Position = offset(12, 291-trim)
		Live.root.Size = offset(210,22)
		window.Flags[Live.id] = nil
		local function selectColor(color,opacity)
			if opacity~=nil then transparency=opacity end
			h, s, v = color:ToHSV()
			update()
		end
		local function change(hue,sat,val,ring)
			if ring and (s==0 or v==0) then s,v=.87,1 end
			h,s,v=hue or h,sat or s,val or v
			update()
		end
		local fixed={}
		for _,item in ipairs(Panel:GetChildren()) do fixed[item]=true end
		paint=Editor.create(window,Panel,n,original,marker,change,selectColor)
		local editorY=PickerLayout.place(Panel,arrangement or window.pickerOrder,height,fixed,{
			Transparency={Alpha},Code={Mode,Box,Sample},Preview={Live.root},Actions={Apply,Reset},
		},plan)
		paintPopup=Menu.mount(window,Panel,plan,original,originalAlpha,n,selectColor,change)
		local resetTabs
		if plan.tabStyle then
			resetTabs=require(script.Parent.Parent.Views.PickerTabs).mount(window,Panel,plan,self,depth,
				function() return Color3.fromHSV(h,s,v),transparency end,selectColor)
		end
		UI:drag(window,Alpha,function(p)
			local x,y=UI:ratio(Alpha,p)
			transparency=plan.vertical and y or 1-x
			update()
		end)
		-- Studio lets players copy a TextBox selection. Hosts with a clipboard
		-- API can supply copyText(code) for direct copy without applying the draft.
		Copy.Activated:Connect(function()
			local code = Value.Text
			if not parse(code, rgb) then Title.Text = "Invalid color" return end
			local ok, result = false, nil
			if window.copyText then ok, result = pcall(window.copyText, code) end
			if ok and result ~= false then
				CopyLabel.Text = "Copied"
			else
				CopyLabel.Text = game:GetService("UserInputService").PreferredInput == Enum.PreferredInput.Touch and "Select Copy" or "Ctrl/Cmd+C"
				Value:CaptureFocus()
				task.defer(function()
					if not Value.Parent or window.colorDraft ~= draft then return end
					Value.CursorPosition = #code + 1
					Value.SelectionStart = 1
				end)
			end
			task.delay(2, function() if CopyLabel.Parent then CopyLabel.Text = "Copy code" end end)
		end)
		Mode.Activated:Connect(function() rgb = not rgb update() end)
		Value.FocusLost:Connect(function()
			local color,opacity = parse(Value.Text, rgb)
			if color then selectColor(color,opacity) else Title.Text = "Invalid color" end
		end)
		Sample.Activated:Connect(function()
			-- Pick an existing interface color. This never samples the desktop.
			Title.Text = "Sample a UI color"
			local tray = UI:box(Panel, "Samples", plan.editorX, editorY, 210, height+22, "Control", 9)
			tray.Active = true
			tray.ZIndex = 4
			for i, name in ipairs({"PrimaryColor", "PrimaryTextColor", "SecondaryTextColor", "Section", "Window", "TabOnColor", "Inactive", "Handle", "Control"}) do
				local item = UI:box(tray, name, 10+(i-1)%3*65, 8+math.floor((i-1)/3)*math.floor((height+10)/3), 59, math.floor((height+10)/3)-5, name, 6, "TextButton")
				UI:hover(item, item)
				item.Activated:Connect(function() tray:Destroy() selectColor(Theme[name]) end)
			end
			Sample.Visible = false
			tray.Destroying:Connect(function() if Sample.Parent then Sample.Visible = true end end)
		end)
		Reset.Activated:Connect(function()
			local samples = Panel:FindFirstChild("Samples")
			if samples then samples:Destroy() end
			transparency = startingAlpha
			selectColor(initial)
		end)
		Apply.Activated:Connect(function()
			local color,opacity = parse(Value.Text, rgb)
			if opacity then transparency=opacity end
			if not color then Title.Text = "Invalid color" return end
			if window.colorDraft ~= draft then return end
			window.colorDraft = nil
			self:set(color, transparency)
			Popup.close(window, depth)
		end)
		-- Every reopen starts from the committed swatch, even after cancelling
		-- a sample tray, a typed value or a live theme preview.
		window.pickerCache = {
			panel = Panel, owner = self, id = plan.id, width = plan.width, height = plan.height, order = order,
			design = window.design, color = original, alpha = originalAlpha, depth = depth,
			restart = function()
				if resetTabs then resetTabs() end
				local tray = Panel:FindFirstChild("Samples")
				if tray then tray:Destroy() end
				for _, outline in ipairs(outlines) do outline.Transparency = 1 end
				Sample.Visible = true
				CopyLabel.Text = "Copy code"
				Live:set(window.livePreview,true)
				rgb, transparency = n==4, originalAlpha
				h,s,v = original:ToHSV()
				draft.showing = false
				window.colorDraft = draft
				update()
			end,
		}
		update()
	end
	if defaults then
		local trigger=UI:box(Row,"Motion",UI:span(101),0,56,20,"Control",5,"TextButton")
		UI:hover(trigger,trigger)
		Control.motionLabel=UI:text(trigger,"Caption","Motion",0,0,56,20,"Muted",true,12,nil,"Buttons",true)
		Motion.attach(window,Control,Swatch,defaults,options.onFrame)
		if Control.save then
			require(script.Parent.Parent.Modules.ViewState).bind(window,"colorMotion",Control.id,Row,
				function() return Motion.encode(Control:getMotion()) end,
				function(v) Control:setMotion(v or defaults) end)
		end
		function Control:openMotion(anchor)
			return require(script.Parent.Parent.Views.ColorMotion).open(window,self,anchor or trigger,section.depth,Section,Popup)
		end
		trigger.Activated:Connect(function() Control:openMotion() end)
	end
	Swatch.Activated:Connect(function() Control:open() end)
	return Control
end

return ColorPicker
