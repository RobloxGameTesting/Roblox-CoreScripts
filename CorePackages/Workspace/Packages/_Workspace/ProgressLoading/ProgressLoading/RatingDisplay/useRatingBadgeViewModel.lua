local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local Localization = require(parent.Localization)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local LoadingScreenTelemetry = require(ProgressLoading.LoadingScreenTelemetry)
local RatingBadgeView = require(script.Parent.RatingBadgeView)
local getRatingBadgeContent = require(script.Parent.getRatingBadgeContent)
local RatingDisplayTypes = require(script.Parent.RatingDisplayTypes)

local useLocalization = Localization.Hooks.useLocalization

local function useRatingBadgeViewModel(p)
	local signalState = SignalsReact.useSignalState(p.getDisplayRating)
	local localization = useLocalization({ separator = "Feature.GameDetails.Label.FriendsSeparator" })
	local separator = localization.separator
	local ratingBadgeContent = React.useMemo(function()
		return getRatingBadgeContent(signalState, separator)
	end, { signalState, separator })
	local onPresented = React.useCallback(function(kind)
		if kind ~= "Success" then
			LoadingScreenTelemetry.countRatingBadgeIconNotLoaded(kind)
		end
		p.reportPresented()
	end, { p })
	return {
		content = ratingBadgeContent,
		onPresented = onPresented,
	}
end

return useRatingBadgeViewModel