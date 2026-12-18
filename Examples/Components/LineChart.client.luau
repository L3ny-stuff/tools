-- Drag the cursor. Append a sample and inspect both values.
local Leny = require(script.Parent:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Library = Leny.new({
	name = "LenyExampleLineChart",
	title = "Line chart",
	settingsTab = false,
})

local Tab = Library:createTab({text = "General"})
local Section = Tab:createSection({text = "Line chart"})

local Chart = Section:createLineChart({
	id = "demo.chart", text = "Latency", suffix = " ms", limit = 8,
	series = {
		{name = "Client", values = {14, 18, 12, 23, 16}},
		{name = "Server", values = {31, 24, 32, 29, 26}},
	},
	callback = function(x, control)
		print("Values", table.unpack(control:sample(x)))
	end,
})

Section:createButton({text = "Append", callback = function()
	Chart:append({20, 27})
end})

Library:mount()
