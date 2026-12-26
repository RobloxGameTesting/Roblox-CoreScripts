local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")
local dependencies = require(PYMKCarousel.dependencies)
local parent = PYMKCarousel.Parent

local React = require(parent.React)
local tutils = require(parent.tutils)
local useSelector = dependencies.Hooks.useSelector
local RoduxFriends = dependencies.RoduxFriends
local RecommendationContextType = RoduxFriends.Enums.RecommendationContextType
local DirectRecommendationTypes = require(PYMKCarousel.Common.DirectRecommendationTypes)

local FFlagLuaAppEnableSduiHomePage = require(parent.SharedFlags).FFlagLuaAppEnableSduiHomePage
local FFlagPymkCarouselExtendProps = require(parent.SharedFlags).FFlagPymkCarouselExtendProps

local function useContactsContext(items, options)
	local v

	if FFlagLuaAppEnableSduiHomePage then
		v = options or {}
	elseif FFlagPymkCarouselExtendProps then
		local result = useSelector(function(p)
			local localUserId = tostring(p.LocalUserId)
			return RoduxFriends.Selectors.selectRecommendationsForUserId(p)(localUserId) or {}
		end, tutils.shallowEqual)
		v = options or result
	else
		v = useSelector(function(p)
			local localUserId = tostring(p.LocalUserId)
			return RoduxFriends.Selectors.selectRecommendationsForUserId(p)(localUserId) or {}
		end, tutils.shallowEqual)
	end

	local result = React.useMemo(function()
		local contacts = {}
		for _, item in items do
			if item.recommendationContextType == RecommendationContextType.Contacts then
				local id = item.id
				local entry = v[id]
				if entry then
					contacts[id] = {
						isLoading = false,
						name = entry.entityDisplayName or "",
						avatarThumbnailUrl = entry.thumbnailEntities and entry.thumbnailEntities.headshotImageUrl or "",
					}
				end
			end
		end

		return { contacts = contacts }
	end, { items, v })

	return result
end

return useContactsContext