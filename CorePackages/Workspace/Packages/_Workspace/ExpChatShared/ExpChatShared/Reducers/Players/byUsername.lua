local ExpChatShared = script:FindFirstAncestor("ExpChatShared")
local parent = ExpChatShared.Parent
local Rodux = require(parent.Rodux)
local Dictionary = require(parent.llama).Dictionary

local Actions = ExpChatShared.Actions
local PlayerAdded = require(Actions.PlayerAdded)
local PlayerRemoved = require(Actions.PlayerRemoved)

return Rodux.createReducer({}, {
	[PlayerAdded.name] = function(p, p2)
		local username = string.lower(p2.username)
		return Dictionary.join(p, { [username] = p2.userId })
	end,

	[PlayerRemoved.name] = function(p, p2)
		return Dictionary.filter(p, function(userId)
			return userId ~= p2.userId
		end)
	end,
})