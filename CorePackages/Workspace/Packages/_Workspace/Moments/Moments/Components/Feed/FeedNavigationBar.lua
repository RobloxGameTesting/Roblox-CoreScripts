local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local FeedTypes = require(script.Parent.FeedTypes)
local NavigationBar = require(script.Parent.NavigationBar)

local function FeedNavigationBar(props)
	local signalState = SignalsReact.useSignalState(props.pager.getItems)
	local signalState2 = SignalsReact.useSignalState(props.pager.getCurrentIndex)

	local len = #signalState
	local entry = signalState[len]
	local numItems = if entry ~= nil and entry.kind == "skeleton" then len - 1 else len

	local currentIndex = math.min(signalState2, math.max(numItems, 1))

	return React.createElement(NavigationBar, {
		active = props.active,
		currentIndex = currentIndex,
		numItems = numItems,
		onScrollToNext = props.onScrollToNext,
		onScrollToPrevious = props.onScrollToPrevious,
		zIndex = props.zIndex,
	})
end

return FeedNavigationBar