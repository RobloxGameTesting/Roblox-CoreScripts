local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local useFeed = require(Moments.Components.Feed.FeedContext).useFeed
local MomentsEndStateView = require(script.Parent.MomentsEndStateView)

local signal = Signals.createSignal(true)

local function MomentsEndStateItem(props)
	local feed = useFeed()

	local showLoadMore = SignalsReact.useSignalState(feed.getCanLoadMoreBeyondLimit or signal)

	local loadMoreBeyondLimit = feed.loadMoreBeyondLimit
	local onLoadMore = React.useCallback(function()
		if loadMoreBeyondLimit ~= nil then
			loadMoreBeyondLimit()
		end
	end, { loadMoreBeyondLimit })

	return React.createElement(MomentsEndStateView, {
		LayoutOrder = props.LayoutOrder,
		onLoadMore = onLoadMore,
		showLoadMore = showLoadMore,
	})
end

return MomentsEndStateItem