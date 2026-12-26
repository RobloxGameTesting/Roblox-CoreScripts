local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local SharedFlags = require(parent.SharedFlags)

return SharedFlags.FFlagDebugAppChatEnableDomLocators or SharedFlags.FFlagLuaAppAddTestIdsForArrow