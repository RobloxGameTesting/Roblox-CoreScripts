local event = require(script.Parent.event)

local ExpChat = script:FindFirstAncestor("ExpChat")
local Actions = ExpChat.Actions
local ChatTopBarButtonActivated = require(Actions.ChatTopBarButtonActivated)

return event(ChatTopBarButtonActivated)