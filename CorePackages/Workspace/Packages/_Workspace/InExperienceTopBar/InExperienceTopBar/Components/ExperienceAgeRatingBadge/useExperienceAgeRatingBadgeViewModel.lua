local InExperienceTopBar = script:FindFirstAncestor("InExperienceTopBar")
local parent = InExperienceTopBar.Parent

local DataHydration = require(parent.DataHydration)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local ExperienceAgeRatingBadgeView = require(script.Parent.ExperienceAgeRatingBadgeView)
local DataStatus = DataHydration.DataStatus

local function useExperienceAgeRatingBadgeViewModel(data)
	local universeId = data.universeId

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local fetchAgeRecommendation = DataHydration.Game.getAgeRecommendationStore(p).getAndFetchAgeRecommendation(universeId)
			local status = fetchAgeRecommendation.status(p)
			if status == DataStatus.Failed then
				return "12+"
			elseif status == DataStatus.NotReady then
				return nil
			end
			local data = fetchAgeRecommendation.data(p)
			return data and data.minimumAgeDisplay or "12+"
		end)
	end, { universeId })
	local text = SignalsReact.useSignalState(computed)
	if text == nil then
		return nil
	end

	return {
		text = text,
		layoutOrder = data.layoutOrder,
		onAbsoluteSizeChanged = data.onAbsoluteSizeChanged,
		onAbsolutePositionChanged = data.onAbsolutePositionChanged,
	}
end

return useExperienceAgeRatingBadgeViewModel