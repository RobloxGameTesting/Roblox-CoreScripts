local Package = script.Parent.Parent
local InputTypeConstants = require(Package.InputType).InputTypeConstants
local getInputGroup = require(Package.InputType).getInputGroup

local function isGamepadInput(input): boolean
	return getInputGroup(input) == InputTypeConstants.Gamepad
end

return isGamepadInput