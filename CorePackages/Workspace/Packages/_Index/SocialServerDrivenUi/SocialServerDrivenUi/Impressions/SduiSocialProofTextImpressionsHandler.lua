local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrors = SduiCoreSystem.SduiErrors
local UnifiedLogging = require(parent.UnifiedLogging)

local FFlagSduiSocialProofTextAnalytics = require(SocialServerDrivenUi.Flags.FFlagSduiSocialProofTextAnalytics)

local buildSocialProofTextEventParams = require(SocialServerDrivenUi.Analytics.SocialProofText.buildSocialProofTextEventParams)

local sendSocialProofTextImpressionEvent = require(SocialServerDrivenUi.Analytics.SocialProofText.sendSocialProofTextImpressionEvent)

local function SduiSocialProofTextImpressionsHandler(p, items, dict, _, _: number?)
	if not FFlagSduiSocialProofTextAnalytics then
		return
	end

	for _, item in items do
		local entry = dict[item]

		local v = entry or nil

		local socialProofTextEventParams
		if v then
			socialProofTextEventParams = buildSocialProofTextEventParams({
				universeId = v.universeId,
				placeId = v.placeId,
				totalConnections = v.totalConnections,
				users = v.connectionPlayedUsers,
				avatarMax = v.avatarMax,
				page = p.appPage,
			})
		end

		if socialProofTextEventParams then
			sendSocialProofTextImpressionEvent(socialProofTextEventParams)
		else
			p.dependencies.logger.reportError(
				SduiErrors.SduiErrorType.FailedToLogSocialProofTextImpressions,
				{
					name = "SduiSocialProofTextImpressionsHandler",
					message = `Missing universeId for impression index {item}`,
				},
				p.appPage
			)
		end
	end
end

return SduiSocialProofTextImpressionsHandler