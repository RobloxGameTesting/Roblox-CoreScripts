local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)

local RoduxPresence = dependencies.RoduxPresence
local PresenceType = RoduxPresence.Enums.PresenceType

return {
	[PresenceType.Offline] = nil,
	[PresenceType.Online] = "component_assets/circle_16",
	[PresenceType.InGame] = "icons/menu/games_small",
	[PresenceType.InStudio] = "icons/logo/studiologo_small",
}