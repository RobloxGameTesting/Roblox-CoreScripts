local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local useFeed = require(Moments.Components.Feed.FeedContext).useFeed

local View = Foundation.View

local function CaughtUpItem(props)
	local feed = useFeed()

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col align-x-center align-y-center size-full padding-xlarge clip bg-surface-0",
		testId = "--moments-feed-caught-up-page",
	}, { Content = feed.caughtUpState })
end

return CaughtUpItem