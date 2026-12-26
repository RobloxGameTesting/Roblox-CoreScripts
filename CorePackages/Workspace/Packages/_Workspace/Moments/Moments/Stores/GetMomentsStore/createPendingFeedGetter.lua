local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local FeedTypes = require(Moments.Components.Feed.FeedTypes)

local function createPendingFeedGetter(key: number, p)
	return Signals.createComputed(function(p2)
		return p.getPendingUserMoments(p2)[key] or {}
	end)
end

return createPendingFeedGetter