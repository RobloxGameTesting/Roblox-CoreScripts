local GuiService = game:GetService("GuiService")

local ReducedMotion = {}

function ReducedMotion.isEnabled()
	return GuiService.ReducedMotionEnabled
end

return ReducedMotion