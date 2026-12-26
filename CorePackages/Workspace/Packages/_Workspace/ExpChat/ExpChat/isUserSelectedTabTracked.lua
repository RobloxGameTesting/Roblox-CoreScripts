local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local FFlagExpChatStickyTabs = require(parent.SharedFlags).FFlagExpChatStickyTabs
local FFlagExpChatGlobalTabDefault = require(ExpChat.Flags.FFlagExpChatGlobalTabDefault)

local function isUserSelectedTabTracked()
	return FFlagExpChatStickyTabs or FFlagExpChatGlobalTabDefault
end

return isUserSelectedTabTracked