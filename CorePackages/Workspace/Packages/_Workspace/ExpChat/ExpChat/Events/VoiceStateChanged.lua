local event = require(script.Parent.event)

local ExpChat = script:FindFirstAncestor("ExpChat")
local Actions = ExpChat.Actions
local VoiceStateChanged = require(Actions.VoiceStateChanged)

return event(VoiceStateChanged)