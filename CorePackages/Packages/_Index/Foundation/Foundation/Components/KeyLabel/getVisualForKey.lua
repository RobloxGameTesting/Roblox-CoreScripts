local Foundation = script:FindFirstAncestor("Foundation")

local userInputService = require(Foundation.Utility.Wrappers).Services.UserInputService

local dict = {}

return function(key)
	if dict[key] then
		return dict[key]
	end

	local image = userInputService:GetImageForKeyCode(key)
	if image and image ~= "" then
		return {
			keyVisualType = "Image",
			size = UDim2.fromScale(0.7, 0.7),
			key = image,
		}
	end

	local str = userInputService:GetStringForKeyCode(key)
	local v = {
		keyVisualType = "String",
		size = UDim2.fromScale(0.8, 0.8),
		key = str or "",
	}

	dict[key] = v
	return v
end