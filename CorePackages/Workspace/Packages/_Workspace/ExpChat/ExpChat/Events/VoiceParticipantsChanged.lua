local event = require(script.Parent.event)

local ExpChat = script:FindFirstAncestor("ExpChat")
local Actions = ExpChat.Actions
local VoiceParticipantsChanged = require(Actions.VoiceParticipantsChanged)

return event(VoiceParticipantsChanged)