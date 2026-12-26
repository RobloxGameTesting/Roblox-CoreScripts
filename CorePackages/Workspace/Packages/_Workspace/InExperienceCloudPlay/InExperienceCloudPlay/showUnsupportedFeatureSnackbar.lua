local LocalizationService = game:GetService("LocalizationService")

local InExperienceCloudPlay = script:FindFirstAncestor("InExperienceCloudPlay")
local parent = InExperienceCloudPlay.Parent

local Foundation = require(parent.Foundation)
local InExperienceLocales = require(parent.InExperienceLocales)
local TransientUIOverlay = require(parent.TransientUIOverlay)
local CloudPlayTelemetry = require(InExperienceCloudPlay.CloudPlayTelemetry)
local getCloudClientService = require(InExperienceCloudPlay.getCloudClientService)
local FFlagLuaAppCloudClientRobloxRealityNameParam = require(InExperienceCloudPlay.Flags.FFlagLuaAppCloudClientRobloxRealityNameParam)
local FStringLuaAppCloudClientRobloxRealityName = require(InExperienceCloudPlay.Flags.FStringLuaAppCloudClientRobloxRealityName)

local defineFastInt = game:DefineFastInt("CloudPlayUnsupportedFeatureSnackbarSeconds", 4)

local v = {
	Captures = "Feature.CloudClient.Label.CaptureUnavailableCloudPlay",
	SelfView = "Feature.CloudClient.Label.SelfViewUnavailableCloudPlay",
}

local v2 = {
	Captures = "Feature.CloudClient.Label.CaptureUnavailableRobloxReality",
	SelfView = "Feature.CloudClient.Label.SelfViewUnavailableRobloxReality",
}

local dict = {
	Captures = "Feature.CloudClient.Label.CaptureUnavailableRobloxRealityV2",
	SelfView = "Feature.CloudClient.Label.SelfViewUnavailableRobloxRealityV2",
}

local dict2 = {
	Captures = "capture",
	SelfView = "self_view",
}

local function showUnsupportedFeatureSnackbar(key: string)
	local cloudClientService = getCloudClientService()
	local v3 = if cloudClientService and cloudClientService.IsRobloxRealityEnvironment then v2 else v

	local localization = InExperienceLocales.Localization.new(LocalizationService.RobloxLocaleId)

	TransientUIOverlay.displaySnackbar({
		kind = "snackbar",
		title = if FFlagLuaAppCloudClientRobloxRealityNameParam and v3 == v2
			then localization:Format(dict[key], { productName = FStringLuaAppCloudClientRobloxRealityName })
			else localization:Format(v3[key]),
		icon = Foundation.Enums.IconName.TriangleExclamation,
	}, defineFastInt)
	CloudPlayTelemetry.logUnsupportedFeatureShown(dict2[key])
end

return showUnsupportedFeatureSnackbar