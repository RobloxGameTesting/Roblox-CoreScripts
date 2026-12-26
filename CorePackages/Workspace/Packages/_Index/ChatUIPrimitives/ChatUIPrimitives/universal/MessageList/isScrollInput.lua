local set = {
	[Enum.UserInputType.MouseWheel] = true,
	[Enum.UserInputType.MouseButton1] = true,
	[Enum.UserInputType.Touch] = true,
}

local set2 = {
	[Enum.UserInputType.Gamepad1] = true,
	[Enum.UserInputType.Gamepad2] = true,
	[Enum.UserInputType.Gamepad3] = true,
	[Enum.UserInputType.Gamepad4] = true,
	[Enum.UserInputType.Gamepad5] = true,
	[Enum.UserInputType.Gamepad6] = true,
	[Enum.UserInputType.Gamepad7] = true,
	[Enum.UserInputType.Gamepad8] = true,
}

local keyCodeSet = {
	[Enum.KeyCode.Thumbstick1] = true,
	[Enum.KeyCode.Thumbstick2] = true,
}

local function isScrollInput(input, flag: boolean): boolean
	if set[input.UserInputType] then
		return true
	end
	if not set2[input.UserInputType] then
		return false
	end
	if not flag then
		return true
	end
	return keyCodeSet[input.KeyCode] == true and input.Position.Magnitude > 0.2
end

return isScrollInput