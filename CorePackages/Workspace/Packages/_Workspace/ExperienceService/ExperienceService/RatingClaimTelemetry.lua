local HttpService = game:GetService("HttpService")

local GameProtocolTypes = require(script.Parent.GameProtocolTypes)

local config = {
	ClaimCounter = {
		eventName = "GameJoinRatingClaim",
		backends = { "RobloxTelemetryCounter" },
		lastUpdated = { 2026, 11, 16 },
		description = "Experience launches that claimed showedMaturityRating, by launch source",
	},
	ClaimEvent = {
		eventName = "gameJoinRatingClaim",
		backends = { "EventIngest" },
		throttlingPercentage = 10000,
		lastUpdated = { 2026, 11, 16 },
		description = "Experience launch that claimed showedMaturityRating, keyed by joinAttemptId",
	},
}

local RatingClaimTelemetry = {
	TelemetryService = game:GetService("TelemetryService"),
}

function RatingClaimTelemetry.report(state, source: string?)
	if state.showedMaturityRating ~= true then
		return state
	end

	local joinAttemptId = state.joinAttemptId
	if joinAttemptId == nil then
		joinAttemptId = string.lower(HttpService:GenerateGUID(false))
		state = table.clone(state)
		state.joinAttemptId = joinAttemptId
	end

	local telemetryService = RatingClaimTelemetry.TelemetryService
	telemetryService:LogCounter(config.ClaimCounter, { customFields = { source = source or "none" } }, 1)
	telemetryService:LogEvent(config.ClaimEvent, {
		customFields = {
			joinAttemptId = joinAttemptId,
			source = source or "none",
			placeId = tostring(state.placeId or ""),
		},
	})
	return state
end

return RatingClaimTelemetry