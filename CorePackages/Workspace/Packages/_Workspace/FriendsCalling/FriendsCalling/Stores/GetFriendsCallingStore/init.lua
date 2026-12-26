local FriendsCallingService = game:GetService("FriendsCallingService")

local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local Signals = require(parent.Signals)

local createFriendsCallingStore = require(script.createFriendsCallingStore)

return Signals.createComputed(function()
	return createFriendsCallingStore(FriendsCallingService)
end)