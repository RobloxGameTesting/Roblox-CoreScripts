local event = require(script.Parent.event)

local ExpChat = script:FindFirstAncestor("ExpChat")
local Actions = ExpChat.Actions
local AddReverseNudgeToxicUser = require(Actions.AddReverseNudgeToxicUser)

return event(AddReverseNudgeToxicUser)