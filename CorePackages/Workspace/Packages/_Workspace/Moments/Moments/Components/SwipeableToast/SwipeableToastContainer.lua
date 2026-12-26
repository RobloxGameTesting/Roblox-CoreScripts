local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local React = require(parent.React)

local SwipeableToastView = require(script.Parent.SwipeableToastView)
local useSwipeableToastViewModel = require(script.Parent.useSwipeableToastViewModel)

local function SwipeableToastContainer(text)
	local swipeableToastViewModel = useSwipeableToastViewModel(text)
	return React.createElement(SwipeableToastView, swipeableToastViewModel)
end

return SwipeableToastContainer