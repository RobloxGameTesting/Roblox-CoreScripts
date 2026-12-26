local function isMouseWheel(input): boolean
	return input.UserInputType == Enum.UserInputType.MouseWheel
end

local function isPrimaryPointer(input): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1
end

local function isPanPointer(input): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton2
		or input.UserInputType == Enum.UserInputType.MouseButton3
end

local function isMouseMovement(input): boolean
	return input.UserInputType == Enum.UserInputType.MouseMovement
end

local function isTouch(input): boolean
	return input.UserInputType == Enum.UserInputType.Touch
end

return {
	isMouseWheel = isMouseWheel,
	isPrimaryPointer = isPrimaryPointer,
	isPanPointer = isPanPointer,
	isMouseMovement = isMouseMovement,
	isTouch = isTouch,
}