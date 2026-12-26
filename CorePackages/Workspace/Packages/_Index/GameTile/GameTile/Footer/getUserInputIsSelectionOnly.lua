local UserInputService = game:GetService("UserInputService")

local function getUserInputIsSelectionOnly(): boolean
	return not UserInputService.TouchEnabled and not UserInputService.MouseEnabled
end

return getUserInputIsSelectionOnly