local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Rodux = require(parent.Rodux)
local SharedFlags = require(parent.SharedFlags)

local GetFFlagExpChatUseVoiceParticipantsStore = SharedFlags.GetFFlagExpChatUseVoiceParticipantsStore

return Rodux.combineReducers({
	participants = if GetFFlagExpChatUseVoiceParticipantsStore() then nil else require(script.Parent.participants),
	participantsMuted = require(script.Parent.participantsMuted),
	isEnabled = require(script.Parent.isEnabled),
	isVoiceUIVisible = require(script.Parent.isVoiceUIVisible),
})