local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent

local SocialCommon = require(parent.SocialCommon)
local UserList = require(parent.UserList)

local CtaSurfaces = UserList.Enums.CtaSurfaces
local ChatEntryPointNames = SocialCommon.Enums.ChatEntryPointNames

return {
	supportedActions = { "Chat", "JoinExperience" },
	chatEntryPoint = ChatEntryPointNames.FriendsLandingPage,
	analytics = { surface = CtaSurfaces.FriendsLandingPage },
}