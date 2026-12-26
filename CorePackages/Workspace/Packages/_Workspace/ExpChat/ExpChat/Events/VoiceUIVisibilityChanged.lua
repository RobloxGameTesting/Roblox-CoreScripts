local event = require(script.Parent.event)

local ExpChat = script:FindFirstAncestor("ExpChat")
local Actions = ExpChat.Actions
local VoiceUIVisibilityChanged = require(Actions.VoiceUIVisibilityChanged)

return event(VoiceUIVisibilityChanged)