local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local FFlagFriendsCallingCallPip = require(FriendsCalling.Flags.FFlagFriendsCallingCallPip)
local FFlagFriendsCallingPipRequiresCallId = require(FriendsCalling.Flags.FFlagFriendsCallingPipRequiresCallId)
local GetFriendsCallingStore = require(FriendsCalling.Stores.GetFriendsCallingStore)

local useSignalState = SignalsReact.useSignalState

local signal = Signals.createSignal(false)

local function useIsCallPipShown()
	if FFlagFriendsCallingPipRequiresCallId and FFlagFriendsCallingCallPip then
		local signalState = useSignalState(GetFriendsCallingStore(false).getCallId)
		return signalState ~= nil and signalState ~= ""
	end

	local v = if FFlagFriendsCallingCallPip then GetFriendsCallingStore(false).getHasCall else signal

	return useSignalState(v)
end

return useIsCallPipShown