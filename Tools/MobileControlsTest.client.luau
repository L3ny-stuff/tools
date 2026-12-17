-- Optional LocalScript in LenyExamples. Enable this sample alone for a manual Play test.
-- Add StudioMobileControls as a child ModuleScript. Keep the library beside this script.
local Library = script.Parent:WaitForChild("Leny")
local session = require(script:WaitForChild("StudioMobileControls"))(Library, true)
script.Destroying:Connect(function()
	session:destroy()
end)
