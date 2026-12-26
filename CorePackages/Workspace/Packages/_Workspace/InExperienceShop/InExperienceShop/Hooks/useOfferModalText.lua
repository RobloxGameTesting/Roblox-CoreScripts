local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local useLocalization = require(InExperienceShop.Parent.Localization).Hooks.useLocalization

local function useOfferModalText(description: string, timeRemaining: string?)
	local localization = useLocalization({
		endTime = { "Feature.InExperienceShop.Label.EndTime", timeRemaining = timeRemaining or "" },
	})
	local localization2 = useLocalization({
		viewTerms = "Feature.Catalog.Action.ViewTerms",
		descriptionWithTime = {
			"Feature.InExperienceShop.Label.DescriptionWithTime",
			description = description,
			timeRemaining = localization.endTime,
		},
	})

	return {
		bodyText = if timeRemaining ~= nil then localization2.descriptionWithTime else description,
		viewTermsText = localization2.viewTerms,
	}
end

return useOfferModalText