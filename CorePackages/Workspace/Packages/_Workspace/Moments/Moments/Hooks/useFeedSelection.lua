local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local createMockFeedSource = require(Moments.Components.Feed.Sources.createMockFeedSource)
local FollowingFeedState = require(Moments.Components.FollowingFeedState)
local MomentsFeedType = require(Moments.Enums.MomentsFeedType)
local NavigationDestinationType = require(Moments.Enums.NavigationDestinationType)
local createFollowingFeedSource = require(Moments.Stores.GetMomentsStore.createFollowingFeedSource)
local isStudio = require(parent.MomentsCommon.isStudio)
local GetFFlagArgusStudioMockFeed = require(Moments.Flags.GetFFlagArgusStudioMockFeed)
local FFlagMomentsNavigationEvent = require(Moments.Flags.FFlagMomentsNavigationEvent)
local FFlagMomentsRecommendationFeedType = require(Moments.Flags.FFlagMomentsRecommendationFeedType)

local function getFeedTypeDestination(current) -- 2 equivalent calls inferred from this helper
	if FFlagMomentsNavigationEvent and current == MomentsFeedType.Trending then
		return NavigationDestinationType.Trending
	end
	return nil
end

local function createFollowingSource() -- 1 equivalent call inferred from this helper
	if isStudio() and GetFFlagArgusStudioMockFeed() then
		return createMockFeedSource()
	end
	return createFollowingFeedSource()
end

local function useFeedSelection(data)
	local refreshFeed = data.refreshFeed
	local flushView = data.flushView
	local selected, setSelected = React.useState(MomentsFeedType.Trending)
	local ref = React.useRef(selected)
	local ref2 = React.useRef(nil)

	local getSelected = React.useCallback(function()
		return ref.current
	end, {})

	local selection = React.useCallback(function(current)
		if ref.current == current then
			refreshFeed(getFeedTypeDestination(current)) -- inferred equivalent call
			return
		end

		flushView(getFeedTypeDestination(current)) -- inferred equivalent call
		ref.current = current
		setSelected(current)
	end, { refreshFeed, flushView })

	local isFollowing = selected == MomentsFeedType.Following
	if isFollowing and ref2.current == nil then
		ref2.current = createFollowingSource() -- inferred equivalent call
	end
	local current = ref2.current
	local source = if isFollowing and current ~= nil then current else data.trendingSource
	local telemetry = if isFollowing then nil else data.trendingTelemetry
	if FFlagMomentsRecommendationFeedType and isFollowing then
		telemetry = data.followingTelemetry
	end

	local result = React.useMemo(function()
		if not isFollowing then
			return {}
		end
		local function onViewRecommended()
			selection(MomentsFeedType.Trending)
		end
		return {
			emptyState = React.createElement(FollowingFeedState, {
				variant = "empty",
				onViewRecommended = onViewRecommended,
			}),
			caughtUpState = React.createElement(FollowingFeedState, {
				variant = "caughtUp",
				onViewRecommended = onViewRecommended,
			}),
		}
	end, { isFollowing, selection })

	return React.useMemo(function()
		return {
			selected = selected,
			getSelected = getSelected,
			select = selection,
			source = source,
			telemetry = telemetry,
			emptyState = result.emptyState,
			caughtUpState = result.caughtUpState,
		}
	end, { selected, getSelected, selection, source, telemetry, result })
end

return useFeedSelection