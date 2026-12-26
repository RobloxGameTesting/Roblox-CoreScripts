local Package = script.Parent.Parent.Parent
local dependencies = require(Package.dependencies)
local SocialLibraries = dependencies.SocialLibraries

local getDeepValue = SocialLibraries.Dictionary.getDeepValue
local llama = dependencies.llama

local Constants = require(Package.Common.Constants)
local ModelTypes = require(Package.Common.ModelTypes)

local SocialCommon = dependencies.SocialCommon
local RecommendationSourceEnum = SocialCommon.Enums.RecommendationSourceEnum

local function filterOutPYMKRecommendations(p)
	return function(p2)
		local deepValue = getDeepValue(
			p2,
			string.format(
				"%s.Friends.recommendations.bySource.%s",
				Constants.RODUX_KEY,
				RecommendationSourceEnum.HomepagePYMKCarousel
			)
		) or {}

		return llama.List.filter(p, function(p)
			return deepValue[p.id]
		end)
	end
end

return filterOutPYMKRecommendations