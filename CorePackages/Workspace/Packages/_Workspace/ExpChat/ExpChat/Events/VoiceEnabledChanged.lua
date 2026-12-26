local event = require(script.Parent.event)

local ExpChat = script:FindFirstAncestor("ExpChat")
local Actions = ExpChat.Actions
local VoiceEnabledChanged = require(Actions.VoiceEnabledChanged)

return event(VoiceEnabledChanged)