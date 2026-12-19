-- Run on the Play client. Returns measured screen pixels and the actual time
-- between rendered frames. A generated project may omit any of the designs.
return function(module)
	local L = require(module)
	local Run = game:GetService("RunService")
	local Popup = require(module.Components.Popup)
	local result = {scales={},alignments=0,labels=0,maxEdgeError=0,fonts={},frames={},popups=0,watermarks=0}
	local bytes, w
	local function settle()
		Run.PreRender:Wait()
		Run.PreRender:Wait()
	end
	local function check(a,b)
		local errorPx=math.abs(a-b)
		result.maxEdgeError=math.max(result.maxEdgeError,errorPx)
		assert(errorPx<=1.1,"Tab edge drift "..errorPx)
		result.alignments+=1
	end
	local function fits(label)
		local glyphs=label:FindFirstChild("Glyphs")
		if glyphs and glyphs.Visible then
			assert(glyphs.AbsoluteSize.X<=label.AbsoluteSize.X+2.1,"Bitmap clipping")
			assert(label.GlyphMask.Enabled,"Duplicate native text")
		else
			assert(label.TextFits,"Clipped "..label.Name.." / "..label.Text)
		end
		result.labels+=1
	end
	local function run()
		w=L.new({name="FidelityQA",title="Display",settingsTab=false,watermark=true,watermarkStyle=2,
			profileStore={read=function() return bytes end,write=function(json) bytes=json return true end}})
		local page=w:createTab({text="Study"})
		local card=page:createSection({text="Reference",id="section",tabs={"Basic","Motion"},
			type=L.types.Section[31] and 31 or nil})
		local s=card:tab("Basic")
		local bind=s:createKeybind({id="bind",text="Shortcut",type=L.types.Keybind[3] and 3 or nil,default="MouseButton2"})
		local swatches={}
		for _,i in ipairs({12,13}) do
			if L.pickerPopupTypes[i] then
				table.insert(swatches,s:createPicker({id="picker"..i,text="Palette "..i,popupType=i,motion=i==12,animation=0}))
			end
		end
		local strips={}
		for i=1,4 do
			strips[i]=w:createTabStrip(w.root,{type=i,tabs={"Display","Color","Keys"},animation=1,x=15,y=150+32*i,width=333})
		end
		w:mount()
		settle()
		for _,percent in ipairs({65,85,100,115,150}) do
			w:setScale(percent)
			settle()
			table.insert(result.scales,{requested=percent,effective=w.scale.Scale})
			for _,bar in ipairs(strips) do
				local left,right=bar.views.Display.button,bar.views.Keys.button
				local inset=bar==strips[2] and 2*w.scale.Scale or 0
				check(left.AbsolutePosition.X,bar.root.AbsolutePosition.X+inset)
				check(right.AbsolutePosition.X+right.AbsoluteSize.X,bar.root.AbsolutePosition.X+bar.root.AbsoluteSize.X-inset)
				for name,row in pairs(bar.views) do
					bar:select(name,true)
					check(row.button.AbsolutePosition.Y+row.button.AbsoluteSize.Y,bar.line.AbsolutePosition.Y+bar.line.AbsoluteSize.Y)
					fits(row.label)
				end
			end
			for _,p in ipairs(swatches) do
				p:open()
				settle()
				local panel=w.overlays[1].Panel
				local bar=panel.EditorTabs
				check(bar.AbsolutePosition.X-panel.AbsolutePosition.X,(panel.AbsolutePosition.X+panel.AbsoluteSize.X)-(bar.AbsolutePosition.X+bar.AbsoluteSize.X))
				for _,b in ipairs(bar:GetChildren()) do
					if b:IsA("TextButton") then fits(b.Caption) end
				end
				Popup.close(w,1,true)
				result.popups+=1
			end
		end
		w:setScale(100)
		local sample=w.UI:text(w.root,"ReferenceText","Il1 Oo0 MW 18:45",12,100,300,30,"PrimaryTextColor",false,12,nil,"Controls")
		for _,family in ipairs({"Builder Sans","Jura","Pixel"}) do
			w:setFont(family,"Regular")
			settle()
			fits(sample)
			local glyph=sample:FindFirstChild("Glyphs")
			local ink=glyph and glyph.Visible and glyph or nil
			result.fonts[family]={size=sample.TextSize,weight=sample.FontFace.Weight.Name,face=sample.FontFace.Family,
				bitmap=ink~=nil,width=ink and ink.AbsoluteSize.X or sample.TextBounds.X,height=ink and ink.AbsoluteSize.Y or sample.TextBounds.Y}
			if family=="Pixel" and w.UI.pixelAtlas then assert(ink,"Bitmap renderer missing") end
		end
		sample.Text="日本語"
		settle()
		assert(not sample:FindFirstChild("Glyphs") or not sample.Glyphs.Visible,"Missing Unicode fallback")
		w:setFont("Builder Sans","Regular")
		local tag=w.watermarkFrame
		for i=1,3 do
			w:setWatermarkStyle(i)
			w:setWatermarkFields({})
			w:setWatermark(true,"Short")
			settle()
			local compact=tag.AbsoluteSize.X
			w:setWatermark(true,"Long display caption for a design study")
			w:setWatermarkFields({"FPS","Ping","Date","Time","Build"})
			settle()
			assert(tag.AbsoluteSize.X>compact,"No watermark growth "..tag.AbsoluteSize.X)
			assert(tag.AbsolutePosition.X+tag.AbsoluteSize.X<=w.viewport.AbsolutePosition.X+w.viewport.AbsoluteSize.X+1,"Watermark outside viewport")
			fits(tag.Title)
			result.watermarks+=1
		end
		w:setWatermark(true,string.rep("Long ",45))
		settle()
		assert(tag.AbsoluteSize.X<=w.viewport.AbsoluteSize.X and tag.Title.ClipsDescendants)
		assert(not pcall(function() w:setWatermarkFields({"FPS","FPS"}) end))
		w:setTitleEffect("Wave + glimmer")
		bind:setListed(false)
		card:selectTab("Motion")
		local keys=require(module.Components.Keybind)
		local mouse={UserInputType=Enum.UserInputType.MouseButton2}
		assert(keys.input(w,mouse,false) and bind.down and not bind.hud.Visible,"Hidden mouse shortcut")
		keys.ended(w,mouse)
		assert(not bind.down)
		w.SaveManager:save("State")
		w:setTitleEffect("Still")
		bind:setListed(true)
		w:setWatermarkFields({})
		card:selectTab("Basic")
		w.SaveManager:load("State")
		assert(card.selectedTab=="Motion" and not bind.listed and bind.key=="MouseButton2")
		assert(w.titleEffect=="Wave + glimmer" and #w.watermarkFields==5 and w.watermarkStyle==3)
		result.restored=true
		local bar=strips[1]
		bar:select("Display",true)
		bar:select("Keys")
		bar:select("Color")
		bar:select("Display",true)
		local cap=bar.views.Keys.line
		local start=os.clock()
		bar:select("Keys")
		repeat
			local delta=math.round((os.clock()-start)*100000)/100
			table.insert(result.frames,{ms=delta,value=1+cap.Position.X.Scale/2})
			Run.PreRender:Wait()
		until os.clock()-start>.38
		assert(cap.Position==UDim2.fromOffset(0,0),"Unsettled transition")
		table.insert(result.frames,{ms=math.round((os.clock()-start)*100000)/100,value=1})
		w.UI.Motion.disabled=true
		bar:select("Color")
		settle()
		assert(bar.views.Color.line.Position==UDim2.fromOffset(0,0) and not w.title.Sweep.Enabled,"Reduced motion")
		w:setTitleEffect("Still")
		assert(not w.title:FindFirstChild("Baseline") and not w.title:FindFirstChild("Sweep"))
		return result
	end
	local ok,info=xpcall(run,debug.traceback)
	if w then w:destroy() assert(not w.UI.pixelAtlas,"Atlas leak") end
	assert(ok,info)
	return info
end
