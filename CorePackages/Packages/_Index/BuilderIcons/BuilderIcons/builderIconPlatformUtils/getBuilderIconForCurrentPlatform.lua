local Platform = require(script.Parent.Platform)
local getInputPlatform = require(script.Parent.getInputPlatform)
local PlatformIconMap = require(script.Parent.PlatformIconMap)
local UserInputService = require(script.Parent.Parent.Services).UserInputService
local GuiService = require(script.Parent.Parent.Services).GuiService

local dict = {
	[Platform.PS4] = Enum.Platform.PS4,
	[Platform.PS5] = Enum.Platform.PS5,
	[Platform.Xbox] = Enum.Platform.XBoxOne,
}

local function getPlatform() -- 1 equivalent call inferred from this helper
	local success, platform = pcall(UserInputService.GetPlatform, UserInputService)

	if success then
		return platform
	end

	local isTenFootInterface = GuiService:IsTenFootInterface()
	local inputPlatform = getInputPlatform()

	return if isTenFootInterface then dict[inputPlatform] else nil
end

local function getBuilderIconForCurrentPlatform()
	local platform = getPlatform() -- inferred equivalent call
	return PlatformIconMap[platform]
end

return getBuilderIconForCurrentPlatform