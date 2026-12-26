local parent = script.Parent
local parent2 = parent.Parent

local FFlagLuaAppDefaultHttpRetry = require(parent2.SharedFlags).FFlagLuaAppDefaultHttpRetry
local LuaSocialLibrariesDeps = require(parent2.LuaSocialLibrariesDeps)
local HttpRequest = require(parent2.HttpRequest)

local networkImpl = HttpRequest.config({
	requestFunction = HttpRequest.requestFunctions.HttpRbxApi,
	maxRetryCount = if FFlagLuaAppDefaultHttpRetry then game:DefineFastInt("FriendsMenuHttpRetryCount", 4) else nil,
})
local config = LuaSocialLibrariesDeps.SocialLibraries.config({})
local sortFriendsByCorrectedPresenceAndRank = config.User.sortFriendsByCorrectedPresenceAndRank

return {
	networkImpl = networkImpl,
	sortFriendsByCorrectedPresenceAndRank = sortFriendsByCorrectedPresenceAndRank,
}