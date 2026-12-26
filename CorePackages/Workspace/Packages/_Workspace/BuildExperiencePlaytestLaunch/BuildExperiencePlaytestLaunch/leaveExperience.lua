local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local function leaveExperience(callback)
	GuiService.SelectedCoreObject = nil

	for _ = 1, 2 do
		RunService.RenderStepped:Wait()
	end

	if callback then
		callback()
	end

	game:Shutdown()
end

return leaveExperience