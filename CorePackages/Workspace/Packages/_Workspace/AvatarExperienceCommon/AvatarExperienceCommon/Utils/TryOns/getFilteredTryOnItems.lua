local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local AvatarExperienceModel = require(AvatarExperienceCommon.Parent.AvatarExperienceModel)

local getTryOnItemComparisonData = require(script.Parent.getTryOnItemComparisonData)
local getShouldReplaceTryOn = require(script.Parent.getShouldReplaceTryOn)

function getFilteredTryOnItems(items, p)
	local result = {}
	local result2 = {}

	local tryOnItemComparisonData = getTryOnItemComparisonData(p)

	for k, item in items do
		local tryOnItemComparisonData2 = getTryOnItemComparisonData(item)
		local shouldReplaceTryOn = getShouldReplaceTryOn(tryOnItemComparisonData, tryOnItemComparisonData2)
		if shouldReplaceTryOn then
			result2[k] = item
		else
			result[k] = item
		end
	end

	return result, result2
end

return getFilteredTryOnItems