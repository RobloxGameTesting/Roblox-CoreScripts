local UserInputService = game:GetService("UserInputService")

local isGamepadInput = require(script.Parent.isGamepadInput)

local function wasLastInputGamepad()
	local lastInputType = UserInputService:GetLastInputType()
	return isGamepadInput(lastInputType)
end

return wasLastInputGamepad