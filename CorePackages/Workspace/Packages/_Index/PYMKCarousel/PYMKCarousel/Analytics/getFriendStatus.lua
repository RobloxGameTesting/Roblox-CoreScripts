local parent = script.Parent.Parent
local FFlagPYMKViewProfileAfterAccept = require(parent.Flags.FFlagPYMKViewProfileAfterAccept)

return function(friendStatus, flag: boolean?)
	if FFlagPYMKViewProfileAfterAccept and friendStatus == Enum.FriendStatus.Friend then
		return Enum.FriendStatus.Friend
	elseif flag then
		return Enum.FriendStatus.FriendRequestReceived
	elseif friendStatus then
		return friendStatus
	end
	return Enum.FriendStatus.NotFriend
end