local function isUserInput(input): boolean
	return input.UserInputType ~= Enum.UserInputType.MouseMovement
		and input.UserInputType ~= Enum.UserInputType.Focus
		and input.UserInputType ~= Enum.UserInputType.None
end

local function isUserScroll(input): boolean
	return input.UserInputType == Enum.UserInputType.MouseWheel
		or (input.KeyCode == Enum.KeyCode.Thumbstick1 or input.KeyCode == Enum.KeyCode.Thumbstick2)
			and input.Position.Magnitude > 0.2
end

return {
	isUserInput = isUserInput,
	isUserScroll = isUserScroll,
}