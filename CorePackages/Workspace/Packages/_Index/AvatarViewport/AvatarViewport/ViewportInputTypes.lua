local UserInputService = game:GetService("UserInputService")

local function isMouseWheel(input): boolean
	return input.UserInputType == Enum.UserInputType.MouseWheel
end

local function isPrimaryPointerBegan(input): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1
end

local function isPrimaryPointerEnded(input): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1
end

local function isMouseMovement(input): boolean
	return input.UserInputType == Enum.UserInputType.MouseMovement
end

local function isTouch(input): boolean
	return input.UserInputType == Enum.UserInputType.Touch
end

local function isTouchEnabled()
	return UserInputService.TouchEnabled
end

return {
	isMouseWheel = isMouseWheel,
	isPrimaryPointerBegan = isPrimaryPointerBegan,
	isPrimaryPointerEnded = isPrimaryPointerEnded,
	isMouseMovement = isMouseMovement,
	isTouch = isTouch,
	isTouchEnabled = isTouchEnabled,
}