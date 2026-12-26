local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Rodux = require(parent.Rodux)
local Dictionary = require(parent.llama).Dictionary
local ExpChatShared = require(parent.ExpChatShared)

local Actions = ExpChatShared.Actions
local PlayerAdded = Actions.PlayerAdded
local PlayerRemoved = Actions.PlayerRemoved

return Rodux.createReducer({}, {
	[PlayerAdded.name] = function(p, p2)
		if not p2.hasVerifiedBadge then
			return p
		end
		return Dictionary.join(p, { [p2.userId] = p2.hasVerifiedBadge })
	end,

	[PlayerRemoved.name] = function(byUserId, p)
		if byUserId[p.userId] == nil then
			return byUserId
		end
		return Dictionary.removeKey(byUserId, p.userId)
	end,
})