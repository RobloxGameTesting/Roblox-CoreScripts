local ExpChatShared = script:FindFirstAncestor("ExpChatShared")
local parent = ExpChatShared.Parent
local Flags = ExpChatShared.Flags

local Rodux = require(parent.Rodux)

local getFFlagUseCharacterStore = require(Flags.getFFlagUseCharacterStore)

return Rodux.combineReducers({
	byUserId = require(script.Parent.byUserId),
	byDisplayName = require(script.Parent.byDisplayName),
	byUsername = require(script.Parent.byUsername),
	charactersByUserId = if getFFlagUseCharacterStore() then nil else require(script.Parent.charactersByUserId),
})