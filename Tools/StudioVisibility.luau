-- Play client only. Use a disposable, mounted window with an isolated profile store.
-- Report synchronous setVisible cost and PreRender intervals separately, in ms.
return function(window, passes, subset)
	local run = game:GetService("RunService")
	local root, viewport = window.root, window.viewport
	local motion = window.UI.Motion
	local original, disabled = window.hideAnimation, motion.disabled
	local origin = root.Position
	passes = passes or 3
	assert(not window.hidden and root.Parent == viewport and root.Interactable, "Start on a settled, visible page")
	assert(passes >= 1 and passes % 1 == 0, "Expected a positive number of cycles")

	local function stats(values)
		table.sort(values)
		local function at(q)
			return math.round(values[math.ceil(#values*q)] * 100000) / 100
		end
		return {n = #values, med = at(.5), p95 = at(.95), peak = at(1)}
	end

	local function settled(show)
		return root.Visible == show and root.Interactable == show and window.hidden ~= show
			and root.Parent == viewport and root.Position == origin and not viewport:FindFirstChild("Transition")
	end

	local function cycle(style)
		local frames, cpu, elapsed = {}, {}, {}
		window:setHideAnimation(style)
		for i = 1, 2 * passes do
			local show = i % 2 == 0
			task.wait(.04)
			run.PreRender:Wait()
			debug.profilebegin("Leny." .. style .. (show and ".show" or ".hide"))
			local start = os.clock()
			window:setVisible(show)
			table.insert(cpu, os.clock() - start)
			debug.profileend()
			local duration = style == "Instant" and .045 or (show and .25 or .19) * (motion.speedFactor or 1)
			local last, extra = start, 2
			repeat
				run.PreRender:Wait()
				local now = os.clock()
				table.insert(frames, now - last)
				last = now
				if now >= start + duration then extra -= 1 end
			until (extra <= 0 and settled(show)) or last - start > duration + 2
			assert(settled(show), "Unsettled " .. style .. " on step " .. i)
			table.insert(elapsed, last - start)
		end
		return {frame = stats(frames), cpu = stats(cpu), elapsed = stats(elapsed)}
	end

	local function test()
		task.wait(.2)
		local out = {nodes = #root:GetDescendants(), viewport = tostring(viewport.AbsoluteSize)}
		local styles = subset or {"Instant", "Slide left", "Fade", "Zoom", "Slide up", "Slide down", "Slide right"}
		for _, style in ipairs(styles) do out[style] = cycle(style) end
		for i, style in ipairs(styles) do
			window:setHideAnimation(style)
			window:setVisible(false)
			run.PreRender:Wait()
			window:setVisible(true)
			run.PreRender:Wait()
			window:setVisible(false)
			run.PreRender:Wait()
			window:setHideAnimation(styles[i % #styles + 1])
			window:setVisible(true)
			task.wait(.25 * (motion.speedFactor or 1) + .15)
			assert(settled(true), "Interrupted " .. style)
			motion.disabled = true
			window:setVisible(false)
			assert(settled(false), "Reduced motion hide")
			window:setVisible(true)
			assert(settled(true), "Reduced motion show")
			motion.disabled = disabled
		end
		out.reversals = #styles
		return out
	end

	local ok, report = xpcall(test, debug.traceback)
	motion.disabled = disabled
	if not window.destroyed then
		window:setHideAnimation("Instant")
		window:setVisible(true)
		if window.finishVisibility then window.finishVisibility() end
		window:setHideAnimation(original)
	end
	if not ok then error(report, 0) end
	return report
end
