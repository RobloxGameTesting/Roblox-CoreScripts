local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local GetExternalChatMessageSenderStore = require(parent.AppChat.GetExternalChatMessageSenderStore)
local LuauPolyfill = require(parent.LuauPolyfill)
local Signals = require(parent.Signals)

return {}