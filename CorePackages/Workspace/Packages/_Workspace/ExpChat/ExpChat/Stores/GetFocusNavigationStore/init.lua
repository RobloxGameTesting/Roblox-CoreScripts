local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)
local createFocusNavigationStore = require(script.createFocusNavigationStore)

return Signals.createComputed(createFocusNavigationStore)