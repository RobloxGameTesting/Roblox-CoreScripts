local TelemetryService = game:GetService("TelemetryService")
local SocialUpsell = script:FindFirstAncestor("SocialUpsell")
local Types = require(SocialUpsell.Types)
local parent = SocialUpsell.Parent
local Cryo = require(parent.Cryo)
local UpsellEntrySurfaceType = require(SocialUpsell.Analytics.Enum.UpsellEntrySurfaceType)
local UpsellComponent = require(SocialUpsell.Analytics.Enum.UpsellComponent)
local UpsellStage = require(SocialUpsell.Analytics.Enum.UpsellStage)
local eventTypes = require(parent.SocialLuaAnalytics).Analytics.Enums.EventTypes
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local v = {
	backends = { "EventIngest" },
	throttlingPercentage = game:DefineFastInt("FIntSocialUpsellEventThrottleHunderedthsPercent", 10000),

	lastUpdated = { 2025, 9, 26 },
	description = "Upsell Banner Analytics Event",
}

function evaluateUpsellStage(p, p2, p3)
	if p2 == UpsellComponent.Modal then
		if
			p3 == UpsellComponent.Modal
			and (
				p == UpsellEntrySurfaceType.Homepage
				or p == UpsellEntrySurfaceType.InExperienceChatInputBar
				or p == UpsellEntrySurfaceType.InExperienceVoiceChatIcon
			)
		then
			return UpsellStage.Fae
		end

		return UpsellStage.FaeDetails
	end

	return UpsellStage.Fae
end

local function generateUpsellIdentifier(
	upsellPurpose: string?,
	upsellEntrySurface: string?,
	upsellComponent: string?
): string? -- 1 equivalent call inferred from this helper
	if not upsellPurpose or not upsellEntrySurface or not upsellComponent then
		return nil
	end
	return upsellPurpose .. upsellEntrySurface .. upsellComponent
end

function logUpsellEvent(eventName, data)
	local joined = Cryo.Dictionary.join(v, { eventName = eventName })
	local playSessionId = RbxAnalyticsService:GetPlaySessionId()

	local customFields = {
		upsellEntrySurface = data.upsellEntrySurface,
		upsellStage = data.upsellStage,
		upsellImpressionId = data.upsellImpressionId,
		upsellComponent = data.upsellComponent,
		btn = data.btn or nil,
		conversationId = data.conversationId or nil,
		playSessionId = if playSessionId ~= "" then playSessionId else nil,
		clientTimeStamp = os.time(),
		upsellEntryComponent = data.upsellEntryComponent,
	}
	customFields.upsellIdentifier = generateUpsellIdentifier( -- inferred equivalent call
		data.upsellPurpose,
		data.upsellEntrySurface,
		data.upsellComponent
	)

	customFields.upsellPurpose = data.upsellPurpose

	local standardizedFields = { Enum.TelemetryStandardizedField.AddSessionInfo }
	table.insert(standardizedFields, Enum.TelemetryStandardizedField.AddPlaceId)
	table.insert(standardizedFields, Enum.TelemetryStandardizedField.AddUniverseId)

	TelemetryService:LogEvent(joined, { customFields = customFields, standardizedFields = standardizedFields })
end

return {
	evaluateUpsellStage = evaluateUpsellStage,
	logUpsellEvent = logUpsellEvent,
}