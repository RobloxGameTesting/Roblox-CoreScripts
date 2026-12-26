local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local RoactUtils = require(VirtualEvents.Parent.RoactUtils)
local LuaSocialLibrariesDeps = require(VirtualEvents.Parent.LuaSocialLibrariesDeps)
local useLocalization = require(VirtualEvents.Parent.Localization).Hooks.useLocalization
local getDeepValue = LuaSocialLibrariesDeps.SocialLibraries.config({}).Dictionary.getDeepValue
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local function useExperienceSubtitle(key: string)
	local rating = useSelector(function(p): number?
		local deepValue = getDeepValue(p, "GameVotes." .. key .. ".upVotes")
		local deepValue2 = getDeepValue(p, "GameVotes." .. key .. ".downVotes")

		if not deepValue or not deepValue2 then
			return nil
		end

		return math.round(100 * deepValue / (deepValue + deepValue2))
	end)

	if rating ~= rating or not rating then
		local result = useSelector(function(p)
			return p.AgeRecommendations and p.AgeRecommendations[key]
		end)

		local ageRecommendation = result and result.summary and result.summary.ageRecommendation
		return ageRecommendation and ageRecommendation.displayNameWithHeaderShort
	end

	local localization = useLocalization({
		ratingPercentage = {
			"Feature.VirtualEvents.Label.Rating",
			rating = tostring(rating),
		},
	})
	return localization.ratingPercentage
end

return useExperienceSubtitle