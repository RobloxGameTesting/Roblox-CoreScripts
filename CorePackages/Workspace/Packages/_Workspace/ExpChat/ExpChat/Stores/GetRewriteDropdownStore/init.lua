local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)
local createRewriteDropdownStore = require(script.createRewriteDropdownStore)

return Signals.createComputed(createRewriteDropdownStore)