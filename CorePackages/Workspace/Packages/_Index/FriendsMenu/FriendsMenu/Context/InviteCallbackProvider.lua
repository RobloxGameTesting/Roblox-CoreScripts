local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local React = require(parent3.React)
local InviteCallbackContext = require(parent.InviteCallbackContext)

local function InviteCallbackProvider(props)
	return React.createElement(InviteCallbackContext.Provider, {
		value = {
			inviteSingleFriend = props.inviteSingleFriend,
			inviteMultiFriends = props.inviteMultiFriends,
		},
	}, props.children)
end

return InviteCallbackProvider