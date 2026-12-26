local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local GetFriendsCallingStore = require(FriendsCalling.Stores.GetFriendsCallingStore)
local CallEndedSnackbar = require(script.Parent.CallEndedSnackbar)
local getCallEndedMessage = require(script.Parent.getCallEndedMessage)

local useSignalState = SignalsReact.useSignalState

local function CallEndedSnackbarContainer(props)
	local friendsCallingStore = GetFriendsCallingStore(false)

	useSignalState(friendsCallingStore.getCallEndedReason)
	local callEndedReason = friendsCallingStore.getCallEndedReason(false)
	local callEndedMessage = if callEndedReason ~= nil then getCallEndedMessage(callEndedReason) else nil

	React.useEffect(function()
		if callEndedMessage == nil then
			return
		end
		local thread = task.delay(4, friendsCallingStore.clearCallEndedReason)
		return function()
			task.cancel(thread)
		end
	end, { callEndedMessage, friendsCallingStore })

	if callEndedMessage == nil or callEndedReason == nil then
		return nil
	end

	return React.createElement("ScreenGui", {
		DisplayOrder = props.displayOrder,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		[React.Tag] = "data-testid=friends-calling-call-ended-screen",
	}, {
		Snackbar = React.createElement(CallEndedSnackbar, { endReason = callEndedReason }),
	})
end

return CallEndedSnackbarContainer