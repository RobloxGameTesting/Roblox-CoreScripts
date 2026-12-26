local Foundation = script:FindFirstAncestor("Foundation")

local UserInputService = require(Foundation.Utility.Wrappers.Services).UserInputService

local InputPlatform = require(Foundation.Enums.InputPlatform)

local function hasConnectedGamepad() -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return UserInputService:GetConnectedGamepads()
	end)
	return success and typeof(result) == "table" and #result > 0
end

local list = {
	Enum.KeyCode.ButtonStart,
	Enum.KeyCode.ButtonSelect,
	Enum.KeyCode.ButtonA,
	Enum.KeyCode.ButtonL1,
	Enum.KeyCode.DPadUp,
}

local function getPlatformFromImage(p)
	local success, result = pcall(function()
		return UserInputService:GetImageForKeyCode(p)
	end)

	if not success or typeof(result) ~= "string" or result == "" then
		return nil
	end

	local text = result:lower()
	if text:find("ps5") then
		return InputPlatform.PS5
	end
	if text:find("ps4") then
		return InputPlatform.PS4
	end
	if text:find("xbox") then
		return InputPlatform.Xbox
	end

	return nil
end

local function getPlatformFromGamepadAssets() -- 1 equivalent call inferred from this helper
	for _, item in list do
		local platform = getPlatformFromImage(item)
		if platform ~= nil then
			return platform
		end
	end

	return nil
end

local function isPlaystation() -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return UserInputService:GetStringForKeyCode(Enum.KeyCode.ButtonA)
	end)
	return success and result == "ButtonCross"
end

local function detectInputPlatform()
	if not hasConnectedGamepad() then -- inferred equivalent call
		return InputPlatform.Default
	end
	local platform = getPlatformFromGamepadAssets() -- inferred equivalent call
	if platform ~= nil then
		return platform
	elseif isPlaystation() then -- inferred equivalent call
		return InputPlatform.PS5
	end

	return InputPlatform.Xbox
end

return detectInputPlatform