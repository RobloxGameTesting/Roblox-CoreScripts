local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local ButtonVariant = Foundation.Enums.ButtonVariant

local MessageGroupShape = require(AppChat.Components.ChatConversation.Grouping.MessageGroupShape)

local status = table.freeze({
	Loading = "Loading",
	Ready = "Ready",
	Error = "Error",
})

return table.freeze({ Status = status })