local event = require(script.Parent.event)

local ExpChat = script:FindFirstAncestor("ExpChat")
local Actions = ExpChat.Actions
local SetCoreGuiEnabledChanged = require(Actions.SetCoreGuiEnabledChanged)

return event(SetCoreGuiEnabledChanged)