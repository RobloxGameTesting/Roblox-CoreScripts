local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local VerticalPager = require(Moments.Components.VerticalPager)
local useFeedOptional = require(Moments.Components.Feed.FeedContext).useFeedOptional

local function useIsSettledActiveMoment()
	local verticalPager = VerticalPager.useVerticalPager()
	local item = VerticalPager.usePagerItem().item
	local feedOptional = useFeedOptional()

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return item ~= nil and verticalPager.store.getCurrentItem(p) == item
		end)
	end, { verticalPager, item })
	local signalState = SignalsReact.useSignalState(computed)
	return signalState and feedOptional ~= nil and feedOptional.isActiveFeed
end

return useIsSettledActiveMoment