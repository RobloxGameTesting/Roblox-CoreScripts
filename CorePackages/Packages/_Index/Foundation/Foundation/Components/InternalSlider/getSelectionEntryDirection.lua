local Foundation = script:FindFirstAncestor("Foundation")

local UserInputService = require(Foundation.Utility.Wrappers.Services).UserInputService

local constants = require(script.Parent.constants)

local function getActiveGamepad() -- 2 equivalent calls inferred from this helper
	local lastInputType = UserInputService:GetLastInputType()

	if
		lastInputType.Name:match("^Gamepad")
		and table.find(UserInputService:GetConnectedGamepads(), lastInputType) ~= nil
	then
		return lastInputType
	end
	return nil
end

local function isHeld(keyCode, p): boolean -- 8 equivalent calls inferred from this helper
	if UserInputService:IsKeyDown(keyCode) then
		return true
	end
	local activeGamepad = getActiveGamepad() -- inferred equivalent call
	return activeGamepad ~= nil and UserInputService:IsGamepadButtonDown(activeGamepad, p)
end

local function getThumbstickDirection(flag: boolean): number
	local activeGamepad = getActiveGamepad() -- inferred equivalent call
	if not activeGamepad then
		return 0
	end

	for _, v in UserInputService:GetGamepadState(activeGamepad) do
		if v.KeyCode == Enum.KeyCode.Thumbstick1 then
			local x = v.Position.X
			local y = v.Position.Y

			local v2
			if flag then
				v2 = y >= constants.thumbstickDeadzone or x >= constants.thumbstickDeadzone
			else
				v2 = x >= constants.thumbstickDeadzone or y <= -constants.thumbstickDeadzone
			end

			local v3
			if flag then
				v3 = y <= -constants.thumbstickDeadzone or x <= -constants.thumbstickDeadzone
			else
				v3 = x <= -constants.thumbstickDeadzone or y >= constants.thumbstickDeadzone
			end

			if v2 then
				return 1
			elseif v3 then
				return -1
			end
			return 0
		end
	end

	return 0
end

local function getSelectionEntryDirection(flag: boolean)
	local held
	if flag then
		held = isHeld(Enum.KeyCode.Up, Enum.KeyCode.DPadUp) or isHeld(Enum.KeyCode.Right, Enum.KeyCode.DPadRight) -- inferred equivalent call
	else
		held = isHeld(Enum.KeyCode.Right, Enum.KeyCode.DPadRight) or isHeld(Enum.KeyCode.Down, Enum.KeyCode.DPadDown) -- inferred equivalent call
	end

	local held2
	if flag then
		held2 = isHeld(Enum.KeyCode.Down, Enum.KeyCode.DPadDown) or isHeld(Enum.KeyCode.Left, Enum.KeyCode.DPadLeft) -- inferred equivalent call
	else
		held2 = isHeld(Enum.KeyCode.Left, Enum.KeyCode.DPadLeft) or isHeld(Enum.KeyCode.Up, Enum.KeyCode.DPadUp) -- inferred equivalent call
	end

	return if held then 1 elseif held2 then -1 else getThumbstickDirection(flag)
end

return getSelectionEntryDirection