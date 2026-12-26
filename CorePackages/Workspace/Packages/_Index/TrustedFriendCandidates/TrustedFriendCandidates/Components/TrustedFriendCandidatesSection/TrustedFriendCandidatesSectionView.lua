local TrustedFriendCandidates = script:FindFirstAncestor("TrustedFriendCandidates")
local parent = TrustedFriendCandidates.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local UserList = require(parent.UserList)
local AppCommonLib = require(parent.AppCommonLib)
local ScreenSizeImpressionsTracker = require(parent.Impressions).ScreenSizeImpressionsTracker

local UserListLayoutAdaptor = UserList.UserListLayoutAdaptor
local LayoutMode = UserList.Enums.LayoutMode

local function TrustedFriendCandidatesSectionView(props)
	if not props.isVisible then
		return nil
	end

	return React.createElement(Foundation.View, {
		tag = "col size-full-0 auto-y padding-top-xlarge",
		testId = "TrustedFriendCandidatesSectionView",
		LayoutOrder = props.layoutOrder,
		ref = props.containerRef,
		onAbsolutePositionChanged = props.onLayoutChanged,
		onAbsoluteSizeChanged = props.onLayoutChanged,
	}, {
		UserList = React.createElement(UserListLayoutAdaptor, {
			layoutMode = LayoutMode.Vertical,
			header = { title = props.title },
			entities = props.entities,
			isScrollEnabled = false,
			hasMore = props.hasMore,
			onLoadMore = props.onLoadMore,
			renderRow = props.renderRow,
			onRowSelectedOverride = props.onRowSelected,
		}),
		ImpressionsTracker = React.createElement(ScreenSizeImpressionsTracker, {
			parentRef = props.containerRef,
			pageContext = props.impressions.pageContext,
			dataUpdatedTimestamp = props.impressions.dataUpdatedTimestamp,
			impressionsTag = props.impressions.impressionsTag,
			sendImpressions = props.impressions.sendImpressions,
			scrollViewPositionChangedSignal = props.impressions.scrollViewPositionChangedSignal,
		}),
	})
end

return TrustedFriendCandidatesSectionView