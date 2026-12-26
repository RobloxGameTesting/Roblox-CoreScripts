local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)
local createCharacterStore = require(script.createCharacterStore)

return Signals.createComputed(createCharacterStore)