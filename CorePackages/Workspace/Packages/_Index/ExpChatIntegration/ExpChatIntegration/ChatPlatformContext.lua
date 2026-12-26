local ExpChatIntegration = script:FindFirstAncestor("ExpChatIntegration")
local parent = ExpChatIntegration.Parent

local React = require(parent.React)

local ChatPlatformTypes = require(script.Parent.ChatPlatformTypes)
local createDefaultChatPlatformValue = require(script.Parent.createDefaultChatPlatformValue)

return React.createContext(createDefaultChatPlatformValue())