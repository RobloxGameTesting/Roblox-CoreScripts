local UserInputService = game:GetService("UserInputService")

local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local isSpatial = require(parent.AppCommonLib).isSpatial

local function getAvatarEventCounterNameWithPlatform(p: string)
	local platform = UserInputService:GetPlatform()

	if isSpatial() then
		return "VR" .. p
	end

	if platform == Enum.Platform.Android then
		p = "Android" .. p
	elseif platform == Enum.Platform.IOS then
		p = "IOS" .. p
	elseif platform == Enum.Platform.Windows then
		p = "Windows" .. p
	elseif platform == Enum.Platform.OSX then
		p = "OSX" .. p
	elseif platform == Enum.Platform.PS4 or platform == Enum.Platform.PS5 then
		p = "PlayStation" .. p
	elseif platform == Enum.Platform.XBoxOne or platform == Enum.Platform.XBox360 then
		p = "Xbox-" .. p
	end
	return p
end

return getAvatarEventCounterNameWithPlatform