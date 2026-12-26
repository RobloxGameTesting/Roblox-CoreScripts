local ProfileQRCode = script:FindFirstAncestor("ProfileQRCode")
local parent = ProfileQRCode.Parent

local friendsStore = require(parent.DataHydration).Friends.FriendsStore.get()

return function()
	return function(_: string, p: string)
		return friendsStore.AcceptFriendRequest(p)
	end
end