local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local BuildContentRating = require(parent.DataHydration.BuildContentRating)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local function useSuggestedContentRatingToast(universeId: number, callback)
	local localization = useLocalization({
		error = LocalizationStrings.PUBLISH_SUGGESTED_RATING_ERROR,
		forbidden = LocalizationStrings.PUBLISH_SUGGESTED_RATING_FORBIDDEN,
		stale = LocalizationStrings.PUBLISH_SUGGESTED_RATING_STALE,
	})
	local buildContentRatingStore = BuildContentRating.getBuildContentRatingStore(false)
	local signalState = SignalsReact.useSignalState(buildContentRatingStore.getAcceptFailure)
	local v =
		if signalState ~= nil and signalState.universeId == universeId then localization[signalState.outcome] else nil

	React.useEffect(function()
		if v ~= nil then
			callback(v)
			buildContentRatingStore.clearAcceptFailure()
		end
	end, { v, callback, buildContentRatingStore })
end

return useSuggestedContentRatingToast