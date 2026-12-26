local event = require(script.Parent.event)

local ExpChat = script:FindFirstAncestor("ExpChat")
local Actions = ExpChat.Actions
local RemoveReverseNudgeToxicUser = require(Actions.RemoveReverseNudgeToxicUser)

return event(RemoveReverseNudgeToxicUser)