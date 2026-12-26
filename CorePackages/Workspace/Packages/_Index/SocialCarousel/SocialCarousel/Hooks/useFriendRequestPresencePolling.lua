local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent

local React = require(parent.React)
local DataHydration = require(parent.DataHydration)
local FriendsRequests = require(parent.DataHydration.FriendsRequests)

local useCarouselVisibility = require(SocialCarousel.Hooks.useCarouselVisibility)
local useFriendRequestPollTrigger = require(SocialCarousel.Hooks.useFriendRequestPollTrigger)

local FFlagShowRequestsInCarouselForAllUsers = require(parent.SharedFlags).FFlagShowRequestsInCarouselForAllUsers

local presenceStore = if FFlagShowRequestsInCarouselForAllUsers then DataHydration.Presence.PresenceStore.get() else nil

local function useFriendRequestPresencePolling(current, p, p2, p3)
	local carouselVisibility = useCarouselVisibility(#current > 0, p3)

	local ref = React.useRef(current)
	ref.current = current
	local callback = React.useCallback(function()
		for _, v in ref.current do
			presenceStore.RefreshPresenceByUserId(tostring(v.id))
		end
	end, {})

	useFriendRequestPollTrigger(carouselVisibility, callback, p, p2)
end

return useFriendRequestPresencePolling