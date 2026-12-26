local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local DataHydrationTypes = require(parent.DataHydration.DataHydrationTypes)
local ExperienceGuidelines = require(parent.DataHydration.ExperienceGuidelines)

local FFlagExperienceGuidelinesRatingDisplayStore = require(parent.DataHydration.FFlagExperienceGuidelinesRatingDisplayStore)

local signal = Signals.createSignal(nil)
local signal2 = Signals.createSignal("Ready")
local signals = {
	data = signal,
	status = signal2,
}

local function useGetRatingDisplayByUniverseId(p)
	local v = if p ~= nil then tonumber(p) else nil

	local result = React.useMemo(
		function()
			if not FFlagExperienceGuidelinesRatingDisplayStore or v == nil then
				return signals
			end
			return ExperienceGuidelines.getExperienceGuidelinesStore().getAndFetchRatingDisplay(v)
		end,
		{ v }
	)

	local signalState = SignalsReact.useSignalState(result.data)
	local signalState2 = SignalsReact.useSignalState(result.status)
	local displayRating = if signalState then signalState.displayRating else nil

	if displayRating and displayRating.sourceType ~= "RATING_SOURCE_TYPE_RA" then
		displayRating = nil
	end

	return displayRating, signalState2
end

return useGetRatingDisplayByUniverseId