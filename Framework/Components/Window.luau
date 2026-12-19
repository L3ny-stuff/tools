local Keybind = require(script.Parent.Keybind)
local Dock = require(script.Parent.Dock)
local Window = {}
local Input = game:GetService("UserInputService")
local icon = require(script.Parent.Parent.Modules.Icons)
local Popup = require(script.Parent.Popup)
local Notification = require(script.Parent.Notification)
local Resize = require(script.Parent.Resize)
local Search = require(script.Parent.Search)
local offset = UDim2.fromOffset

function Window.create(window, options)
	local UI = window.UI
	local PlayerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	local ScreenGui = UI:make("ScreenGui", options.parent or PlayerGui, {
		Name = options.name or "Leny", ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 10,
	})
	local Screen = UI:box(ScreenGui, "Viewport", 0, 0, 0, 0)
	Screen.Size = UDim2.fromScale(1, 1)
	local Root = UI:box(Screen, "Window", 0, 0, 0, 0, "Window", 12)
	local Scale = UI:make("UIScale", Root)
	window.screenGui, window.root, window.scale = ScreenGui, Root, Scale
	UI.scaleRoot, UI.scale = Root, Scale
	local Fonts = require(script.Parent.Parent.Modules.Fonts)
	-- Unselected pages stay mounted outside the animated subtree. Keep their
	-- scale and font constraints in sync without invalidating them on every toggle.
	local cache = UI:box(Screen, "InactivePages", 0, 0, 0, 0)
	cache.Visible = false
	local cacheScale = UI:make("UIScale",cache)
	UI.pageCache = cache
	Scale:GetPropertyChangedSignal("Scale"):Connect(function()
		cacheScale.Scale = Scale.Scale
		Fonts.rescale(UI)
	end)
	UI.surfaces:attach(Root,"window",12)
	window.Theme:bind(Root, {BackgroundTransparency = "WindowTransparency"})
	local TitleBar = UI:box(Root, "TitleBar", 0, 0, UI:span(), 38)
	local Title = UI:text(TitleBar, "Title", options.title or "User Interface", 12, 0, 0, 37, "PrimaryTextColor", false, 13, nil, "Window title")
	Title.TextTruncate=Enum.TextTruncate.AtEnd
	local Header=require(script.Parent.Parent.Modules.Header)
	window.title = Title
	window.accountName,window.accountNote=options.account,options.subtitle
	-- Separate sibling layers keep the breadcrumb and sections above the page tint.
	local Page = UI:box(Root, "PageBackground", 0, 38, 0, 0, "Page")
	window.Theme:bind(Page, {BackgroundTransparency = "PageTransparency"})
	local Sidebar = UI:box(Root, "Sidebar", 0, 38, 0, 0)
	local RailSurface = UI:box(Sidebar, "RailBackground", 0, 0, 0, 0, "Rail")
	local TabSurface = UI:box(Sidebar, "TabBackground", 0, 0, 0, 0, "Sidebar")
	window.Theme:bind(RailSurface, {BackgroundTransparency = "RailTransparency"})
	window.Theme:bind(TabSurface, {BackgroundTransparency = "SidebarTransparency"})
	UI:box(Root, "HeaderLine", 0, 37, UI:span(), 1, "Line")
	local RailLine = UI:box(Root, "RailLine", 59, 38, 1, 0, "Line")
	local SidebarLine = UI:box(Root, "SidebarLine", 0, 38, 1, 0, "Line")
	window.rail = UI:box(Root, "Rail", 0, 38, 59, 0, nil, nil, "ScrollingFrame")
	local Tabs = UI:box(Root, "TabClip", 60, 38, 0, 0)
	Tabs.ClipsDescendants = true
	window.sidebar = UI:box(Tabs, "Items", 0, 0, 0, 0, nil, nil, "ScrollingFrame")
	window.menu = UI:box(Root, "Menu", 10, 0, 38, 34, "Control", 8, "TextButton")
	window.menu.Position = UDim2.new(0, 10, 1, -46)
	window.menuIcon = icon(UI, window.menu, "menu", "SecondaryTextColor")
	UI:hover(window.menu, window.menu)
	window.breadcrumb = UI:text(Root, "Breadcrumb", "", 0, 38, 0, 38, "PrimaryTextColor", false, 13, nil, "Breadcrumb")
	window.content = UI:box(Root, "Content", 0, 75, 0, 0, nil, nil, "ScrollingFrame")
	window.rail.ClipsDescendants = true
	window.sidebar.ClipsDescendants = true
	window.content.ClipsDescendants = true
	window.content.ScrollBarThickness = 2
	window.content.ScrollBarImageTransparency = 0.55
	window.Theme:bind(window.content, {ScrollBarImageColor3 = "SecondaryTextColor"})
	window.empty = UI:text(window.content, "Empty", "No matches", 12, 0, UI:span(24), 32)
	window.empty.Visible = false
	Header.init(window,options)
	do
		-- Match the search button footprint, even when the title bar is reordered.
		local b=UI:box(TitleBar,"Config",0,5,30,26,"Control",8,"TextButton")
		icon(UI,b,"folder","SecondaryTextColor")
		require(script.Parent.Hint).attach(window,{root=b,text="Configurations"},"Save, load or import a profile.")
		UI:hover(b,b)
		b.Activated:Connect(function() window:openProfiles(b) end)
		window.profileButton=b
	end
	if options.brand or options.account then
		local header=UI:box(Tabs,"Identity",0,0,0,52)
		local footer=UI:box(Tabs,"Account",0,0,0,52)
		local word=UI:box(header,"Brand",10,0,UI:span(20),50,nil,nil,"TextLabel")
		word.Text=options.brand or ""
		word.Font,word.TextScaled=Enum.Font.GothamBold,true
		UI:make("UITextSizeConstraint",word,{MaxTextSize=32,MinTextSize=9})
		window.Theme:bind(word,{TextColor3="PrimaryTextColor"})
		UI:box(footer,"Divider",6,0,UI:span(12),1,"Divider")
		UI:box(footer,"Dot",8,20,10,10,"PrimaryColor",7)
		UI:text(footer,"User",options.account or "",25,5,UI:span(31),24,"PrimaryTextColor",false,12,nil,"Controls",true)
		UI:text(footer,"Subtitle",options.subtitle or "Local profile",25,26,UI:span(31),17,"Muted",false,11,nil,"Controls",true)
		window.identity,window.account=header,footer
		window.hasBrand,window.hasAccount=options.brand~=nil,options.account~=nil
	end
	local SearchField = Search.create(window, TitleBar)
	window.menu.Activated:Connect(function()
		window:setSidebarCollapsed(not window.collapsed)
	end)

	function window:stopDrag(release)
		local drag = self.drag
		self.drag = nil
		if drag and drag.scroller and drag.scroller.Parent then drag.scroller.ScrollingEnabled = true end
		if drag and drag.finish then drag.finish(release) end
		if drag then self.SaveManager:changed() end
	end

	Dock.attach(window, {
		surface = Sidebar, railLine = RailLine, line = SidebarLine, tabs = Tabs,
		page = Page, rail = RailSurface, secondary = TabSurface,
	}, Screen, options)
	local watermarkClock = require(script.Parent.Watermark).attach(window, options)
	local stopTitle = require(script.Parent.Parent.Views.TitleMotion).attach(window, options)
	Resize.attach(window, options, Screen, TitleBar, SearchField, function(width, height, reveal)
		Header.place(window,width)
		Dock.layout(window, width, height, reveal)
	end)

	require(script.Parent.Visibility).attach(window, options)
	local events = {}
	events[1] = Input.InputChanged:Connect(function(input)
		local drag = window.drag
		if not drag then return end
		if input == drag.input or (drag.input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
			drag.move(input.Position, drag.origin)
		end
	end)
	events[2] = Input.InputEnded:Connect(function(input)
		Keybind.ended(window,input)
		local drag = window.drag
		if drag and (input == drag.input or (drag.input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then
			-- Cancellation, Escape and lost focus never commit a subtab drop.
			local release=if input.UserInputState==Enum.UserInputState.Cancel then nil else input.Position
			window:stopDrag(release)
		end
	end)
	events[3] = Input.InputBegan:Connect(function(input, handled)
		if input.KeyCode == Enum.KeyCode.Escape and window:cancelDockDrag() then return end
		if window.dismissConfirmation then
			if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB then
				window.dismissConfirmation()
				return
			elseif input.KeyCode == Enum.KeyCode.RightShift and not handled then
				window.dismissConfirmation()
			else
				return
			end
		end
		if window.searchExpanded and window.searchKey(input.KeyCode) then return end
		if input.KeyCode==Enum.KeyCode.Escape and window.pageFilterOpen and #window.overlays==0 then
			window:clearPageFilter()
			return
		end
		if window.header.search and options.searchShortcut ~= false and not handled and not window.hidden and not window.capturing
			and not Input:GetFocusedTextBox() and input.KeyCode==Enum.KeyCode.F
			and (Input:IsKeyDown(Enum.KeyCode.LeftControl) or Input:IsKeyDown(Enum.KeyCode.RightControl)) then
			Popup.close(window)
			if (Input:IsKeyDown(Enum.KeyCode.LeftShift) or Input:IsKeyDown(Enum.KeyCode.RightShift)) and not window.active.layout then
				window:openPageFilter()
			else window.openSearch() end
			return
		end
		if Keybind.input(window,input,handled) then return end
		if input.KeyCode == Enum.KeyCode.Escape then
			if #window.overlays > 0 then Popup.close(window, #window.overlays) else window.closeSearch() end
		elseif not handled and input.KeyCode == Enum.KeyCode.RightShift then
			window:setVisible(window.hidden == true)
		end
	end)
	events[4] = Input.WindowFocusReleased:Connect(function() window:stopCapture() window:stopDrag() Keybind.releaseAll(window) end)
	-- Explicit shutdown runs immediately, even with deferred signals. The
	-- Destroying hook covers hosts that remove the ScreenGui themselves.
	local function dispose()
		if window.destroyed then return false end
		window.destroyed = true
		window.cancelVisibility()
		for _, event in ipairs(events) do event:Disconnect() end
		table.clear(events)
		stopTitle()
		if watermarkClock then watermarkClock:Disconnect() watermarkClock=nil end
		window.stopFollowing()
		window.SaveManager:cancelAutoSave()
		window.SaveManager.autoSave = false
		window.drag, window.dismissConfirmation, window.hint = nil, nil, nil
		window.colorDraft, window.reflowMenu, window.addonBody = nil, nil, nil
		local cache = window.pickerCache
		window.pickerCache = nil
		if cache and cache.idle then cache.panel:Destroy() end
		table.clear(window.overlays)
		Notification.clear(window)
		Keybind.dispose(window)
		require(script.Parent.Parent.Modules.ColorMotion).dispose(window)
		for _,row in pairs(window.Flags) do
			if row.releaseRenderer then row.releaseRenderer() end
		end
		require(script.Parent.Parent.Modules.Pixel).dispose(UI)
		UI.Motion:destroy()
		window.Theme:destroy()
		table.clear(window.Flags)
		window.previewFlags, window.previewPages, window.recentPreviews = nil, nil, nil
		return true
	end
	window._dispose = dispose
	ScreenGui.Destroying:Connect(dispose)
end

return Window
