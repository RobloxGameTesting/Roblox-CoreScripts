local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local LuauPolyfill = require(parent.LuauPolyfill)
local React = require(parent.React)

return {}