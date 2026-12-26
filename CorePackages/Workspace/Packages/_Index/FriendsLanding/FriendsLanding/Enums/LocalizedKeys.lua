local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)

local enumerate = dependencies.enumerate

return enumerate(script.Name, {
	ConnectionsHeader = "CommonUI.Features.Label.Connections",
	FriendsHeader = "CommonUI.Features.Label.Friends",
})