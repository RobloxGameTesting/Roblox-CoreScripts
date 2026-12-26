local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Rodux = require(parent.Rodux)
local Dictionary = require(parent.llama).Dictionary

local Actions = ExpChat.Actions
local AddReverseNudgeToxicUser = require(Actions.AddReverseNudgeToxicUser)
local RemoveReverseNudgeToxicUser = require(Actions.RemoveReverseNudgeToxicUser)

local v = {}
return Rodux.createReducer(v, {
	[AddReverseNudgeToxicUser.name] = function(p, p2)
		return Dictionary.join(p, { [p2.toxicUserId] = p2.reverseNudgeType })
	end,

	[RemoveReverseNudgeToxicUser.name] = function(p, p2)
		return Dictionary.removeKey(p, p2.toxicUserId)
	end,
})