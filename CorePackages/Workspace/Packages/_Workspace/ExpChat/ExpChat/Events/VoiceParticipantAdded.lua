local event = require(script.Parent.event)

local ExpChat = script:FindFirstAncestor("ExpChat")
local Actions = ExpChat.Actions
local VoiceParticipantAdded = require(Actions.VoiceParticipantAdded)

return event(VoiceParticipantAdded)