local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local FFlagPioneerEnabledLegacyInviteFriendsList = require(GameInvite.Flags.FFlagPioneerEnabledLegacyInviteFriendsList)

local isPioneerLaunch
if FFlagPioneerEnabledLegacyInviteFriendsList then
	isPioneerLaunch = require(parent.PioneerUtils).isPioneerLaunch
end

local pioneerLaunch = if FFlagPioneerEnabledLegacyInviteFriendsList then isPioneerLaunch() else false

local function isPioneerEnabledLegacyInviteFriendsList()
	return pioneerLaunch
end

return isPioneerEnabledLegacyInviteFriendsList