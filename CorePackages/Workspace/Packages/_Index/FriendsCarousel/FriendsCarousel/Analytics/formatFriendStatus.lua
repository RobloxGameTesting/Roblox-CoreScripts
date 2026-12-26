local Package = script.Parent.Parent
local dependencies = require(Package.dependencies)
local SocialLuaAnalytics = dependencies.SocialLuaAnalytics

local Enums = SocialLuaAnalytics.Analytics.Enums
local FriendStatuses = Enums.FriendStatuses
local LocalTypes = require(Package.Common.LocalTypes)

return function(data)
	if data.isFriendWithUser then
		return FriendStatuses.Friends
	elseif data.hasPendingFriendRequest then
		return FriendStatuses.RequestSent
	elseif data.hasIncomingFriendRequest then
		return FriendStatuses.RequestReceived
	end
	return FriendStatuses.NotFriends
end