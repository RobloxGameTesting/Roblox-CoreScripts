local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local getTrustedFriendAction = require(script.Parent.getTrustedFriendAction)

local function useTrustedFriendAction(kind: string)
	local action, setAction = React.useState(nil)
	local state, setState = React.useState(0)

	local localization = useLocalization({
		addTrustedFriendText = "Feature.Friends.TrustedFriend.Label.AddTrustedFriend",
		acceptTrustedFriendText = "Feature.Friends.TrustedFriend.AcceptTrustedRequest",
		removeTrustedFriendText = "Feature.Friends.TrustedFriend.Action.RemoveTrustedFriend",
		removeTrustedFriendToastText = "Feature.Friends.TrustedFriend.Toast.TrustedFriendRemoved",
	})

	local refetch = React.useCallback(function()
		setState(function(x)
			return x + 1
		end)
	end, {})

	React.useEffect(function()
		if kind == "" then
			setAction(nil)
			return
		end

		local flag = true
		setAction(nil)

		getTrustedFriendAction(kind)
			:andThen(function(p)
				if flag then
					setAction(p)
				end
			end)
			:catch(function()
				if flag then
					setAction(nil)
				end
			end)

		return function()
			flag = false
		end
	end, { kind, state })

	local actionType = if action ~= nil then action.actionType else nil
	local trustedFriendText
	if actionType == "RemoveTrustedConnection" then
		trustedFriendText = localization.removeTrustedFriendText
	elseif actionType == "AddIncomingTrustedConnection" then
		trustedFriendText = localization.acceptTrustedFriendText
	elseif actionType == "AddTrustedConnection" then
		trustedFriendText = localization.addTrustedFriendText
	end

	return {
		action = action,
		actionText = trustedFriendText,
		toastText = localization.removeTrustedFriendToastText,
		refetch = refetch,
	}
end

return useTrustedFriendAction