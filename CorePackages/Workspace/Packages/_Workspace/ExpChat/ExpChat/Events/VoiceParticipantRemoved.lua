local event = require(script.Parent.event)

local ExpChat = script:FindFirstAncestor("ExpChat")
local Actions = ExpChat.Actions
local VoiceParticipantRemoved = require(Actions.VoiceParticipantRemoved)

return event(VoiceParticipantRemoved)