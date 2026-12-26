local FriendsCalling = script:FindFirstAncestor("FriendsCalling")

local getLocalUserId = require(FriendsCalling.Utils.getLocalUserId)

local FriendsCallingPhase = Enum.FriendsCallingPhase

local function isRingingForSomeoneElse(state): boolean
	local initiatorUserId = state.initiatorUserId
	return state.phase == FriendsCallingPhase.Ringing and initiatorUserId ~= 0 and initiatorUserId ~= getLocalUserId()
end

return isRingingForSomeoneElse