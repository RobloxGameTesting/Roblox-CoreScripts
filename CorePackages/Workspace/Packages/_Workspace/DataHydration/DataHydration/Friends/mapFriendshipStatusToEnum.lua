local function mapFriendshipStatusToEnum(kind: string?)
	if kind == "NotFriends" then
		return Enum.FriendStatus.NotFriend
	elseif kind == "Friends" then
		return Enum.FriendStatus.Friend
	elseif kind == "RequestSent" then
		return Enum.FriendStatus.FriendRequestSent
	elseif kind == "RequestReceived" then
		return Enum.FriendStatus.FriendRequestReceived
	end
	return Enum.FriendStatus.Unknown
end

return mapFriendshipStatusToEnum