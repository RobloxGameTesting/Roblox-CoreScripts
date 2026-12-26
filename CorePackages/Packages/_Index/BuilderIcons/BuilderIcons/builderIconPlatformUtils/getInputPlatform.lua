local UserInputService = require(script.Parent.Parent.Services).UserInputService
local Platform = require(script.Parent.Platform)

local v = {}
v.ps4 = Platform.PS4
v.ps5 = Platform.PS5
v.xbox = Platform.Xbox

local function getInputPlatform()
	local image = UserInputService:GetImageForKeyCode(Enum.KeyCode.ButtonStart)
	for k, v2 in v do
		if image:find(k) then
			return v2
		end
	end

	if UserInputService:GetStringForKeyCode(Enum.KeyCode.ButtonA) == "ButtonCross" then
		return Platform.PS5
	end
	return Platform.Xbox
end

return getInputPlatform