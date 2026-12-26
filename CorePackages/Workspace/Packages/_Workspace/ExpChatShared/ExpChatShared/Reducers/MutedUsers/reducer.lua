local ExpChatShared = script:FindFirstAncestor("ExpChatShared")
local parent = ExpChatShared.Parent
local Rodux = require(parent.Rodux)
local Set = require(parent.llama).Set

local Actions = ExpChatShared.Actions
local UserMuted = require(Actions.UserMuted)
local UserUnmuted = require(Actions.UserUnmuted)

local v = {}
return Rodux.createReducer(v, {
	[UserMuted.name] = function(p, p2)
		return Set.add(p, p2.userId)
	end,

	[UserUnmuted.name] = function(p, p2)
		return Set.subtract(p, p2.userId)
	end,
})