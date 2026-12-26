local parent = script.Parent
local parent2 = parent.Parent

local GuiService = game:GetService("GuiService")
local Properties = require(parent2.Properties)

local function getMaxSpeed()
	local magnitude = GuiService:GetScreenResolution().Magnitude
	return magnitude * Properties.MaxSpeedRelative
end

return getMaxSpeed