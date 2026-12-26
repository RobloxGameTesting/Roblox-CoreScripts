local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)

local createFriendsChatSettingsStore = require(script.createFriendsChatSettingsStore)

return Signals.createComputed(function()
	return createFriendsChatSettingsStore()
end)