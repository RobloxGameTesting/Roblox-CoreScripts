local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)

local createRootedNavigationStore = require(script.createRootedNavigationStore)

return Signals.createComputed(createRootedNavigationStore)