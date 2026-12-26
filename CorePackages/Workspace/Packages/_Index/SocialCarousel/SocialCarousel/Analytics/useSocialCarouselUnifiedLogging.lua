local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local React = require(parent.React)
local Cryo = require(parent.Cryo)
local RoactUtils = require(parent.RoactUtils)
local CollectionViews = require(parent.CollectionViews)
local UnifiedLogging = require(parent.UnifiedLogging)
local Impressions = require(parent.Impressions)
local SharedFlags = require(parent.SharedFlags)

local Tile = require(SocialCarousel.Common.Enums).Tile
local TopicContentsReducer = require(parent.TopicContentsRodux).TopicContentsReducer
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useCollectionImpressionsSignal = CollectionViews.useCollectionImpressionsSignal
local ScreenSizeImpressionsTracker = Impressions.ScreenSizeImpressionsTracker
local FrameBoundsImpressionsTracker = Impressions.FrameBoundsImpressionsTracker
local ImpressionsTagUtility = Impressions.ImpressionsTagUtility
local SendItemImpressions = UnifiedLogging.SendItemImpressions

local FFlagLuaAppHomeFriendsRemoveItemImpressions = SharedFlags.FFlagLuaAppHomeFriendsRemoveItemImpressions
local FFlagLuaAppUseFrameBoundsImpressions = SharedFlags.FFlagLuaAppUseFrameBoundsImpressions

return function(p, p2, data, p3, p4)
	if not p3 or not p3.tiles or not data then
		return nil
	end

	local scrollViewPositionChangedSignal, onCollectionViewabilityChanged = useCollectionImpressionsSignal(data.scrollViewPositionChangedSignal)

	local sendImpressions = React.useCallback(
		function(p5)
			if FFlagLuaAppHomeFriendsRemoveItemImpressions and data.skipItemImpressionsLog then
				return
			end

			local mapped = Cryo.Dictionary.map(p3.tiles, function(tile)
				return Cryo.Dictionary.join(tile, { isFriend = tile.tileType == Tile.Friend })
			end)

			SendItemImpressions.sendFromFriendsCarousel(
				p2,
				p,
				p5,
				mapped,
				data.appPage,
				data.sortIndex,
				data.sortId,
				data.impressionTag
			)
		end,
		{
			p2,
			p,
			p3.tiles,
			data.appPage,
			data.sortIndex,
			data.sortId,
			data.impressionTag,
			if FFlagLuaAppHomeFriendsRemoveItemImpressions then data.skipItemImpressionsLog else nil,
		}
	)

	local current = useSelector(function(p)
		if data.sortId then
			return p.Personalization
				and p.Personalization[TopicContentsReducer.key]
				and p.Personalization[TopicContentsReducer.key][data.sortId]
				and p.Personalization[TopicContentsReducer.key][data.sortId].updatedTimestamp
		end

		return nil
	end)

	React.useEffect(function()
		if current then
			p4.current = current
		end
	end, { current })

	local tagTileForImpressions = React.useCallback(function(a, b)
		ImpressionsTagUtility.AddTag(a, data.impressionTag, b)

		return function()
			ImpressionsTagUtility.RemoveTag(a, data.impressionTag, b)
		end
	end, { data.impressionTag })

	local renderImpressionsTrackerComponent = React.useCallback(
		function(parentRef)
			return React.createElement(
				if FFlagLuaAppUseFrameBoundsImpressions then FrameBoundsImpressionsTracker else ScreenSizeImpressionsTracker,
				{
					pageContext = data.appPage,
					parentRef = parentRef,
					impressionsTag = data.impressionTag,
					scrollViewPositionChangedSignal = scrollViewPositionChangedSignal,
					sendImpressions = sendImpressions,
					dataUpdatedTimestamp = p4.current,
				}
			)
		end,
		{
			data.impressionTag,
			scrollViewPositionChangedSignal,
			data.appPage,
			sendImpressions,
		}
	)

	return {
		onCollectionViewabilityChanged = onCollectionViewabilityChanged,
		tagTileForImpressions = tagTileForImpressions,
		renderImpressionsTrackerComponent = renderImpressionsTrackerComponent,
	}
end