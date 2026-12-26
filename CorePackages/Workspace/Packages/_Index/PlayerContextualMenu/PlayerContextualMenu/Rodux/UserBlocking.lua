local PlayerContextualMenu = script:FindFirstAncestor("PlayerContextualMenu")
local parent = PlayerContextualMenu.Parent
local UserBlockingRodux = require(parent.UserBlockingRodux)

return UserBlockingRodux.config({ keyPath = "PlayerContextualMenu.UserBlocking" })