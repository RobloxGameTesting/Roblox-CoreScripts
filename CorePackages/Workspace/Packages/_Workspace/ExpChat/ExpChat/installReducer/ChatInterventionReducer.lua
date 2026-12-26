local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Rodux = require(parent.Rodux)
local llama = require(parent.llama)
local Dictionary = llama.Dictionary

local Actions = ExpChat.Actions
local ChatTimeoutUpdated = require(Actions.ChatTimeoutUpdated)

local v = {
	timeoutData = {
		endTimestamp = 0,
		isEnforced = false,
	},
}

local function updateChatTimeoutData(p, p2)
	return Dictionary.join(p, {
		timeoutData = {
			endTimestamp = p2.endTimestamp,
			isEnforced = p2.isEnforced,
		},
	})
end

return Rodux.createReducer(v, { [ChatTimeoutUpdated.name] = updateChatTimeoutData })