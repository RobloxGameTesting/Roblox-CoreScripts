local Package = script.Parent.Parent.Parent

local dependencies = require(Package.dependencies)

local React = dependencies.React
local Analytics = require(Package.Analytics)
local BtnValues = Analytics.BtnValues

local getFIntPYMKSeeAllTileLimit = require(Package.Flags.getFIntPYMKSeeAllTileLimit)
local DirectRecommendationTypes = require(Package.Common.DirectRecommendationTypes)

local function usePYMKCarouselItemList(data)
	return React.useMemo(function()
		if not data.findFriendsTileEnabled and not data.seeAllTileEnabled then
			return data.recommendationIds
		end

		local clone = table.clone(data.recommendationIds)

		if data.findFriendsTileEnabled then
			table.insert(clone, 1, { id = BtnValues.FindFriends.rawValue(), isButtonTile = true })
			if data.recommendationCount == 0 then
				table.insert(clone, { id = "_findFriendsTooltip", isTooltip = true })
			end
		end
		if data.seeAllTileEnabled and data.recommendationCount > getFIntPYMKSeeAllTileLimit() then
			table.insert(clone, { id = BtnValues.SeeAll.rawValue(), isButtonTile = true })
		end

		return clone
	end, { data.recommendationIds, data.findFriendsTileEnabled })
end

return usePYMKCarouselItemList