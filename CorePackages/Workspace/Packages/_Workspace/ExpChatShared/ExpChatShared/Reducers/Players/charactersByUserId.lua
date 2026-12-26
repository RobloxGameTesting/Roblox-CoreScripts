local ExpChatShared = script:FindFirstAncestor("ExpChatShared")
local parent = ExpChatShared.Parent
local Rodux = require(parent.Rodux)
local Dictionary = require(parent.llama).Dictionary

local Actions = ExpChatShared.Actions
local CharacterAdded = require(Actions.CharacterAdded)
local PlayerRemoved = require(Actions.PlayerRemoved)

return Rodux.createReducer({}, {
	[CharacterAdded.name] = function(p, p2)
		return Dictionary.join(p, { [p2.userId] = p2.character })
	end,

	[PlayerRemoved.name] = function(p, p2)
		return Dictionary.removeKey(p, p2.userId)
	end,
})