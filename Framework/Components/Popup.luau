local Popup = {}
local Section = require(script.Parent.Section)
local offset = UDim2.fromOffset

function Popup.close(window, depth, immediate)
	if window.hint then window.hint.panel:Destroy() window.hint=nil end
	if window.dismissConfirmation then window.dismissConfirmation() end
	if window.colorDraft and window.colorDraft.depth >= (depth or 1) then window.colorDraft.cancel() end
	local motion = window.UI.Motion
	for i = #window.overlays, depth or 1, -1 do
		local layer = table.remove(window.overlays)
		if window.drag and window.drag.object:IsDescendantOf(layer) then window:stopDrag() end
		-- Return the persistent rows before destroying the overlay. A nested
		-- dropdown or picker (depth 2) must leave its parent's menu intact.
		if i == 1 then
			window.reflowMenu = nil
			if window.selectorPanel then window:returnSubtabs() end
		end
		if i == 1 and window.addonBody then
			window.addonBody.Visible = false
			if window.addonBody.Parent and window.root.Parent then window.addonBody.Parent = window.root end
			window.addonBody = nil
		end
		local arrow=window.menuArrows and window.menuArrows[i]
		if arrow then
			window.menuArrows[i]=nil
			if arrow.icon.Parent and not window.destroyed then motion:play(arrow.icon,arrow.seconds,{Rotation=0}) end
		end
		local panel = layer:FindFirstChild("Panel")
		local scale = panel and panel:FindFirstChild("Reveal")
		local cache = window.pickerCache
		local function release()
			if not layer.Parent then return end
			if cache and cache.panel == panel and window.pickerCache == cache and
				not window.destroyed and cache.owner.root.Parent and panel.Parent == layer then
				panel.Parent = nil
				cache.idle = true
			end
			layer:Destroy()
		end
		if not immediate and panel and panel:GetAttribute("Fold") and motion:duration(.1)>0 then
			layer.Interactable=false
			layer.ZIndex=9
			local dismiss=layer:FindFirstChild("HitArea")
			if dismiss then dismiss.Visible=false end
			local closing=motion:play(panel,.1,{Size=offset(panel.Size.X.Offset,0)})
			closing.Completed:Once(release)
		elseif not immediate and scale and panel:GetAttribute("Animation")~=0 and motion:duration(0.11) > 0 then
			layer.Interactable = false
			layer.ZIndex = 9
			local dismiss = layer:FindFirstChild("HitArea")
			if dismiss then dismiss.Visible = false end
			motion:play(panel,0.11,{BackgroundTransparency=0.45})
			motion:play(scale, 0.11, {Scale = scale.Scale*0.955}, Enum.EasingStyle.Sine)
			task.delay(0.11*(motion.speedFactor or 1), release)
		else
			release()
		end
	end
end

-- Work in unscaled coordinates. Cascades prefer the outside edge of their
-- parent card, then flip to the other side when the viewport is narrow.
local function place(window, panel, anchor, width, height, dockEdge)
	local scale = window.scale.Scale
	local origin = window.root.AbsolutePosition
	local available = window.viewport.AbsoluteSize / scale
	local limit = (window.viewport.AbsolutePosition-origin)/scale + Vector2.new(8,8)
	local left,top = limit.X,limit.Y
	local right,bottom = left+available.X-16,top+available.Y-16
	-- Keep the entire color footer reachable even in a short viewport.
	local fit = math.min(1,math.max(1,available.X-16)/width,math.max(1,available.Y-16)/height)
	panel:SetAttribute("Fit",fit)
	local reveal = panel:FindFirstChild("Reveal")
	if reveal and reveal:GetAttribute("Fit")~=fit then
		reveal:SetAttribute("Fit",fit)
		window.UI.Motion:play(reveal,0.12,{Scale=fit})
	end
	local actualWidth,actualHeight = width,height
	width,height = width*fit,height*fit
	local a = (anchor.AbsolutePosition-origin)/scale
	local size = anchor.AbsoluteSize/scale
	local x,y = a.X+size.X-width, a.Y+size.Y+5
	local parent = anchor:FindFirstAncestor("Panel")
	local side = not dockEdge and (parent ~= nil or anchor.Name=="More" or anchor.Name=="Swatch" or anchor.Name=="HitArea")
	local ax,ay = 1,0
	if dockEdge then
		-- Horizontal tab menus open toward the page, including on a detached rail.
		-- Flip at a viewport edge if the other side has more room.
		local above, below = a.Y - top - 6, bottom - a.Y - size.Y - 6
		local up = dockEdge == "Bottom"
		if up and above < height and above < below then up = false
		elseif not up and below < height and below < above then up = true end
		x, ax = a.X, 0
		y, ay = up and a.Y - height - 6 or a.Y + size.Y + 6, up and 1 or 0
	elseif side then
		local edge = parent or anchor
		local edgeX = (edge.AbsolutePosition.X-origin.X)/scale
		local after = edgeX+edge.AbsoluteSize.X/scale+7
		local before = edgeX-width-7
		local flip = after+width>right and (before>=left or edgeX-left>right-after)
		x, y = flip and before or after, a.Y-9
		ax,ay = flip and 1 or 0,math.clamp((a.Y+size.Y/2-y)/height,0,1)
	elseif y+height>bottom and a.Y-top>bottom-y then
		y,ay = a.Y-height-5,1
	end
	x = math.clamp(x,left,math.max(left,right-width))
	y = math.clamp(y,top,math.max(top,bottom-height))
	if side then ay=math.clamp((a.Y+size.Y/2-y)/height,0,1) end
	panel.AnchorPoint = Vector2.new(ax,ay)
	panel.Size = offset(actualWidth,actualHeight)
	panel.Position = offset(window.sizeX+x+width*ax,window.sizeY+y+height*ay)
end

Popup.place = place

function Popup.open(window, anchor, width, height, depth, color, dockEdge, animation, reuse)
	Popup.close(window, depth, true)
	local UI = window.UI
	if animation~=0 then animation=UI.Motion.popup or animation end
	if UI.Motion:duration(1)==0 then animation=0 end
	local Layer = UI:box(window.root, "Overlay", -window.sizeX, -window.sizeY, window.sizeX * 3, window.sizeY * 3)
	local Dismiss = UI:hit(Layer, 1, 1)
	local view = window.viewport
	local safe = (view.AbsolutePosition-window.root.AbsolutePosition)/window.scale.Scale
	Dismiss.Position = offset(window.sizeX+safe.X,window.sizeY+safe.Y)
	Dismiss.Size = offset(view.AbsoluteSize.X/window.scale.Scale,view.AbsoluteSize.Y/window.scale.Scale)
	-- Keep active menus above notifications and below the confirmation veil.
	Layer.ZIndex = 30 + depth
	Dismiss.Activated:Connect(function() Popup.close(window, depth) end)
	local Panel = reuse or UI:box(Layer, "Panel", 0, 0, width, height, color or "Section", (dockEdge=="List" or dockEdge=="Bind") and 0 or 11, "TextButton")
	if reuse then Panel.Parent = Layer Panel.Rotation = 0 end
	Panel.ZIndex = 2
	place(window, Panel, anchor, width, height, dockEdge)
	if not reuse then
		UI:outline(Panel)
		UI.surfaces:attach(Panel,"popups",10)
	end
	local fit = Panel:GetAttribute("Fit")
	local Reveal = reuse and Panel.Reveal or UI:make("UIScale", Panel, {Name = "Reveal", Scale = fit*(depth>1 and 0.90 or 0.94)})
	Reveal:SetAttribute("Fit",fit)
	Panel:SetAttribute("Animation",animation)
	Panel.BackgroundTransparency=0.34
	if animation==nil then
		UI.Motion:play(Panel,0.14,{BackgroundTransparency=0})
		UI.Motion:play(Reveal, 0.21, {Scale = fit}, Enum.EasingStyle.Quart)
	else
		if animation~=0 then UI.Motion:play(Panel,0.14,{BackgroundTransparency=0}) end
		require(script.Parent.Parent.Modules.Effects).panel(UI,Panel,animation)
	end
	table.insert(window.overlays, Layer)
	return Panel
end

function Popup.menu(window, build, anchor, owner)
	local Panel = Popup.open(window, anchor, 261, 324, 1)
	local UI, groups = window.UI, {}
	local function reflow()
		if not Panel.Parent or not anchor.Parent then return end
		local height = Section.layoutPopup(groups)
		if Panel.Parent and anchor.Parent then place(window, Panel, anchor, 261, height) end
	end
	local prefix = owner and "Addons/" .. owner .. "/" or "Popup/"
	local function createSection(title, index)
		local group = setmetatable({
			window = window, root = Panel, width = 237, rows = {}, depth = 2, reflow = reflow,
			id = prefix .. (owner and (index .. "/") or "") .. title,
		}, Section)
		local titleLabel = UI:caption(Panel, "Title", title, 12, 0, 237, 20, "PrimaryTextColor", nil, nil, "Section titles")
		groups[index] = {
			section = group, heading = titleLabel.Parent,
			divider = index > 1 and UI:box(Panel, "Divider", 12, 0, 237, 1, "Divider"),
		}
		return group
	end
	for index, spec in ipairs(build) do
		local section = createSection(spec.text, index)
		for _, options in ipairs(spec.rows) do
			local id = options.flag or section.id .. "/" .. (options.id or options.text)
			local copy = table.clone(options)
			copy.id = id
			local shortcut = options.kind == "Keybind"
			if shortcut then
				-- The shortcut survives closing the menu. Recreate only its row.
				local existing = window.Flags[id]
				if existing and existing.popupBinding then copy.binding = existing end
			end
			local remember = options.save ~= false and not shortcut and options.kind ~= "Action" and options.kind ~= "Buttons"
				and options.kind ~= "ButtonColumn" and options.kind ~= "ButtonColumns"
			if not remember then
				window.popupValues[id] = nil
			end
			local saved = window.popupValues[id]
			if saved ~= nil then
				if copy.kind == "ColorPicker" and type(saved) == "string" then
					saved = saved:match("^#%x%x%x%x%x%x$") and Color3.fromHex(saved:sub(2)) or nil
				end
				-- Only toggles accept state. Slider numbers, lists and text belong in default.
				if copy.kind == "Toggle" then
					copy.state = saved
				elseif copy.kind ~= "ColorPicker" or typeof(saved) == "Color3" then
					copy.default = saved
				end
			end
			if remember then
				copy.callback = function(value, control)
					window.popupValues[id] = value
					if options.callback then options.callback(value, control) end
				end
			end
			local control = window:addControl(section, copy)
			-- A keybind has a separate row ID. Only the persistent binding owns its flag.
			if shortcut and not options.binding then control.popupBinding = true end
			window.Flags[section.rows[#section.rows].id] = nil
			for _, child in ipairs(control.buttons or {}) do window.Flags[child.id] = nil end
		end
	end

	window.reflowMenu = reflow
	reflow()
	return Panel
end

return Popup
