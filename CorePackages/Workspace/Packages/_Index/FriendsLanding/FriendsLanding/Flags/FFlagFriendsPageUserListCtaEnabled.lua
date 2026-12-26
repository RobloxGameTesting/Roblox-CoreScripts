local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent

local SharedFlags = require(parent.SharedFlags)

return game:DefineFastFlag("FriendsPageUserListCtaEnabled", false)
	and SharedFlags.FFlagFriendsPageUserListEnabled
	and SharedFlags.FFlagUserListCtaIntegrationEnabled
	and SharedFlags.FFlagUserListSurfacePresenceWins
	and SharedFlags.FFlagUserListDefaultCtaWidths