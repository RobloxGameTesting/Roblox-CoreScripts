local UserInputService = game:GetService("UserInputService")
local AvatarChatService = game:GetService("AvatarChatService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local SocialExperiments = require(parent.SocialExperiments)
local FFlagTestDeviceForFAEUpsell = SocialExperiments.FFlagTestDeviceForFAEUpsell
local deviceMeetsRequirementsForFAE = SocialExperiments.deviceMeetsRequirementsForFAE

local SharedFlags = require(parent.SharedFlags)
local FFlagAEGIS2UseGuacToShowFAEUpsell = SharedFlags.FFlagAEGIS2UseGuacToShowFAEUpsell

local UniversalAppPolicy
if FFlagAEGIS2UseGuacToShowFAEUpsell then
	UniversalAppPolicy = require(parent.UniversalAppPolicy)
end

return function()
	if not FFlagAEGIS2UseGuacToShowFAEUpsell then
		local platform = UserInputService:GetPlatform()

		return (
			platform == Enum.Platform.IOS
			or platform == Enum.Platform.Android
			or platform == Enum.Platform.Windows
			or platform == Enum.Platform.OSX
		)
			and AvatarChatService:deviceMeetsRequirementsForFeature(Enum.DeviceFeatureType.InExperienceFAE)
			and (not FFlagTestDeviceForFAEUpsell or deviceMeetsRequirementsForFAE())
	end

	return UniversalAppPolicy.getAppFeaturePolicies().getShowInExpFAEUpsell()
		and AvatarChatService:deviceMeetsRequirementsForFeature(Enum.DeviceFeatureType.InExperienceFAE)
		and (not FFlagTestDeviceForFAEUpsell or deviceMeetsRequirementsForFAE())
end