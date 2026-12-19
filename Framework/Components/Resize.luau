local Keybind = require(script.Parent.Keybind)
local Fonts = require(script.Parent.Parent.Modules.Fonts)
-- The window moves in screen pixels. Sizes inside the UIScale use UI units.
local Resize = {}
local ViewState = require(script.Parent.Parent.Modules.ViewState)
local RunService = game:GetService("RunService")
local Validate = require(script.Parent.Parent.Modules.Validate)
local Popup = require(script.Parent.Popup)
local offset = UDim2.fromOffset
local minWidth, minHeight = 460, 388
local phoneWidth, phoneHeight = 344, 286
local minTabs, maxTabs = 100, 280
local reservedWidth = 310 -- 60 for the icon rail and 250 for the page

function Resize.attach(window, options, screen, titleBar, searchField, layout)
	local UI, root, scale = window.UI, window.root, window.scale
	local width = math.max(minWidth, math.round(options.sizeX or 840))
	local height = math.max(minHeight, math.round(options.sizeY or 660))
	-- Keep the preference for a constrained axis separate from the desktop size.
	local compactWidth, compactHeight
	local limitX, limitY = width, height
	local tabs = math.clamp(math.round(options.tabSizeX or options.tabWidth or 141), minTabs, maxTabs)
	window.uiScale = math.clamp(options.uiScale or 100,65,150)
	window.notificationPosition = options.notificationPosition == "Screen" and "Screen" or "Window"
	window.smoothDragging = options.smoothDragging ~= false
	window.dragSmoothing = math.round(options.dragSmoothing or 110)
	local defaults = {titleEffect=window.titleEffect, watermarkStyle=window.watermarkStyle, watermarkFields=table.clone(window.watermarkFields), watermark = options.watermark == true, tagX = 0.985, tagY = 0.02, smoothDragging = window.smoothDragging, dragSmoothing = window.dragSmoothing, uiScale = window.uiScale, floatSide=window.floatSide, dock = window.dock, floatX = window.floatX, floatY = window.floatY, tabHeight = window.tabHeight, width = width, height = height, tabWidth = tabs, x = 0.5, y = 0.5, collapsed = false}
	-- x and y are fractions of the free space, independent of resolution or UI scale.
	local xRatio, yRatio = 0.5, 0.5
	if window.layoutPolicy.centerWithDock then
		xRatio, defaults.x = 0.96, 0.96
	end
	local function rememberPosition()
		local freeX = screen.AbsoluteSize.X - window.sizeX * scale.Scale
		local freeY = screen.AbsoluteSize.Y - window.sizeY * scale.Scale
		if freeX >= 1 then xRatio = math.clamp(root.Position.X.Offset / freeX, 0, 1) end
		if freeY >= 1 then yRatio = math.clamp(root.Position.Y.Offset / freeY, 0, 1) end
	end

	-- Wider hit areas around the two visible grips.
	local Split = UI:box(root, "TabResize", 0, 38, 14, 0, nil, nil, "TextButton")
	local Handle = UI:box(Split, "Grip", 5, 0, 3, 30, "Muted", 2)
	Handle.Position = UDim2.new(0, 5, 0.5, -15)
	local Corner = UI:box(root, "WindowResize", 0, 0, 24, 24, nil, nil, "TextButton")
	Corner.Position = UDim2.new(1, -24, 1, -24)
	local Long = UI:box(Corner, "Outer", 4, 11, 15, 2, "Muted", 1)
	local Short = UI:box(Corner, "Inner", 11, 14, 8, 2, "Muted", 1)
	Long.Rotation, Short.Rotation = -45, -45
	Split.ZIndex, Corner.ZIndex = 7, 8
	window.split, window.splitGrip = Split, Handle

	local Reveal = UI:make("NumberValue", root, {Name = "TabReveal", Value = 1})
	local function place(x, y)
		local maxX = math.max(0, screen.AbsoluteSize.X - window.sizeX * scale.Scale)
		local maxY = math.max(0, screen.AbsoluteSize.Y - window.sizeY * scale.Scale)
		local position = offset(math.clamp(math.round(x), 0, math.floor(maxX)), math.clamp(math.round(y), 0, math.floor(maxY)))
		if root.Position == position then return end
		root.Position = position
		-- Detached navigation stays fixed on screen. Moving the window doesn't resize any rows.
		if window.dock == "Outside" then layout(window.sizeX, window.sizeY, Reveal.Value) end
	end
	-- One frame connection per moving window. Stop it once the window catches
	-- up, including after release. Sliders and resize grips follow input directly.
	local follow, target, position
	local function stopFollowing()
		if follow then follow:Disconnect() follow = nil end
		position, target = nil, nil
	end
	window.stopFollowing = stopFollowing
	root.Destroying:Connect(stopFollowing)
	local function moveTo(x, y)
		if not window.smoothDragging or UI.Motion:duration(1) == 0 then
			stopFollowing()
			place(x, y)
			rememberPosition()
			return
		end
		target = Vector2.new(math.clamp(x,0,math.max(0,screen.AbsoluteSize.X-window.sizeX*scale.Scale)),
			math.clamp(y,0,math.max(0,screen.AbsoluteSize.Y-window.sizeY*scale.Scale)))
		if follow then return end
		position = Vector2.new(root.Position.X.Offset, root.Position.Y.Offset)
		follow = RunService.RenderStepped:Connect(function(dt)
			position = position:Lerp(target, 1 - math.exp(-3000 * dt / window.dragSmoothing))
			local done = (target-position).Magnitude < 0.5
			if done then position = target end
			place(position.X, position.Y)
			rememberPosition()
			if done then stopFollowing() end
		end)
	end
	function window:setSmoothDragging(enabled)
		Validate.expect(type(enabled) == "boolean", "setSmoothDragging", "expected a boolean")
		if self.smoothDragging ~= enabled then self.SaveManager:changed() end
		self.smoothDragging = enabled
		if not enabled then stopFollowing() end
		if self.smoothToggle and self.smoothToggle.value ~= enabled then self.smoothToggle:set(enabled, true) end
	end
	function window:setDragSmoothing(ms)
		local value = math.clamp(math.round(Validate.number(ms, "setDragSmoothing")), 30, 240)
		if self.dragSmoothing ~= value then self.SaveManager:changed() end
		self.dragSmoothing = value
		if self.smoothSlider and self.smoothSlider.value ~= self.dragSmoothing then
			self.smoothSlider:set(self.dragSmoothing, true)
		end
	end
	-- Keep the preferred width while tweening the portion of the sidebar in view.
	window.collapsed = false
	local function reflow()
		Split.Visible = not window.collapsed and Reveal.Value == 1 and not window.narrow and not window.short
		-- A collapsed tab rail has no divider. The window itself can still resize.
		Corner.Visible = true
		layout(window.sizeX, window.sizeY, Reveal.Value)
		window:layout()
	end
	-- Restore may apply a header, layout, dock and lock in one synchronous pass.
	-- The final fit also lays out the sidebar, so merge intermediate requests.
	window.refreshDock = function()
		if not window.batchDock then reflow() end
	end
	Reveal:GetPropertyChangedSignal("Value"):Connect(reflow)
	function window:setSidebarCollapsed(collapsed)
		collapsed = collapsed == true
		if self.collapsed == collapsed then return end
		Popup.close(self)
		self:stopDrag()
		self.collapsed = collapsed
		self.SaveManager:changed()
		Split.Visible = false
		UI.Motion:play(Reveal, 0.26, {Value = collapsed and 0 or 1})
		UI.Motion:play(self.menuIcon, 0.24, {Rotation = collapsed and 180 or 0})
		if UI.Motion:duration(1) == 0 then reflow() end
	end
	-- The grip, profile restore and both sliders share preferred dimensions.
	local function syncDockSize()
		if window.dockWidthSlider and window.dockWidthSlider.value~=tabs then window.dockWidthSlider:set(tabs,true) end
		if window.dockHeightSlider and window.dockHeightSlider.value~=window.tabHeight then window.dockHeightSlider:set(window.tabHeight,true) end
	end
	local function size(w, h)
		syncDockSize()
		window.sizeX, window.sizeY = w, h
		-- Keep room for a usable single column even at the narrowest size.
		window.narrow, window.short = w < minWidth, h < 350
		window.tabSizeX = math.clamp(tabs, minTabs, math.max(minTabs, w - reservedWidth))
		root.Size = offset(w, h)
		Split.Size = offset(14, h - 38)
		reflow()
	end
	function window:getDockSize()
		return tabs,self.tabHeight
	end
	function window:setDockSize(sideWidth,rowHeight)
		local x=sideWidth==nil and tabs or math.clamp(math.round(Validate.number(sideWidth,"setDockSize")),minTabs,maxTabs)
		local y=rowHeight==nil and self.tabHeight or math.clamp(math.round(Validate.number(rowHeight,"setDockSize")),46,120)
		tabs,self.tabHeight=x,y
		size(self.sizeX,self.sizeY)
		self.SaveManager:changed()
	end
	function window:resetDockSize()
		self:setDockSize(defaults.tabWidth,defaults.tabHeight)
	end
	local function fit(keepDrag)
		-- A queued viewport signal may arrive after the window has been destroyed.
		if not screen.Parent or not root.Parent or not titleBar.Parent then return end
		if window.finishVisibility then window.finishVisibility() end
		stopFollowing()
		if keepDrag ~= true then window:stopDrag() end
		Popup.close(window, 1, true)
		local viewport = screen.AbsoluteSize
		if viewport.X <= 0 or viewport.Y <= 0 then
			size(width, height)
			return
		end
		-- Fit the safe area without shrinking a phone to a desktop canvas.
		-- Keep preferred dimensions intact so rotating back restores them.
		local safeX, safeY = math.max(1, viewport.X - 12), math.max(1, viewport.Y - 12)
		scale.Scale = math.min(window.uiScale / 100, safeX / phoneWidth, safeY / phoneHeight)
		limitX = math.max(phoneWidth, math.floor(safeX / scale.Scale))
		limitY = math.max(phoneHeight, math.floor(safeY / scale.Scale))
		local w = math.min(limitX, if limitX < minWidth then compactWidth or limitX else width)
		local h = math.min(limitY, if limitY < minHeight then compactHeight or limitY else height)
		size(w, h)
		place((viewport.X - w * scale.Scale) * xRatio, (viewport.Y - h * scale.Scale) * yRatio)
	end
	function window:setScale(percent)
		local previous=self.uiScale
		self.uiScale = math.clamp(math.round(percent),65,150)
		fit(true)
		self:syncPickers("uiScale", self.uiScale)
		self:syncPickers("uiScalePercent", tostring(self.uiScale).."%")
		if previous~=self.uiScale then self.SaveManager:changed() end
	end
	function window:setNotificationPosition(value)
		assert(value=="Screen" or value=="Window","Unknown notification position")
		if self.notificationPosition ~= value then self.SaveManager:changed() end
		self.notificationPosition = value
		self:syncPickers("notificationPosition", value)
		require(script.Parent.Notification).arrange(self)
	end
	function window:getLayout()
		local userLock
		if self:hasDockLockChoice() and not self.dockEnforced then userLock = self.dockLocked end
		return {
			surfaceEffects=require(script.Parent.Parent.Modules.SurfaceEffects).snapshot(self),
			dockLocked = userLock,
			pickerPopupType=self.pickerPopupType,
			pickerOrder=self.savePicker and table.clone(self.pickerOrder) or nil,
			-- A window can be dragged before it ever opens a header editor.
			header=self.saveHeader and require(script.Parent.Parent.Modules.Header).read(self.header) or {subtabs=self.header.subtabs},
			layoutMode=self.allowAppearance and self.design.NavigationStyle or nil,
			styleMode=self.allowAppearance and self.styleMode or nil,
			spacing=self.allowAppearance and table.clone(self.spacing) or nil,
			controlPadding=next(self.controlPadding) and require(script.Parent.Parent.Modules.Spacing).controls(self.controlPadding) or nil,
			sectionSpacing=self.allowAppearance and require(script.Parent.Parent.Modules.Spacing).sections(self.sectionSpacing) or nil,
			density=self.allowAppearance and self.density or nil,
			corners=self.allowAppearance and self.corners or nil,
			feedback=self.allowAppearance and self.feedback or nil,popupMotion=self.allowAppearance and self.popupMotion or nil,
			motionSpeed=self.allowAppearance and self.motionSpeed or nil,
			presetScope=self.allowAppearance and self.presetScope or nil,
			presetButtons=self.allowAppearance and self.presetButtons or nil,
			headingPlacement=self.allowAppearance and self.headingPlacement or nil,
			plainSections=self.allowAppearance and self.plainSections or nil,
			keepFont=self.allowAppearance and self.keepFont or nil,
			colorMotion=ViewState.snapshot(self.viewState,"colorMotion"),colorPlayback=self.colorPlayback,
			sectionDock = ViewState.snapshot(self.viewState,"sectionDock"),
			sectionsLocked = self.sectionsLocked,
			sectionTabs = ViewState.snapshot(self.viewState, "sectionTabs"),
			panelX=self.panelX, panelY=self.panelY, panelVisible=self.panelVisible,
			paneScroll=ViewState.snapshot(self.viewState,"paneScroll"),
			tableSort = ViewState.snapshot(self.viewState, "tableSort"),
			compactWidth = compactWidth, compactHeight = compactHeight,
			width = width, height = height, tabWidth = tabs, tabHeight = self.tabHeight,
			smoothDragging = self.smoothDragging, dragSmoothing = self.dragSmoothing,
			uiScale = self.uiScale, floatSide = self.floatSide, notificationPosition = self.notificationPosition,
			dropdownPages = table.clone(self.dropdownPages), dropdownModes = table.clone(self.dropdownModes),
			colorTransparency = table.clone(self.colorTransparency),
			dock = self.dock, floatX = self.floatX, floatY = self.floatY,
			keybinds = Keybind.snapshot(self), showKeybinds = self.showKeybinds,
			titleEffect=self.titleEffect, watermarkStyle=self.watermarkStyle, watermarkFields=table.clone(self.watermarkFields),
			watermark = self.watermark, tagX = self.tagX, tagY = self.tagY,
			keysX = self.keysX, keysY = self.keysY, keysMinimized = self.keysMinimized,
			x = xRatio, y = yRatio, collapsed = self.collapsed, livePreview = self.livePreview,
			fontRole = self.fontRole, hideAnimation = self.hideAnimation, pageAnimation = self.pageAnimation,
			font = self.font, fontStyle = self.fontStyle, labelFonts = Fonts.copy(self.labelFonts),
			navigation = self.getNavigation and self:getNavigation() or nil,
		}
	end

	local function applyLayout(self, saved)
		require(script.Parent.Parent.Modules.Spacing).restoreControls(self,saved.controlPadding)
		if saved~=defaults then require(script.Parent.Parent.Modules.SurfaceEffects).restore(self,saved.surfaceEffects) end
		if saved~=defaults then self:setPickerPopupType(saved.pickerPopupType or self.defaultPickerPopup,true) end
		if saved.pickerOrder and self.savePicker then self:setPickerOrder(saved.pickerOrder) end
		if saved.header then
			require(script.Parent.Parent.Modules.Header).restore(self,saved.header)
		elseif not self.dockEnforced and self.header.subtabs~=self.defaultHeader.subtabs then
			-- Profiles written before subtab dragging had no placement field.
			self:setHeader({subtabs=self.defaultHeader.subtabs})
		end
		if saved.styleMode then require(script.Parent.Parent.Modules.Appearance).restore(self,saved) end
		if saved.smoothDragging ~= nil then self:setSmoothDragging(saved.smoothDragging) end
		if saved.dragSmoothing then self:setDragSmoothing(saved.dragSmoothing) end
		-- Old full profiles reset compact overrides. Partial position edits keep them.
		if saved.width or saved.compactWidth then
			compactWidth = saved.compactWidth and math.clamp(math.round(saved.compactWidth), phoneWidth, minWidth)
		end
		if saved.height or saved.compactHeight then
			compactHeight = saved.compactHeight and math.clamp(math.round(saved.compactHeight), phoneHeight, minHeight)
		end
		width = math.max(minWidth, math.round(saved.width or width))
		height = math.max(minHeight, math.round(saved.height or height))
		tabs = math.clamp(math.round(saved.tabWidth or tabs), minTabs, maxTabs)
		xRatio = math.clamp(saved.x or xRatio, 0, 1)
		yRatio = math.clamp(saved.y or yRatio, 0, 1)
		self.tabHeight = math.clamp(math.round(saved.tabHeight or self.tabHeight), 46, 120)
		if saved.colorTransparency then
			self.colorTransparency = table.clone(saved.colorTransparency)
			for _,control in pairs(self.Flags) do
				if control.restoreTransparency and control.save then control:restoreTransparency() end
			end
		end
		if saved.dropdownModes then
			self.dropdownModes = table.clone(saved.dropdownModes)
			for _, control in pairs(self.Flags) do
				if control.restorePaging then control:restorePaging() end
			end
		end
		if saved.dropdownPages then
			self.dropdownPages = table.clone(saved.dropdownPages)
			for id,control in pairs(self.Flags) do
				if control.defaultPage and control.pageCount then control.page=math.clamp(self.dropdownPages[id] or control:defaultPage(),1,control.pageCount) end
			end
		end
		if saved.notificationPosition then self:setNotificationPosition(saved.notificationPosition) end
		-- Restore the saved placement before reapplying a player's lock.
		-- A script-enforced lock always wins, even when a profile says false.
		local restoreLock = saved.dockLocked ~= nil and not self.dockEnforced and self:hasDockLockChoice()
		if restoreLock then self:chooseDockLock(false) end
		if saved.dock and not self.dockLocked then self:setDock(saved.dock, saved.floatX, saved.floatY, saved.floatSide)
		else self.refreshDock() end
		if restoreLock then self:chooseDockLock(saved.dockLocked) end
		self.batchDock = nil
		if saved.uiScale then self:setScale(saved.uiScale) else fit() end
		if saved.titleEffect then self:setTitleEffect(saved.titleEffect) end
		if saved.watermarkStyle then self:setWatermarkStyle(saved.watermarkStyle) end
		if saved.watermarkFields then self:setWatermarkFields(saved.watermarkFields) end
		if saved.watermark ~= nil then
			self.tagX, self.tagY = saved.tagX or self.tagX, saved.tagY or self.tagY
			self:setWatermark(saved.watermark)
		end
		if saved.keysX or saved.keysY then
			self.keysX,self.keysY = saved.keysX or self.keysX, saved.keysY or self.keysY
			Keybind.position(self)
		end
		if saved.keybinds or saved.showKeybinds ~= nil or saved.keysMinimized ~= nil then
			Keybind.restore(self, saved.keybinds, saved.showKeybinds, saved.keysMinimized)
		end
		if saved.colorPlayback~=nil then self:setColorPlayback(saved.colorPlayback) end
		if saved.livePreview ~= nil then self:setLivePreview(saved.livePreview) end
		if saved.collapsed ~= nil then self:setSidebarCollapsed(saved.collapsed) end
		if saved.pageAnimation then self:setPageAnimation(saved.pageAnimation) end
		if saved.hideAnimation then self:setHideAnimation(saved.hideAnimation) end
		if table.find(Fonts.roles,saved.fontRole) then self.fontRole = saved.fontRole end
		if saved.font or saved.fontStyle or saved.labelFonts or saved.fontRole then
			Fonts.apply(self, saved.font, saved.fontStyle, saved.labelFonts or (saved.fontRole and self.labelFonts) or {})
		end
		if self.statusPanel and saved.panelVisible~=nil then
			self.panelX,self.panelY=saved.panelX or self.panelX,saved.panelY or self.panelY
			self.statusPanel:setVisible(saved.panelVisible)
		end
		if saved.sectionsLocked~=nil then self:setSectionsLocked(saved.sectionsLocked) end
		if saved.colorMotion or saved.sectionDock or saved.sectionTabs or saved.tableSort or saved.paneScroll then
			ViewState.restore(self.viewState, saved)
			self:layout()
		end
		if saved.navigation and self.restoreNavigation then self:restoreNavigation(saved.navigation) end
	end

	function window:applyLayout(saved)
		self.batchDock = true
		local ok, reason = pcall(applyLayout, self, saved)
		self.batchDock = nil
		if not ok then error(reason, 0) end
	end
	function window:resetLayout()
		if self.dockCards then self:resetSectionLayout() end
		self:applyLayout(defaults)
	end


	-- Snapshot the starting rectangle once. Resizing never moves the opposite corner.
	local function bind(target, marks, change, canStart)
		local hovering, held = false, false
		local function paint()
			local key = (hovering or held) and "PrimaryColor" or "Muted"
			for _, mark in ipairs(marks) do
				window.Theme:bind(mark, {BackgroundColor3 = key}, UI.Motion:duration(0.12))
			end
		end
		target.MouseEnter:Connect(function() hovering = true paint() end)
		target.MouseLeave:Connect(function() hovering = false paint() end)
		UI:drag(window, target, function(point, origin)
			local drag = window.drag
			if not drag.start then
				stopFollowing()
				drag.start = {
					x = root.Position.X.Offset, y = root.Position.Y.Offset,
					w = window.sizeX, h = window.sizeY, tabs = window.tabSizeX, rows = window.tabHeight,
				}
				held = true
				paint()
				return
			end
			change(drag.start, point.X - origin.X, point.Y - origin.Y)
		end, canStart, function() held = false paint() end)
	end
	-- Keep a secondary grip in the existing bottom margin when the title is hidden.
	local moveGrip=UI:box(root,"MoveWindow",0,0,66,10,nil,4,"TextButton")
	moveGrip.Position=UDim2.new(.5,-33,1,-11)
	moveGrip.Visible=false
	moveGrip.ZIndex=7
	local mark=UI:box(moveGrip,"Grip",17,4,32,2,"Muted",1)
	mark.BackgroundTransparency=.45
	local function moveWindow(start,dx,dy)
		moveTo(start.x+dx,start.y+dy)
	end
	bind(moveGrip,{mark},moveWindow)
	-- The title moves into the dock independently of top bar visibility.
	-- Bind the two holders once so layout changes never leave a dead title.
	bind(window.dockUI.dockTitle, {}, moveWindow)
	bind(window.breadcrumb, {}, moveWindow)

	-- A compact toolbar can share a row with the subtab selector. Its holder
	-- spans the row even though only the button and grip accept input.
	local function inside(obj, point)
		if not obj or not obj.Visible or not obj.Parent.Visible then return false end
		local p, s = obj.AbsolutePosition, obj.AbsoluteSize
		return point.X >= p.X and point.X < p.X + s.X and point.Y >= p.Y and point.Y < p.Y + s.Y
	end
	bind(titleBar, {}, moveWindow, function(point)
		if not window.header.showTopBar or inside(searchField, point) or inside(window.profileButton, point) then
			return false
		end
		if window.sideToolbar then
			local ui, filter = window.dockUI, window.pageFilterHost
			if inside(filter.Bar, point) or inside(filter.Filter, point) then return false end
			if inside(ui.tabs, point) then
				return ui.selector ~= nil and ui.selector.Visible
					and not inside(ui.selector, point) and not inside(ui.subtabGrip, point)
			end
		end
		return true
	end)
	-- A docked title leaves space above the page, even with the bar hidden.
	-- Inspect only presses in this band. A transparent overlay would swallow
	-- button clicks, scrolling and subtab drags in compact layouts.
	bind(root, {}, moveWindow, function(point)
		if window.header.titlePlacement~="Tab holder" then return false end
		local y=(point.Y-root.AbsolutePosition.Y)/scale.Scale
		if y<0 or y>=38 or inside(titleBar,point) or inside(window.dockUI.dockTitle,point)
			or inside(window.breadcrumb,point) then return false end
		local gui=root:FindFirstAncestorWhichIsA("BasePlayerGui")
		if not gui then return false end
		for _,hit in ipairs(gui:GetGuiObjectsAtPosition(point.X,point.Y)) do
			if hit==root then return true end
			if hit.Active or hit:IsA("GuiButton") or hit:IsA("TextBox") or hit:IsA("ScrollingFrame") then return false end
		end
		return false
	end)
	bind(Corner, {Long, Short}, function(start, dx, dy)
		-- Keep the opposite corner anchored and leave room to move after growing.
		local maxW = math.min(limitX, math.floor((screen.AbsoluteSize.X - start.x) / scale.Scale))
		local maxH = math.min(limitY, math.floor((screen.AbsoluteSize.Y - start.y) / scale.Scale))
		local minW = if limitX < minWidth then phoneWidth else minWidth
		local minH = if limitY < minHeight then phoneHeight else minHeight
		local w = math.clamp(start.w + math.round(dx / scale.Scale), minW, math.max(start.w, maxW))
		local h = math.clamp(start.h + math.round(dy / scale.Scale), minH, math.max(start.h, maxH))
		if w == window.sizeX and h == window.sizeY then return end
		if w ~= window.sizeX then
			if limitX < minWidth then compactWidth = w else width = w end
		end
		if h ~= window.sizeY then
			if limitY < minHeight then compactHeight = h else height = h end
		end
		size(w, h)
		rememberPosition()
	end)
	bind(Split, {Handle}, function(start, dx, dy)
		if window.horizontal then
			local delta = require(script.Parent.Dock).edge(window) == "Top" and dy or -dy
			window.tabHeight = math.clamp(start.rows + math.round(delta / scale.Scale), 46, 120)
		else
			local delta = require(script.Parent.Dock).edge(window) == "Right" and -dx or dx
			tabs = math.clamp(start.tabs + math.round(delta / scale.Scale), minTabs, math.min(maxTabs, start.w - reservedWidth))
		end
		size(start.w, start.h)
	end)
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
end

return Resize
