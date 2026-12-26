local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent

local React = require(parent.React)
local useSignalState = require(parent.SignalsReact).useSignalState
local ProfileInsights = require(parent.DataHydration.ProfileInsights)
local ProfileInsightsStore = ProfileInsights.ProfileInsightsStore
local GameGetGameInfoStore = require(parent.DataHydration.GameGetGameInfoStore)

local function useFriendCoplayHistory(p: string, flag: boolean)
	local profileInsight = React.useMemo(function()
		return ProfileInsightsStore.get().GetProfileInsight(p, {
			rankingStrategy = "profile_info_boost",
			count = 3,
			skipFetch = not flag,
		})
	end, { p, flag })

	local signalState = useSignalState(profileInsight.data)

	local isOfflineFrequents = signalState ~= nil
		and (signalState.isOfflineFrequents == true or signalState.mostFrequentUniverseId ~= nil)
	local mostFrequentUniverseId = if signalState then signalState.mostFrequentUniverseId else nil

	React.useEffect(function()
		if flag and mostFrequentUniverseId ~= nil and mostFrequentUniverseId ~= "" then
			GameGetGameInfoStore(false).getAndFetchGameInfo(mostFrequentUniverseId)
		end
	end, { flag, mostFrequentUniverseId })

	return React.useMemo(function()
		return {
			hasCoplayHistory = isOfflineFrequents,
			mostFrequentUniverseId = mostFrequentUniverseId,
		}
	end, { isOfflineFrequents, mostFrequentUniverseId })
end

return useFriendCoplayHistory