local defineFastFlag = game:DefineFastFlag("FriendCarouselHas10ftPolicies", false)

local FriendsCarousel = script:FindFirstAncestor("FriendsCarousel")
local isTenFootInterface = require(FriendsCarousel.Parent.AppCommonLib).isTenFootInterface
return function()
	if defineFastFlag then
		return isTenFootInterface()
	end

	return false
end