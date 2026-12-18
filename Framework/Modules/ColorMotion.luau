-- Serial state and sampling are independent of the picker window and editor.
local RunService=game:GetService("RunService")
local GuiService=game:GetService("GuiService")
local Motion={}
Motion.modes=table.freeze({"Linear","Oscillation","Rainbow"})

local function bounded(n,a,b)
	return type(n)=="number" and n>=a and n<=b
end
local function normalize(spec)
	assert(type(spec)=="table","Expected a color motion table")
	assert(type(spec.enabled)=="boolean","Expected enabled to be a boolean")
	assert(table.find(Motion.modes,spec.mode),"Unknown color motion mode")
	assert(bounded(spec.speed,.1,3),"Speed must be 0.1 to 3 cycles per second")
	local keys=spec.keyframes
	assert(type(keys)=="table" and #keys>=2 and #keys<=8,"Use two to eight color keyframes")
	local out={}
	for k in pairs(keys) do assert(bounded(k,1,#keys) and k%1==0,"Expected a keyframe list") end
	for i=1,#keys do
		local frame=keys[i]
		if typeof(frame)=="Color3" then frame={color=frame} end
		assert(type(frame)=="table","Expected a color keyframe")
		local color=frame.color
		if type(color)=="string" and color:match("^#%x%x%x%x%x%x$") then color=Color3.fromHex(color:sub(2)) end
		assert(typeof(color)=="Color3","Expected Color3 or #RRGGBB")
		local a=frame.transparency
		if a==nil then a=0 end
		assert(bounded(a,0,1),"Keyframe transparency must be 0 to 1")
		out[i]={color=color,transparency=a}
	end
	return {enabled=spec.enabled,mode=spec.mode,speed=spec.speed,keyframes=out}
end
function Motion.encode(state)
	local copy=normalize(state)
	for _,f in ipairs(copy.keyframes) do f.color="#"..f.color:ToHex() end
	return copy
end
function Motion.read(saved)
	local ok,value=pcall(Motion.encode,saved)
	if ok then return value end
end
local function merge(base,patch)
	assert(type(patch)=="table","Expected color motion options")
	local nextState=table.clone(base)
	for k,v in pairs(patch) do
		assert(base[k]~=nil,"Unknown color motion property "..tostring(k))
		nextState[k]=v
	end
	return normalize(nextState)
end
function Motion.defaults(options)
	if options.motion==nil or options.motion==false then return end
	assert(not options.key,"Animated pickers require an independent color, not a theme key")
	assert(options.onFrame==nil or type(options.onFrame)=="function","Expected an onFrame callback")
	local base=options.default or Color3.new(1,1,1)
	return merge({enabled=false,mode="Oscillation",speed=.5,keyframes={base,Color3.fromRGB(131,172,255)}},
		options.motion==true and {} or options.motion)
end
local function sample(state,t)
	local keys=state.keyframes
	if state.mode=="Oscillation" then t=.5-.5*math.cos(t*math.pi*2) end
	local index=t*(#keys-1)
	local left=math.min(#keys-1,math.floor(index)+1)
	local a,b=keys[left],keys[left+1]
	local fraction=index-left+1
	local color=state.mode=="Rainbow" and Color3.fromHSV(t,1,1) or a.color:Lerp(b.color,fraction)
	return color,a.transparency+(b.transparency-a.transparency)*fraction
end
local function stop(window)
	if window.colorClock then window.colorClock:Disconnect() window.colorClock=nil end
end
function Motion.dispose(window)
	stop(window)
	if window.colorPlayers then table.clear(window.colorPlayers) end
end
local function running(window,control,step)
	local players=window.colorPlayers
	players[control]=step
	if not next(players) then stop(window) return end
	if window.colorClock then return end
	local elapsed=0
	window.colorClock=RunService.Heartbeat:Connect(function(dt)
		if window.destroyed then stop(window) return end
		if not window.colorPlayback or window.hidden or not window.screenGui.Enabled or GuiService.ReducedMotionEnabled or window.UI.Motion.disabled then return end
		elapsed+=dt
		if elapsed<1/30 then return end
		local seconds=elapsed
		elapsed=0
		for _,advance in pairs(players) do advance(seconds) end
	end)
end

function Motion.attach(window,control,swatch,defaults,onFrame)
	window.colorPlayers=window.colorPlayers or {}
	local state=normalize(defaults)
	local phase=0
	local disposed=false
	local current,alpha
	local function paint(color,transparency)
		current,alpha=color,transparency
		local draft=window.colorDraft
		if not (draft and draft.owner==control and draft.showing) then
			swatch.BackgroundColor3=color
			swatch.BackgroundTransparency=transparency
		end
	end
	local function advance(dt)
		if disposed or window.destroyed then return end
		phase=(phase+dt*state.speed)%1
		paint(sample(state,phase))
		if onFrame then
			local ok,message=pcall(onFrame,current,alpha,control)
			if not ok then
				warn("[Leny] Color callback "..control.id.." disabled: "..tostring(message))
				onFrame=nil
			end
		end
	end
	function control:getCurrentColor() return current,alpha end
	function control:getMotion() return normalize(state) end
	function control:sampleColor(fraction)
		assert(bounded(fraction,0,1),"Sample a phase from 0 to 1")
		return sample(state,fraction)
	end
	function control:refreshMotion()
		if state.enabled then paint(sample(state,phase))
		else paint(self.value,self:getTransparency()) end
	end
	local function apply(nextState)
		state=nextState
		phase=0
		running(window,control,state.enabled and advance or nil)
		control:refreshMotion()
		if control.motionLabel then
			window.Theme:bind(control.motionLabel,{TextColor3=state.enabled and "PrimaryColor" or "Muted"})
		end
	end
	function control:setMotion(patch)
		assert(not disposed and not window.destroyed,"Picker has been released")
		apply(merge(state,patch))
		if self.save then window.SaveManager:changed() end
	end
	function control:setKeyframe(index,color,transparency)
		assert(bounded(index,1,#state.keyframes) and index%1==0,"Unknown keyframe")
		local frames=table.clone(state.keyframes)
		frames[index]={color=color,transparency=transparency or frames[index].transparency}
		self:setMotion({keyframes=frames})
	end
	function control:resetMotion() self:setMotion(defaults) end
	local function release()
		if disposed then return end
		disposed=true
		running(window,control,nil)
	end
	control.releaseMotion=release
	control.root.Destroying:Connect(release)
	if window.pageBuild then table.insert(window.pageBuild.undo,release) end
	apply(state)
end
return Motion
