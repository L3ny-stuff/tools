-- Exercise real Settings controls, reusable action layouts and a fresh window.
-- Use a separate window so the existing Instant-mode checks stay deterministic.
local function feedbackChecks(L,windows)
	local raw
	local function open()
		local w=L.new({name="FeedbackReview"..#windows,sizeX=510,sizeY=570,
			header={subtabs="Page",subtabType=9},appearanceSettings=true,
			profileStore={read=function() return raw end,write=function(x) raw=x return true end}})
		table.insert(windows,w)
		local tab=w:createTab({text="Test"})
		local sec=tab:createSubTab({text="Main"}):createSection({text="Controls"})
		sec:createScalePicker({id="legacy"})
		for _,name in ipairs({"Overview","Configuration","Notifications","General settings","Display"}) do
			tab:createSubTab({text=name,group="Preferences"}):createSection({text=name})
		end
		w:mount()
		w.viewport.Size=UDim2.fromOffset(1620,980)
		task.wait(.12)
		return w
	end
	local w=open()
	local motion=w.UI.Motion
	local animate=motion:duration(1)>0
	local function resize(x,inline,expected)
		w:applyLayout({width=x,header=w:getLayout().header})
		assert(w.groupsInline==inline,"Unexpected group layout at "..x)
		local count=0
		for _,entry in ipairs(w.tabRows) do
			local pad=entry.button:FindFirstChild("SubtabEntrance")
			if pad then
				assert(entry.button.Visible and motion.tabReveals[entry.button])
				count+=1
			end
		end
		assert(count==(animate and expected or 0),"Unexpected reveal count "..count.." at "..x)
	end
	resize(510,false,0)
	resize(1200,true,5)
	local active=motion.tabReveals
	resize(1120,true,5)
	assert(active==motion.tabReveals,"Same layout restarted the animation")
	resize(530,false,1)
	resize(1040,true,5)
	task.wait(.4)
	assert(not motion.tabReveals and not w.root:FindFirstChild("SubtabEntrance",true))
	resize(530,false,1)
	w:setAppearanceOptions({motionSpeed="Off"})
	assert(not motion.tabReveals and not w.root:FindFirstChild("SubtabEntrance",true))
	resize(1000,true,0)
	w:setAppearanceOptions({motionSpeed="Normal"})
	local menuId,fieldId="Settings/Window/UI scale","Settings/Window/Exact scale (%)"
	w:openSettings("General")
	task.wait(.3)
	local menu,field=w.Flags[menuId],w.Flags[fieldId]
	local function check(window,percent)
		local flags=window.Flags
		local text=percent.."%"
		assert(window.uiScale==percent and flags.legacy.value==percent,"Scale mismatch at "..text)
		assert(flags[menuId].value==text and flags[fieldId].input.Text==text and flags[fieldId].value==text,"Scale display mismatch at "..text)
	end
	local function enter(text,commit,expected)
		local before=w.uiScale
		field.input:CaptureFocus()
		task.wait()
		field.input.Text=text
		task.wait()
		assert(w.uiScale==before,"Window moved while typing")
		field.input:ReleaseFocus(commit)
		task.wait()
		task.wait()
		check(w,expected)
	end
	check(w,100)
	enter("113%",true,113)
	menu:open()
	assert(menu.panel.List:FindFirstChild("113%"))
	w:setScale(100)
	menu:open()
	assert(not menu.panel.List:FindFirstChild("113%"))
	menu:set("125%")
	check(w,125)
	enter(" 113 ",false,113)
	for _,bad in ipairs({"","151","64","67.5","bad"}) do enter(bad,true,113) end
	local p=w.SaveManager:save("Scale")
	assert(p.layout.uiScale==113 and not p.values[menuId] and not p.values[fieldId])
	for _,v in ipairs({65,150,100}) do w:setScale(v) check(w,v) end
	w.SaveManager:load("Scale")
	check(w,113)
	w:destroy()
	local other=open()
	other.SaveManager:load("Scale")
	other:openSettings("General")
	check(other,113)
	other:destroy()
	return {animated=animate,resizes=7,interruptions=true,motionOff=true,invalid=5,preset=125,exact=113,reload=true}
end

return function(module)
	local L=require(module)
	local raw,windows=nil,{}
	local report={invalid=0,windowValues=0,sidebarValues=0}
	local function open()
		local w=L.new({name="SettingsReview"..#windows,quickProfiles=true,appearanceSettings=true,saveDesign=true,
			brand="Toolkit",account="Example",pageAnimation="Instant",animation=0,sizeX=840,sizeY=630,
			profileStore={read=function() return raw end,write=function(value) raw=value return true end}})
		table.insert(windows,w)
		local tab=w:createTab({text="Demo",category="Library"})
		local p=tab:createSubTab({text="Main"})
		local c=p:createSection({text="Levels"})
		local level=c:createSlider({text="Level",id="level",default=40})
		local function action(name,value)
			return {text=name,id=name,callback=function() level:set(value) end}
		end
		local stack=c:createButtonColumn({id="stack",buttons={action("Soft",10),action("Loud",90)}})
		local cols=c:createButtonColumns({id="cols",columns={
			{action("First",1),action("Second",2),action("Third",3)},
			{animation=3,buttons={action("Next",11),action("Last",12)}},
		}})
		local t=c:createToggle({text="Options",id="opts"})
		t:createButtonColumn({id="stack",buttons={action("Soft",21),action("Loud",22)}})
			:createButtonColumns({id="cols",columns={{action("Next",31)},{action("Last",32)}}})
		local other=w:createTab({text="Other",category="Library",indent=true})
		other:createSection({text="Details"}):createLabel({text="Other"})
		w:mount()
		return w,c,stack,cols,t
	end
	local function reject(fn)
		assert(not pcall(fn),"Bad input accepted")
		report.invalid+=1
	end
	local function run()
		local w,c,stack,cols,t=open()
		local listColor=Color3.fromHex("1A1D21")
		assert(w.Theme.Sidebar==listColor and w.root.Sidebar.TabBackground.BackgroundColor3==listColor)
		local railColor=Color3.fromHex("20252B")
		assert(w.Theme.Rail==railColor and w.root.Sidebar.RailBackground.BackgroundColor3==railColor)
		assert(w.Theme.Page==Color3.fromHex("1B1E22"))
		report.iconRail=w.Theme.Rail:ToHex():upper()
		report.tabList=w.Theme.Sidebar:ToHex():upper()
		local Policy=require(module.Modules.LayoutPolicy)
		local policy=Policy.resolve({railRatio=.205})
		assert(policy.railRatio==.205)
		reject(function() Policy.resolve({railRatio=.31}) end)
		reject(function() Policy.resolve({gap=2.5}) end)
		local f=w.Flags
		local h,gap=stack.buttonHeight,stack.gap
		assert(stack.height==2*h+gap and stack.buttons[2].root.Position.Y.Offset==h+gap)
		assert(cols.height==3*h+2*gap and cols[2].buttons[2].animation==3 and cols[2].buttons[1].root.Position.X.Scale==.5)
		stack:press(2)
		assert(f.level.value==90)
		t:getAddon("stack"):press(1)
		assert(f.level.value==21)
		t:getAddon("cols")[2]:press(1)
		assert(f.level.value==32)
		assert(#w:findControls("Third")>=1)
		w:filterPage("Last","Button")
		assert(cols.height==h and f.Last.root.Position==UDim2.fromOffset(0,0) and f.Last.root.Size.X.Scale==1)
		assert(not stack.root.Visible and not f.Next.root.Visible)
		cols[2]:press(2)
		assert(f.level.value==12)
		w:filterPage("zzzz","Button")
		assert(not cols.root.Visible)
		w:clearPageFilter()
		assert(cols.height==3*h+2*gap and f.Last.root.Position.Y.Offset==h+gap and f.Last.root.Position.X.Scale==.5)
		local n=#c.rows
		local a={id="dup",text="Duplicate",callback=function() end}
		reject(function() c:createButtonColumns({id="bad",columns={{a},{a}}}) end)
		reject(function() c:createButtonColumns({{a},{}}) end)
		reject(function() c:createButtonColumn({}) end)
		reject(function() c:createButtonColumn({a,{text="Missing"}}) end)
		assert(#c.rows==n and not f.dup and not f.bad)
		report.columns=true
		local legacy=w.SaveManager:save("Defaults")
		-- Simulate a profile made before these layout fields were available.
		legacy.layout.presetButtons,legacy.layout.headingPlacement=nil,nil
		for _,key in ipairs({"showBadge","showIndent","showCategories","selectionFade","showProfileName","showFooter","footerTitle","footerSubtitle"}) do
			legacy.layout.header[key]=nil
		end
		assert(w:openSettings("Layout & style"))
		local pair=f["appearance.presets.1"]
		assert(not pair.vertical and w.headingPlacement=="Auto")
		f["appearance.presetButtons"]:set("Column")
		assert(pair.vertical and pair.buttons[2].root.Position.Y.Offset>0)
		f["appearance.headingPlacement"]:set("Above")
		assert(c.root:FindFirstChild("Card") and c.onyx)
		f["appearance.preset.Onyx"]:press()
		assert(w.presetButtons=="Column" and w.headingPlacement=="Auto")
		f["appearance.headingPlacement"]:set("Inside")
		assert(not c.root:FindFirstChild("Card"))
		assert(w:openSettings("Header"))
		f["header.configs"]:set(true)
		w:selectTab(1)
		local ui=w.dockUI
		assert(w.sideToolbar and ui.accountRow.Visible and w.nav[1].caption.Visible)
		local original=w.rail.Size.Y.Offset
		assert(w.rail.Position.Y.Offset==58)
		local compact=original+22
		local keys={"showBadge","showIndent","showCategories","showFooter","selectionFade","showProfileName"}
		for _,key in ipairs(keys) do
			f["header."..key]:set(false)
			assert(w.header[key]==false,key)
			report.sidebarValues+=1
		end
		assert(not ui.monogram.Parent.Visible and w.title.Position.X.Offset==12 and not w.nav[1].caption.Visible)
		assert(not w.nav[1].wash.Enabled and w.nav[2].button.Position.X.Offset==10)
		assert(not ui.accountRow.Visible and w.rail.Size.Y.Offset==compact+54)
		assert(w.rail.Position.Y.Offset==36 and ui.line.Position.Y.Offset==33)
		assert(w.menu.Position.Y.Offset==w.sizeY-42 and w.rail.Position.Y.Offset+w.rail.Size.Y.Offset==w.sizeY-47)
		f["header.subtitle"]:set("Workspace")
		assert(w.rail.Position.Y.Offset==46 and w.rail.Size.Y.Offset==original+66 and ui.tagline.Visible)
		f["header.subtitle"]:set("")
		local hidden=w.SaveManager:save("No identity")
		for _,key in ipairs({"showBadge","showFooter"}) do
			assert(hidden.layout.header[key]==false and hidden.design.header[key]==false)
			assert(hidden.values["header."..key]==nil)
		end
		local loaded=open()
		loaded.SaveManager:load("No identity")
		assert(loaded.sideToolbar and not loaded.dockUI.accountRow.Visible and not loaded.dockUI.monogram.Parent.Visible)
		assert(loaded.rail.Position.Y.Offset==36 and loaded.rail.Size.Y.Offset==compact+54)
		loaded:openSettings("Header")
		assert(loaded.Flags["header.showBadge"].value==false and loaded.Flags["header.showFooter"].value==false)
		report.compact=true
		assert(w.profileButton.Size.X.Offset==30 and not w.profileCaption.Visible)
		f["header.footerTitle"]:set("Workspace")
		f["header.footerSubtitle"]:set("Local")
		f["header.showFooter"]:set(true)
		assert(ui.footerName.Text=="Workspace" and ui.footerNote.Text=="Local" and w.rail.Size.Y.Offset==compact)
		f["header.showFooterIcon"]:set(false)
		assert(not ui.footerInitials.Parent.Visible and ui.footerName.Visible and ui.footerName.Position.X.Offset==6)
		f["header.showFooterText"]:set(false)
		assert(not ui.accountRow.Visible and not ui.footerName.Visible and not ui.footerNote.Visible)
		assert(w.rail.Size.Y.Offset==compact+54)
		f["header.showFooterIcon"]:set(true)
		assert(ui.accountRow.Visible and ui.footerInitials.Parent.Visible and not ui.footerName.Visible)
		report.footer=true
		assert(w:openSettings("Effects"))
		f["effects.window"]:set("Both")
		local values={windowGlowOpacity=27,windowGlowBlur=14,windowGlowSpread=3,windowShadowBlur=21,windowShadowOffset=-2,windowShadowSpread=4}
		for key,v in pairs(values) do
			f["effects."..key]:set(v)
			assert(w:getSurfaceEffects()[key]==v,key)
			report.windowValues+=1
		end
		w:setSurfaceEffects({glowBlur=6,glowOpacity=99,shadowBlur=9})
		local function layers(win)
			local glow,shadow=win.root.Glow,win.root.UIShadow
			assert(glow.BlurRadius.Offset==14 and glow.Spread.X.Offset==3 and math.abs(glow.Transparency-.73)<.001)
			assert(shadow.Offset.Y.Offset==-2 and shadow.Spread.X.Offset==4 and shadow.BlurRadius.Offset==21)
		end
		layers(w)
		reject(function() w:setHeader({showBadge=true,showFooter="off"}) end)
		reject(function() w:setSurfaceEffects({windowGlowBlur=31,windowShadowSpread=-1}) end)
		reject(function() w:setAppearanceOptions({presetButtons="Grid"}) end)
		assert(not w.header.showBadge and w:getSurfaceEffects().windowGlowBlur==14)
		w:selectTab(1)
		local profile=w.SaveManager:save("Custom")
		assert(profile.values.level==12 and not profile.values.stack and not profile.values.Last and not profile.values["effects.windowGlowBlur"])
		assert(profile.design.appearanceOptions.presetButtons=="Column" and profile.design.header.showBadge==false)
		f["effects.resetWindow"]:press()
		assert(w:getSurfaceEffects().windowGlowBlur=="Auto" and w:getSurfaceEffects().glowBlur==6)
		w.SaveManager:load("Defaults")
		assert(not pair.vertical and w.header.showBadge and w.headingPlacement=="Auto" and w.root.Glow.BlurRadius.Offset==18)
		local other,section=open()
		other.SaveManager:load("Custom")
		assert(other.presetButtons=="Column" and other.headingPlacement=="Inside" and not section.root:FindFirstChild("Card"))
		assert(other.Flags.level.value==12 and not other.header.showBadge and other.header.footerSubtitle=="Local")
		layers(other)
		other:openSettings("Effects")
		assert(other.Flags["effects.windowGlowBlur"].value==14)
		other:openSettings("Layout & style")
		assert(other.Flags["appearance.presets.1"].vertical)
		other:openSettings("Header")
		assert(not other.Flags["header.showFooterText"].value and other.Flags["header.showFooterIcon"].value)
		assert(not other.Flags["header.showBadge"].value and other.Flags["header.footerTitle"].value=="Workspace")
		-- Destructive actions must never run from stored values or on first press.
		assert(other:openSettings("General"))
		local id="Settings/Keybinds/Destroy UI"
		local destroy=assert(other.Flags[id],"Missing Destroy UI")
		assert(destroy.important and not destroy.save and destroy.kind=="Action")
		local snapshot=other.SaveManager:save("Before closing")
		assert(snapshot.values[id]==nil and not other.dismissConfirmation)
		destroy:press()
		local dialog=other.root.Confirmation.Dialog
		assert(dialog.Confirm.Text=="Destroy UI" and dialog.Cancel.Text=="Cancel")
		destroy:press()
		assert(other.root.Confirmation.Dialog==dialog,"Repeated press stacked dialogs")
		other.dismissConfirmation()
		assert(other.screenGui.Parent and not other.root:FindFirstChild("Confirmation"))
		other.SaveManager:load("Before closing")
		assert(other.screenGui.Parent and not other.dismissConfirmation and other.Flags.level.value==12)
		local saved=raw
		local released=0
		local hold=other:bindKey({id="test.hold",text="Hold",mode="Hold",default="F6",
			callback=function(active) if active==false then released+=1 end end})
		hold.down,hold.active=true,true
		local toast=other:notify({id="test",text="Before close",duration=30})
		local oldTimer=toast.timer
		other:notify({id="test",text="Updated",duration=30})
		assert(coroutine.status(oldTimer)=="dead" and #other.notices==1)
		other.SaveManager:setAutoSave(true,10)
		other.Flags.level:set(21)
		local pending=assert(other.SaveManager.pendingSave)
		local timer=toast.timer
		other:destroy()
		other:destroy()
		assert(released==1 and not hold.down and not hold.active)
		assert(coroutine.status(pending)=="dead" and coroutine.status(timer)=="dead")
		assert(other.destroyed and not other.SaveManager.pendingSave and not toast.timer)
		assert(not next(other.overlays) and not next(other.Flags) and not next(other.bindings) and not next(other.notices))
		assert(not other.UI.Motion.clock and not next(other.Theme._listeners) and not next(other.Theme._bindings))
		report.cleanup={holdReleases=released,timers=true,repeated=true,registries=true}
		assert(not other.screenGui.Parent and w.screenGui.Parent and raw==saved,"Window cleanup affected another window or storage")
		report.destroyUI={cancel=true,singlePrompt=true,profile=true,isolated=true}
		report.legacy=true
		report.profile=true
		w:selectTab(1)
		report.docked=0
		for _,layout in ipairs({"Sidebar","Frost","Crossbar","Shelf"}) do
			w:setLayoutMode(layout)
			w:setHeader({titlePlacement="Top bar",tabDisplay="Icons",subtabs="Dock",showBadge=true,showFooter=true,showFooterIcon=true,showFooterText=true})
			assert(w.identity.Visible and w.account.Visible,layout)
			local before=w.sidebar.Size.Y.Offset
			w:setHeader({showBadge=false,showFooter=false})
			assert(not w.identity.Visible and not w.account.Visible and w.sidebar.Size.Y.Offset==before+105,layout)
			w:setHeader({showFooter=true,showFooterIcon=false})
			assert(not w.account.Dot.Visible and w.account.User.Visible and w.account.User.Position.X.Offset==8,layout)
			w:setHeader({showFooterText=false})
			assert(not w.account.Visible and w.sidebar.Size.Y.Offset==before+105,layout)
			report.docked+=1
		end
	end
	local ok,err=xpcall(function()
		run()
		report.feedback=feedbackChecks(L,windows)
	end,debug.traceback)
	for _,w in ipairs(windows) do if w.screenGui.Parent then w:destroy() end end
	assert(ok,err)
	return report
end
