local parent = script.Parent
local parent2 = parent.Parent

local GuiService = game:GetService("GuiService")
local Properties = require(parent2.Properties)

local function getThumbstickInputFromDirectionalInput(keyCode, y: number)
	local vector2 = Vector2.zero
	if keyCode == Enum.KeyCode.ButtonUp then
		vector2 = Vector2.new(0, y)
	elseif keyCode == Enum.KeyCode.ButtonDown then
		vector2 = Vector2.new(0, -y)
	elseif keyCode == Enum.KeyCode.ButtonLeft then
		vector2 = Vector2.new(-y, 0)
	elseif keyCode == Enum.KeyCode.ButtonRight then
		vector2 = Vector2.new(y, 0)
	end
	return vector2
end

return getThumbstickInputFromDirectionalInput