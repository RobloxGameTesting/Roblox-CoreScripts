local event = require(script.Parent.event)

local ExpChat = script:FindFirstAncestor("ExpChat")
local Actions = ExpChat.Actions
local ChatTopBarFocusSelect = require(Actions.ChatTopBarFocusSelect)

return event(ChatTopBarFocusSelect)