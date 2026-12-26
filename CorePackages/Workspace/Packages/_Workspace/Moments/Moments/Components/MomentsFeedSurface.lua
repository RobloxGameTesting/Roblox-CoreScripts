local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local View = Foundation.View
local FoundationProvider = Foundation.FoundationProvider
local ColorMode = Foundation.Enums.ColorMode

local Feed = require(Moments.Components.Feed)
local Constants = require(Moments.Constants)
local MomentsHostContext = require(Moments.MomentsHostContext)
local FFlagMomentsRenderAvatarPostsInFeed = require(parent.SharedFlags).FFlagMomentsRenderAvatarPostsInFeed
local FFlagProfileRenderAvatarMoments = require(parent.SharedFlags).FFlagProfileRenderAvatarMoments

local feed = Feed.Feed

local function MomentsFeedSurface(props)
	local bottomInset = props.bottomInset or 0

	local momentsHost = if FFlagProfileRenderAvatarMoments then MomentsHostContext.useMomentsHost() else nil
	local flag = momentsHost == nil or momentsHost.isTopShell ~= false

	local backgroundStyle = if FFlagMomentsRenderAvatarPostsInFeed then { Transparency = 1 } else nil

	local feed2 = React.createElement(feed, {
		source = props.source,
		active = not (FFlagProfileRenderAvatarMoments and not flag) and props.active,
		playbackActive = not (FFlagProfileRenderAvatarMoments and not flag) and props.playbackActive,
		telemetry = props.telemetry,
		inactiveDestination = props.inactiveDestination,
		controllerRef = props.controllerRef,
		initialIndex = props.initialIndex,
		trackSurfaceLoad = props.trackSurfaceLoad,
		emptyState = props.emptyState,
		caughtUpState = props.caughtUpState,
		appNavBarHideAfterSwipes = props.appNavBarHideAfterSwipes,
	})
	local renderFeedContainer = props.renderFeedContainer
	local feedContainer
	if renderFeedContainer ~= nil then
		feedContainer = renderFeedContainer(feed2)
	else
		feedContainer = React.createElement(View, {
			backgroundStyle = backgroundStyle,
			tag = "size-full",
			padding = if bottomInset > 0 then { bottom = UDim.new(0, bottomInset) } else nil,
			ZIndex = Constants.DisplayOrder.Feed,
		}, { Feed = feed2 })
	end

	return React.createElement(View, {
		backgroundStyle = backgroundStyle,
		tag = {
			["size-full"] = FFlagMomentsRenderAvatarPostsInFeed,
			["size-full bg-surface-0"] = not FFlagMomentsRenderAvatarPostsInFeed,
		},
	}, {
		FoundationContainer = React.createElement(View, {
			backgroundStyle = backgroundStyle,
			tag = "size-full",
		}, {
			OnVideoUI = React.createElement(FoundationProvider, { colorMode = ColorMode.Dark }, {
				FeedContainer = feedContainer,
				Header = props.header,
			}),
		}),
	})
end

return MomentsFeedSurface