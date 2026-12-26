local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local SignalsReact = require(parent.SignalsReact)

local FFlagFriendsCallingCallPip = require(FriendsCalling.Flags.FFlagFriendsCallingCallPip)
local FFlagFriendsCallingPipRequiresCallId = require(FriendsCalling.Flags.FFlagFriendsCallingPipRequiresCallId)
local GetFriendsCallingStore = require(FriendsCalling.Stores.GetFriendsCallingStore)
local useIsCallPipShown = require(FriendsCalling.Hooks.useIsCallPipShown)

local useSignalState = SignalsReact.useSignalState

local function useIsCallButtonDisabled()
	if FFlagFriendsCallingPipRequiresCallId and FFlagFriendsCallingCallPip then
		return useSignalState(GetFriendsCallingStore(false).getHasCall)
	end
	return useIsCallPipShown()
end

return useIsCallButtonDisabled