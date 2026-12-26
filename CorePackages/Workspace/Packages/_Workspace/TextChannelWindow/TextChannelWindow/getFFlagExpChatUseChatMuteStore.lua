local TextChannelWindow = script:FindFirstAncestor("TextChannelWindow")
local parent = TextChannelWindow.Parent
local SharedFlags = require(parent.SharedFlags)

return function()
	return SharedFlags.FFlagExpChatUseChatMuteStore
end