local useChatPlatform = require(script.Parent.useChatPlatform)
local ChatPlatformContext = require(script.Parent.ChatPlatformContext)

local function useChatWindowSettings()
	return useChatPlatform().chatWindowSettings
end

return useChatWindowSettings