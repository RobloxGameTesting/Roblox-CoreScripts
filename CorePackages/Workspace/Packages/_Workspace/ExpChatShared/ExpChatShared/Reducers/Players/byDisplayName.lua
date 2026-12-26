local ExpChatShared = script:FindFirstAncestor("ExpChatShared")
local parent = ExpChatShared.Parent
local Rodux = require(parent.Rodux)
local Dictionary = require(parent.llama).Dictionary
local List = require(parent.llama).List

local Actions = ExpChatShared.Actions
local PlayerAdded = require(Actions.PlayerAdded)
local PlayerRemoved = require(Actions.PlayerRemoved)

return Rodux.createReducer({}, {
	[PlayerAdded.name] = function(byDisplayName, p)
		local displayName = string.lower(p.displayName)
		return Dictionary.join(byDisplayName, {
			[displayName] = List.append(byDisplayName[displayName] or {}, p.userId),
		})
	end,

	[PlayerRemoved.name] = function(p, p2)
		return Dictionary.map(p, function(p)
			return List.removeValue(p, p2.userId)
		end)
	end,
})