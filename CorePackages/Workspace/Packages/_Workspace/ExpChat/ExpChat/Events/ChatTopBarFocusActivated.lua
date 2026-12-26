local event = require(script.Parent.event)

local ExpChat = script:FindFirstAncestor("ExpChat")
local Actions = ExpChat.Actions
local ChatTopBarFocusActivated = require(Actions.ChatTopBarFocusActivated)

return event(ChatTopBarFocusActivated)