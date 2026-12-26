local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local SignalsReact = require(parent.SignalsReact)

local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local FFlagMomentsDeferAvatarPostsHydration = require(parent.SharedFlags).FFlagMomentsDeferAvatarPostsHydration

local function useDeferredAvatarMomentViewModel(p)
	if FFlagMomentsDeferAvatarPostsHydration then
		return (SignalsReact.useSignalState(p.deferred.getLoadResult))
	end

	return nil
end

return useDeferredAvatarMomentViewModel