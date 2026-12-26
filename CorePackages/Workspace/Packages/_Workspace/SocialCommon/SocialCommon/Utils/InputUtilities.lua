local InputUtilities = {}

function InputUtilities.isActivationInput(input): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

function InputUtilities.isPointerInput(input): boolean
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

function InputUtilities.isTouchInput(input): boolean
	return input.UserInputType == Enum.UserInputType.Touch
end

return InputUtilities