local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local Signals = require(parent.Signals)

local createVipServerFriendsAllowedStore = require(GameInvite.Stores.createVipServerFriendsAllowedStore)

return Signals.createComputed(function()
	return createVipServerFriendsAllowedStore()
end)