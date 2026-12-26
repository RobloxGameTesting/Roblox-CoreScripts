local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local SafetyResourceBannerAction = DiscoveryAnalytics.Constants.SafetyResourceBannerAction
local sendSafetyResourceBannerEvent = DiscoveryAnalytics.Events.sendSafetyResourceBannerEvent

local SduiCoreSystem = require(parent.SduiCoreSystem)

local function SduiSafetyResourceBannerImpressionsHandler(_, items, dict, _, _: number?)
	for _, item in items do
		local v = dict and dict[item] or {}

		sendSafetyResourceBannerEvent({
			action = SafetyResourceBannerAction.Impression,
			moderationCategory = v.moderationCategory,
			url = v.url,
			surface = v.surface,
			textFilterRequestId = v.textFilterRequestId,
		})
	end
end

return SduiSafetyResourceBannerImpressionsHandler