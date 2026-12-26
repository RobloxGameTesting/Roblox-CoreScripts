local Package = script.Parent.Parent
local parent = Package.Parent
local Constants = require(Package.Common.Constants)
local dependencies = require(Package.dependencies)

local llama = dependencies.llama
local React = dependencies.React
local useSelector = dependencies.Hooks.useSelector
local getDeepValue = dependencies.SocialLibraries.Dictionary.getDeepValue
local EventNames = require(script.Parent.EventNames)
local getFriendStatus = require(script.Parent.getFriendStatus)
local recommendationContextType = dependencies.RoduxFriends.Enums.RecommendationContextType
local getFFlagPYMKAddFriendsEntry = dependencies.getFFlagPYMKAddFriendsEntry

local FFlagMigrateFriendshipStatusesPYMK = require(Package.Flags.FFlagMigrateFriendshipStatusesPYMK)
local FFlagLuaAppEnableSduiHomePage = require(parent.SharedFlags).FFlagLuaAppEnableSduiHomePage
local FFlagPYMKCarouselStableSelectors = require(Package.Flags.FFlagPYMKCarouselStableSelectors)
local FFlagPymkCarouselExtendProps = require(parent.SharedFlags).FFlagPymkCarouselExtendProps

local v = table.freeze({})

local friendsStore =
	if FFlagMigrateFriendshipStatusesPYMK then require(parent.DataHydration).Friends.FriendsStore.get() else nil

local function getHydratedFriendshipStatus(id: string) -- 1 equivalent call inferred from this helper
	local friendshipStatus = friendsStore.GetFriendshipStatus(id, { skipFetch = true })
	return if friendshipStatus then friendshipStatus.data(false) else nil
end

local function useUserSeenEvent(callback)
	local ref = React.useRef({})
	local result
	if not FFlagMigrateFriendshipStatusesPYMK then
		result = useSelector(function(p)
			return getDeepValue(p, string.format("%s.Friends.friendshipStatus", Constants.RODUX_KEY))
				or (if FFlagPYMKCarouselStableSelectors then v else {})
		end)
	end
	local v2
	if not FFlagLuaAppEnableSduiHomePage then
		v2 = useSelector(function(p)
			return getDeepValue(
				p,
				string.format("%s.Friends.recommendations.hasIncomingFriendRequest", Constants.RODUX_KEY)
			)
		end) or (if FFlagPYMKCarouselStableSelectors then v else {})
	end

	local result2 = useSelector(function(p)
		return getDeepValue(p, "PYMKCarousel.Presence.byUserId") or (if FFlagPYMKCarouselStableSelectors then v else {})
	end)

	local v3
	if FFlagPYMKCarouselStableSelectors then
		v3 = { result2, result, v2, callback }
	else
		v3 = { result2 }
	end

	return React.useMemo(function()
		return {
			{
				viewabilityConfig = {
					itemVisiblePercentThreshold = 50,
					waitForInteraction = false,
				},
				onViewableItemsChanged = function(p)
					for _, v in pairs(p.changed) do
						local item = v.item
						local current = ref.current or {}

						local flag = not current[item.id]
						if getFFlagPYMKAddFriendsEntry() then
							flag = not current[item.id] and not item.isTooltip and not item.isButtonTile
						end

						if flag then
							callback(EventNames.UserSeen, {
								userId = item.id,
								contactId = if item.recommendationContextType == recommendationContextType.Contacts
									then item.id
									else nil,

								friendStatus = getFriendStatus(
									if FFlagMigrateFriendshipStatusesPYMK then getHydratedFriendshipStatus(item.id) else result[item.id], -- inferred equivalent call
									if FFlagPymkCarouselExtendProps then (if FFlagLuaAppEnableSduiHomePage or item.hasIncomingFriendRequest ~= nil then item.hasIncomingFriendRequest else v2[item.id]) elseif FFlagLuaAppEnableSduiHomePage then item.hasIncomingFriendRequest else v2[item.id]
								),
								recommendationContextType = item.recommendationContextType,
								recommendationRank = item.recommendationRank,
								absolutePosition = item.absolutePosition,
								presence = (result2[item.id] or {}).userPresenceType,
							})
							ref.current = llama.Dictionary.join(ref.current, { [item.id] = true })
						end
					end
				end,
			},
		}
	end, v3)
end

return useUserSeenEvent