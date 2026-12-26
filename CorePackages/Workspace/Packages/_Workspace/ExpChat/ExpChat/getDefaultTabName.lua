local ExpChat = script:FindFirstAncestor("ExpChat")

local isGlobalTabFirst = require(ExpChat.isGlobalTabFirst)
local FFlagExpChatGlobalTabDefault = require(ExpChat.Flags.FFlagExpChatGlobalTabDefault)

local function getDefaultTabName(p): string?
	if FFlagExpChatGlobalTabDefault and isGlobalTabFirst() and p.RBXGlobal ~= nil then
		return "RBXGlobal"
	end

	if p.RBXGeneral ~= nil then
		return "RBXGeneral"
	end

	return nil
end

return getDefaultTabName