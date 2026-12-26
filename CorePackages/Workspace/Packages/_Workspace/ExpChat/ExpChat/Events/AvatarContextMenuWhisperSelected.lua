local event = require(script.Parent.event)

local ExpChat = script:FindFirstAncestor("ExpChat")
local Actions = ExpChat.Actions
local AvatarContextMenuWhisperSelected = require(Actions.AvatarContextMenuWhisperSelected)

return event(AvatarContextMenuWhisperSelected)