local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local React = require(parent.React)

local context = React.createContext({
	tryMuteExperienceVoice = function() end,
	onOpenChat = nil,
})

local function useFriendsCallingExternal()
	return React.useContext(context)
end

return {
	Context = context,
	useFriendsCallingExternal = useFriendsCallingExternal,
}