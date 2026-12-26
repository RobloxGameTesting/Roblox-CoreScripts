local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createSduiFriendRecommendationsStore = require(script.Parent.createSduiFriendRecommendationsStore)

local FFlagPymkCarouselExtendProps = require(parent.SharedFlags).FFlagPymkCarouselExtendProps

local computed = Signals.createComputed(createSduiFriendRecommendationsStore)

if FFlagPymkCarouselExtendProps then
	return nil
end
return function()
	return computed(false)
end